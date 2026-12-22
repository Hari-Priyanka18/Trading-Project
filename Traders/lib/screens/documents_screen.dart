import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../models/stock_model.dart';
import '../services/mobile_market_api_service.dart';

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  List<CompanyDocumentItem> _documents = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDocuments();
  }

  Future<void> _fetchDocuments() async {
    final response = await MobileMarketApiService.instance.getAllDocuments();
    if (!mounted) return;
    if (response.isSuccess && response.data != null) {
      setState(() {
        _documents = response.data!;
        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  IconData _iconForCategory(String? category) {
    if (category == null) return Icons.description_outlined;
    final c = category.toLowerCase();
    if (c.contains('annual') || c.contains('report')) {
      return Icons.description_outlined;
    } else if (c.contains('financial') || c.contains('result')) {
      return Icons.receipt_long_outlined;
    } else if (c.contains('shareholder') || c.contains('holding')) {
      return Icons.account_balance_outlined;
    } else if (c.contains('kyc') || c.contains('identity')) {
      return Icons.verified_user_outlined;
    } else if (c.contains('agreement') || c.contains('trade')) {
      return Icons.handshake_outlined;
    }
    return Icons.article_outlined;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.navyText),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Documents & Statements',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.navyText),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _fetchDocuments,
        color: AppColors.primaryBlue,
        child: _isLoading && _documents.isEmpty
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primaryBlue),
              )
            : _documents.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 20),
                        alignment: Alignment.center,
                        child: Column(
                          children: const [
                            Icon(Icons.folder_open_rounded, size: 48, color: AppColors.neutralIcon),
                            SizedBox(height: 12),
                            Text(
                              'No documents or statements available yet',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    itemCount: _documents.length,
                    separatorBuilder: (_, index) => const SizedBox(height: 10),
                    itemBuilder: (ctx, i) {
                      final doc = _documents[i];
                      final icon = _iconForCategory(doc.category);

                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.borderSubtle),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.metricCardBgBlue,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(icon, color: AppColors.primaryBlue, size: 22),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    doc.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.navyText,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    doc.category ?? 'Official Statutory Filing',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${doc.size}${doc.date.isNotEmpty ? ' • ${doc.date}' : ''}',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: AppColors.slateGray400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.download_rounded, color: AppColors.primaryBlue, size: 22),
                              tooltip: 'Download',
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Downloading ${doc.title}...'),
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
