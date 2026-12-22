import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/app_colors.dart';
import '../models/mobile_trade_history_models.dart';
import '../models/stock_model.dart';
import '../services/mobile_portfolio_api_service.dart';

/// Screen 7.5: Trade History (Figma Reference: 07 — Portfolio / 7.5 Trade History)
class TradeHistoryScreen extends StatefulWidget {
  final ValueChanged<int>? onSwitchTab;

  const TradeHistoryScreen({
    super.key,
    this.onSwitchTab,
  });

  @override
  State<TradeHistoryScreen> createState() => _TradeHistoryScreenState();
}

class _TradeHistoryScreenState extends State<TradeHistoryScreen> {
  static const int _pageSize = 10;

  int _selectedFilterIndex = 0;
  final List<String> _filters = ['All', 'Buy', 'Sell', 'Settled', 'Escrow'];

  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;

  String? _selectedCompany;
  String? _startDate;
  String? _endDate;
  int _currentPage = 0;

  TradeHistorySummaryKpis _summaryKpis = TradeHistorySummaryKpis.empty();
  List<TradeHistoryItemModel> _trades = [];
  TradeHistoryPagination _pagination = TradeHistoryPagination.empty(size: _pageSize);
  List<String> _availableCompanies = [];

  bool _isLoading = false;
  bool _isDownloadingCsv = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadTrades();
  }

  String? get _activeTradeType {
    final f = _filters[_selectedFilterIndex].toUpperCase();
    if (f == 'BUY' || f == 'SELL') return f;
    return null;
  }

  String? get _activeStatus {
    final f = _filters[_selectedFilterIndex].toUpperCase();
    if (f == 'SETTLED' || f == 'ESCROW') return f;
    return null;
  }

  bool get _hasAdvancedFilters =>
      (_selectedCompany != null && _selectedCompany!.isNotEmpty) ||
      (_startDate != null && _startDate!.isNotEmpty) ||
      (_endDate != null && _endDate!.isNotEmpty);

  Future<void> _loadTrades({int? page}) async {
    final targetPage = page ?? _currentPage;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _currentPage = targetPage;
    });

    try {
      final resp = await MobilePortfolioApiService.instance.getTradeHistory(
        page: targetPage,
        size: _pageSize,
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        company: _selectedCompany,
        tradeType: _activeTradeType,
        status: _activeStatus,
        startDate: _startDate,
        endDate: _endDate,
      );
      if (!mounted) return;

      if (resp.success && resp.data != null) {
        final data = resp.data!;
        final derivedCompanies = <String>{..._availableCompanies, ...data.availableCompanies};
        for (final t in data.trades) {
          if (t.symbol.isNotEmpty) derivedCompanies.add(t.symbol);
        }

        setState(() {
          _summaryKpis = data.summaryKpis;
          _trades = data.trades;
          _pagination = data.pagination;
          _availableCompanies = derivedCompanies.toList()..sort();
          _isLoading = false;
          _errorMessage = null;
        });
      } else {
        setState(() {
          _trades = [];
          _isLoading = false;
          _errorMessage = resp.errorMessage.isNotEmpty
              ? resp.errorMessage
              : 'Failed to load trade history';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _trades = [];
          _isLoading = false;
          _errorMessage = 'Failed to load trade history: $e';
        });
      }
    }
  }

  void _onSearchChanged(String val) {
    final trimmed = val.trim();
    setState(() => _searchQuery = trimmed);
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) _loadTrades(page: 0);
    });
  }

  void _onFilterSelected(int idx) {
    if (_selectedFilterIndex == idx) return;
    setState(() => _selectedFilterIndex = idx);
    _loadTrades(page: 0);
  }

  Future<void> _downloadTradeHistoryCsv() async {
    if (_isDownloadingCsv) return;
    setState(() => _isDownloadingCsv = true);

    try {
      final resp = await MobilePortfolioApiService.instance.downloadTradeHistoryCsv(
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        company: _selectedCompany,
        tradeType: _activeTradeType,
        status: _activeStatus,
        startDate: _startDate,
        endDate: _endDate,
      );
      if (!mounted) return;
      setState(() => _isDownloadingCsv = false);

      if (resp.success && resp.data != null) {
        _handleDownloadedCsv(resp.data!);
      } else {
        _showErrorSnackBar(
          resp.errorMessage.isNotEmpty ? resp.errorMessage : 'Failed to download trade_history.csv',
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isDownloadingCsv = false);
        _showErrorSnackBar('Download failed: $e');
      }
    }
  }

  Future<void> _downloadTradeReceiptCsv(
    TradeHistoryItemModel trade, {
    required String filenamePrefix,
  }) async {
    final resp = await MobilePortfolioApiService.instance.downloadTradeReceiptCsv(
      trade.tradeId,
      filenamePrefix: filenamePrefix,
      tradeNo: trade.tradeNo,
    );
    if (!mounted) return;

    if (resp.success && resp.data != null) {
      _handleDownloadedCsv(resp.data!);
    } else {
      _showErrorSnackBar(
        resp.errorMessage.isNotEmpty
            ? resp.errorMessage
            : 'Failed to download ${filenamePrefix}_${trade.tradeNo}.csv',
      );
    }
  }

  void _handleDownloadedCsv(TradeCsvDownloadResult result) {
    String? savedPath;
    try {
      Directory targetDir = Directory.systemTemp;
      if (Platform.isAndroid) {
        final downloadsDir = Directory('/storage/emulated/0/Download');
        if (downloadsDir.existsSync()) {
          targetDir = downloadsDir;
        }
      }
      final file = File('${targetDir.path}${Platform.pathSeparator}${result.filename}');
      file.writeAsBytesSync(result.bytes, flush: true);
      savedPath = file.path;
    } catch (_) {
      try {
        final fallbackFile = File(
          '${Directory.systemTemp.path}${Platform.pathSeparator}${result.filename}',
        );
        fallbackFile.writeAsBytesSync(result.bytes, flush: true);
        savedPath = fallbackFile.path;
      } catch (_) {}
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            savedPath != null
                ? 'Saved ${result.filename}'
                : 'Downloaded ${result.filename}',
          ),
          backgroundColor: AppColors.stockGreen,
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'View',
            textColor: Colors.white,
            onPressed: () => _showCsvPreviewDialog(result, savedPath),
          ),
        ),
      );
  }

  void _showCsvPreviewDialog(TradeCsvDownloadResult result, String? savedPath) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          result.filename,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.navyText),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (savedPath != null) ...[
                Text(
                  'Saved at: $savedPath',
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 10),
              ],
              Container(
                constraints: const BoxConstraints(maxHeight: 260),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: SingleChildScrollView(
                  child: SelectableText(
                    result.content.isNotEmpty ? result.content : '(Empty CSV)',
                    style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: result.content));
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('CSV content copied to clipboard'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text('Copy CSV'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
            ),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.stockRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _openAdvancedFiltersSheet() {
    String? tempCompany = _selectedCompany;
    String? tempStart = _startDate;
    String? tempEnd = _endDate;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          Future<void> pickDate({required bool isStart}) async {
            final now = DateTime.now();
            final initial = DateTime.tryParse((isStart ? tempStart : tempEnd) ?? '') ?? now;
            final picked = await showDatePicker(
              context: context,
              initialDate: initial,
              firstDate: DateTime(2020),
              lastDate: DateTime(now.year + 2),
            );
            if (picked != null) {
              final iso = '${picked.year.toString().padLeft(4, '0')}-'
                  '${picked.month.toString().padLeft(2, '0')}-'
                  '${picked.day.toString().padLeft(2, '0')}';
              setModalState(() {
                if (isStart) {
                  tempStart = iso;
                } else {
                  tempEnd = iso;
                }
              });
            }
          }

          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
            ),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.borderSubtle,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Filter Trade History',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.navyText),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Company',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: (tempCompany != null && _availableCompanies.contains(tempCompany))
                      ? tempCompany
                      : null,
                  decoration: InputDecoration(
                    hintText: 'All Companies',
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  items: [
                    const DropdownMenuItem<String>(value: null, child: Text('All Companies')),
                    ..._availableCompanies.map(
                      (c) => DropdownMenuItem<String>(value: c, child: Text(c)),
                    ),
                  ],
                  onChanged: (v) => setModalState(() => tempCompany = v),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => pickDate(isStart: true),
                        icon: const Icon(Icons.calendar_today_outlined, size: 15),
                        label: Text(
                          tempStart ?? 'Start Date',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => pickDate(isStart: false),
                        icon: const Icon(Icons.calendar_today_outlined, size: 15),
                        label: Text(
                          tempEnd ?? 'End Date',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          setState(() {
                            _selectedCompany = null;
                            _startDate = null;
                            _endDate = null;
                          });
                          _loadTrades(page: 0);
                        },
                        child: const Text('Clear'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          setState(() {
                            _selectedCompany = tempCompany;
                            _startDate = tempStart;
                            _endDate = tempEnd;
                          });
                          _loadTrades(page: 0);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Apply Filters'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _showContractNoteModal(TradeHistoryItemModel initialTrade) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _TradeDetailsBottomSheet(
        initialTrade: initialTrade,
        onDownloadContract: (trade) =>
            _downloadTradeReceiptCsv(trade, filenamePrefix: 'contract'),
        onDownloadReceipt: (trade) =>
            _downloadTradeReceiptCsv(trade, filenamePrefix: 'trade_receipt'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kpis = _summaryKpis;
    final executedCount = kpis.totalTrades > 0
        ? kpis.totalTrades
        : (kpis.executedTrades > 0 ? kpis.executedTrades : _pagination.totalElements);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.navyText, size: 18),
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Trade History',
              style: TextStyle(
                fontSize: 17.5,
                fontWeight: FontWeight.w800,
                color: AppColors.navyText,
              ),
            ),
            Text(
              'Executed Demat Orders & Trades',
              style: TextStyle(
                fontSize: 10.5,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: _isDownloadingCsv
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.file_download_outlined, color: AppColors.primaryBlue),
            tooltip: 'Download Trade History CSV',
            onPressed: _isDownloadingCsv ? null : _downloadTradeHistoryCsv,
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            children: [
              // Top KPI Summary Cards (from summaryKpis)
              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                child: Column(
                  children: [
                    Row(
                      children: [
                        _buildKpiCard('Total Traded', kpis.formattedTotalTraded, AppColors.navyText),
                        const SizedBox(width: 8),
                        _buildKpiCard('Executed', '$executedCount Trades', AppColors.primaryBlue),
                        const SizedBox(width: 8),
                        _buildKpiCard(
                          'Realized P&L',
                          kpis.formattedRealizedPnl,
                          kpis.realizedPnlPositive ? AppColors.stockGreen : AppColors.stockRed,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Search Bar + Advanced Filter Button
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.borderSubtle),
                            ),
                            child: TextField(
                              controller: _searchController,
                              onChanged: _onSearchChanged,
                              onSubmitted: (_) {
                                _searchDebounce?.cancel();
                                _loadTrades(page: 0);
                              },
                              style: const TextStyle(fontSize: 12.5),
                              decoration: InputDecoration(
                                hintText: 'Search by Trade ID, Company or Symbol...',
                                hintStyle: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                                prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.textSecondary),
                                suffixIcon: _searchQuery.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(Icons.clear, size: 16),
                                        onPressed: () {
                                          _searchDebounce?.cancel();
                                          _searchController.clear();
                                          setState(() => _searchQuery = '');
                                          _loadTrades(page: 0);
                                        },
                                      )
                                    : null,
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: _openAdvancedFiltersSheet,
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            height: 40,
                            width: 40,
                            decoration: BoxDecoration(
                              color: _hasAdvancedFilters
                                  ? AppColors.primaryBlue.withValues(alpha: 0.1)
                                  : AppColors.surface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: _hasAdvancedFilters
                                    ? AppColors.primaryBlue
                                    : AppColors.borderSubtle,
                              ),
                            ),
                            child: Icon(
                              Icons.tune_rounded,
                              size: 18,
                              color: _hasAdvancedFilters
                                  ? AppColors.primaryBlue
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Filter Chips Row
              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: _filters.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final label = entry.value;
                      final isSelected = _selectedFilterIndex == idx;

                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(label),
                          selected: isSelected,
                          selectedColor: AppColors.primaryBlue,
                          backgroundColor: AppColors.grayLightBg,
                          labelStyle: TextStyle(
                            fontSize: 11.5,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected ? Colors.white : AppColors.navyText,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: isSelected ? AppColors.primaryBlue : Colors.transparent,
                            ),
                          ),
                          onSelected: (_) => _onFilterSelected(idx),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const Divider(height: 1, color: AppColors.divider),

              // Trade List
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _errorMessage != null && _trades.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.error_outline_rounded, size: 44, color: AppColors.stockRed),
                                  const SizedBox(height: 10),
                                  Text(
                                    _errorMessage!,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                                  ),
                                  const SizedBox(height: 12),
                                  ElevatedButton.icon(
                                    onPressed: () => _loadTrades(),
                                    icon: const Icon(Icons.refresh, size: 16),
                                    label: const Text('Retry'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primaryBlue,
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : _trades.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Icon(Icons.history_toggle_off_rounded, size: 48, color: AppColors.slateGray400),
                                    SizedBox(height: 10),
                                    Text(
                                      'No trades found matching your search',
                                      style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
                                    ),
                                  ],
                                ),
                              )
                            : RefreshIndicator(
                                onRefresh: () => _loadTrades(),
                                color: AppColors.primaryBlue,
                                child: ListView.builder(
                                  physics: const AlwaysScrollableScrollPhysics(
                                    parent: BouncingScrollPhysics(),
                                  ),
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  itemCount: _trades.length,
                                  itemBuilder: (context, index) => _buildTradeCard(_trades[index]),
                                ),
                              ),
              ),

              // Pagination Controls
              if (!_isLoading && (_pagination.totalPages > 1 || _pagination.totalElements > _pageSize))
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: AppColors.divider)),
                  ),
                  child: Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: _pagination.hasPrevious
                            ? () => _loadTrades(page: (_currentPage - 1).clamp(0, _pagination.totalPages - 1))
                            : null,
                        icon: const Icon(Icons.chevron_left, size: 16),
                        label: const Text('Prev', style: TextStyle(fontSize: 12)),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Page ${_pagination.page + 1} of ${_pagination.totalPages} · ${_pagination.totalElements} trades',
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: _pagination.hasNext
                            ? () => _loadTrades(page: _currentPage + 1)
                            : null,
                        icon: const Icon(Icons.chevron_right, size: 16),
                        label: const Text('Next', style: TextStyle(fontSize: 12)),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTradeCard(TradeHistoryItemModel trade) {
    final isBuy = trade.isBuy;
    final isSell = trade.isSell;
    final statusLower = trade.status.trim().toLowerCase();
    final isEscrow = trade.tradeType.toLowerCase() == 'escrow' || statusLower.contains('escrow');
    final isPending = isEscrow ||
        statusLower.contains('pending') ||
        statusLower.contains('open') ||
        statusLower.contains('progress');

    final stock = Stock.fromDto({
      'symbol': trade.symbol,
      'name': trade.companyName,
      'price': trade.price,
    });

    final Color actionColor = isBuy
        ? AppColors.stockGreen
        : (isSell ? AppColors.stockRed : AppColors.deepAmber);
    final Color actionBg = isBuy
        ? AppColors.greenLightTint
        : (isSell ? AppColors.redLightSurface : AppColors.amberLightSurface);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderSubtle, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _showContractNoteModal(trade),
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Type Badge + Trade No + Timestamp
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: actionBg,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              trade.tradeType,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: actionColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              trade.tradeNo,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      trade.tradeTime.isNotEmpty
                          ? '${trade.tradeDate} · ${trade.tradeTime}'
                          : trade.tradeDate,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Main Row: Stock info + Total amount
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: stock.iconBgColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(stock.icon, color: stock.iconColor, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            trade.symbol,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.navyText,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            trade.companyName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          trade.formattedTotal,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.navyText,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          '${trade.shares} shares @ ₹${trade.price.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Divider(height: 1, color: AppColors.divider),
                const SizedBox(height: 8),

                // Bottom Row: Status badge + View / Details trigger
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isPending ? AppColors.stockAmberBg : AppColors.greenLightTint,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isEscrow
                                ? Icons.lock_clock
                                : (isPending ? Icons.schedule_rounded : Icons.check_circle_outline),
                            size: 11,
                            color: isPending ? AppColors.deepAmber : AppColors.stockGreen,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            trade.status,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: isPending ? AppColors.deepAmber : AppColors.stockGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: const [
                        Text(
                          'View Details & Timeline',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryBlue,
                          ),
                        ),
                        SizedBox(width: 2),
                        Icon(Icons.chevron_right, size: 16, color: AppColors.primaryBlue),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKpiCard(String title, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TradeDetailsBottomSheet extends StatefulWidget {
  final TradeHistoryItemModel initialTrade;
  final Future<void> Function(TradeHistoryItemModel trade) onDownloadContract;
  final Future<void> Function(TradeHistoryItemModel trade) onDownloadReceipt;

  const _TradeDetailsBottomSheet({
    required this.initialTrade,
    required this.onDownloadContract,
    required this.onDownloadReceipt,
  });

  @override
  State<_TradeDetailsBottomSheet> createState() => _TradeDetailsBottomSheetState();
}

class _TradeDetailsBottomSheetState extends State<_TradeDetailsBottomSheet> {
  TradeDetailData? _detailData;
  bool _isLoading = true;
  bool _isDownloading = false;

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  Future<void> _fetchDetails() async {
    try {
      final resp = await MobilePortfolioApiService.instance.getTradeDetails(
        widget.initialTrade.tradeId,
      );
      if (!mounted) return;
      setState(() {
        if (resp.success && resp.data != null) {
          _detailData = resp.data;
        }
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _triggerDownload(
    Future<void> Function(TradeHistoryItemModel) action,
    TradeHistoryItemModel trade,
  ) async {
    if (_isDownloading) return;
    setState(() => _isDownloading = true);
    await action(trade);
    if (mounted) {
      setState(() => _isDownloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final trade = _detailData?.trade ?? widget.initialTrade;
    final timeline = _detailData?.timeline ?? const <TradeTimelineStepModel>[];
    final isBuy = trade.isBuy;
    final isSell = trade.isSell;
    final stock = Stock.fromDto({
      'symbol': trade.symbol,
      'name': trade.companyName,
      'price': trade.price,
    });

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderSubtle,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Title Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Trade Details & Timeline',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.navyText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        trade.tradeNo,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isBuy
                        ? AppColors.greenLightTint
                        : (isSell ? AppColors.redLightSurface : AppColors.amberLightSurface),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    trade.tradeType,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: isBuy
                          ? AppColors.stockGreen
                          : (isSell ? AppColors.stockRed : AppColors.deepAmber),
                    ),
                  ),
                ),
              ],
            ),
            if (_isLoading) ...[
              const SizedBox(height: 10),
              const LinearProgressIndicator(minHeight: 2),
            ],
            const SizedBox(height: 14),
            const Divider(height: 1, color: AppColors.divider),
            const SizedBox(height: 14),

            // Company Details
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: stock.iconBgColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(stock.icon, color: stock.iconColor, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trade.companyName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navyText,
                        ),
                      ),
                      Text(
                        '${trade.symbol} • ${trade.venue}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Itemized Bill
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: Column(
                children: [
                  _buildModalRow('Shares Executed', '${trade.shares} shares'),
                  _buildModalRow('Execution Price', '₹${trade.price.toStringAsFixed(2)}'),
                  _buildModalRow('Gross Consideration', '₹${trade.totalAmount.toStringAsFixed(2)}', isBold: true),
                  const Divider(height: 14, color: AppColors.divider),
                  _buildModalRow('Brokerage', '₹${trade.brokerage.toStringAsFixed(2)}'),
                  _buildModalRow('STT', '₹${trade.stt.toStringAsFixed(2)}'),
                  _buildModalRow('Stamp Duty', '₹${trade.stampDuty.toStringAsFixed(2)}'),
                  _buildModalRow('Demat Settlement Charge', '₹${trade.depositoryFee.toStringAsFixed(2)}'),
                  if (trade.gst > 0) _buildModalRow('GST', '₹${trade.gst.toStringAsFixed(2)}'),
                  const Divider(height: 14, color: AppColors.divider),
                  _buildModalRow(
                    'Net Settled Amount',
                    '₹${trade.netAmount.toStringAsFixed(2)}',
                    isBold: true,
                    valueColor: AppColors.navyText,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Metadata Pill Row
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.metricCardBgBlue,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      trade.settlementDate.isNotEmpty
                          ? 'Settlement: ${trade.settlementDate}'
                          : 'Date: ${trade.tradeDate}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Counterparty: ${trade.counterparty}',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Trade Timeline Section
            if (timeline.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text(
                'Trade Timeline',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navyText,
                ),
              ),
              const SizedBox(height: 10),
              ...timeline.asMap().entries.map((entry) {
                final idx = entry.key;
                final step = entry.value;
                final isLast = idx == timeline.length - 1;
                final dotColor = step.isCompleted
                    ? AppColors.stockGreen
                    : (step.isInProgress ? AppColors.primaryBlue : AppColors.slateGray400);

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          margin: const EdgeInsets.only(top: 3),
                          decoration: BoxDecoration(
                            color: dotColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        if (!isLast)
                          Container(
                            width: 2,
                            height: 28,
                            color: AppColors.borderSubtle,
                          ),
                      ],
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    step.title,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.navyText,
                                    ),
                                  ),
                                ),
                                if (step.timestamp.isNotEmpty)
                                  Text(
                                    step.timestamp,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                              ],
                            ),
                            if (step.description.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                step.description,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ],

            const SizedBox(height: 16),
            const Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),

            // Quick Actions: Download Contract & Download Trade Receipt
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isDownloading
                        ? null
                        : () => _triggerDownload(widget.onDownloadContract, trade),
                    icon: const Icon(Icons.description_outlined, size: 16),
                    label: const Text('Download Contract', style: TextStyle(fontSize: 11.5)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryBlue,
                      side: const BorderSide(color: AppColors.primaryBlue),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isDownloading
                        ? null
                        : () => _triggerDownload(widget.onDownloadReceipt, trade),
                    icon: const Icon(Icons.download_rounded, size: 16),
                    label: const Text('Trade Receipt', style: TextStyle(fontSize: 11.5)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModalRow(String label, String value, {bool isBold = false, Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
              color: isBold ? AppColors.navyText : AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
              color: valueColor ?? AppColors.navyText,
            ),
          ),
        ],
      ),
    );
  }
}
