import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/auth_service.dart';
import '../models/mobile_profile_models.dart';
import '../services/mobile_profile_api_service.dart';
import 'biometric_setup_screen.dart';

// ============================================================================
// 1. KYC & VERIFICATION SCREEN (Figma 9.2)
// ============================================================================
class FigmaKycVerificationScreen extends StatefulWidget {
  const FigmaKycVerificationScreen({super.key});

  @override
  State<FigmaKycVerificationScreen> createState() => _FigmaKycVerificationScreenState();
}

class _FigmaKycVerificationScreenState extends State<FigmaKycVerificationScreen> {
  MobileKycData? _kycData;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadKyc();
  }

  Future<void> _loadKyc() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    final resp = await MobileProfileApiService.instance.getKycDetails();
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (resp.success && resp.data != null) {
        _kycData = resp.data;
        _errorMessage = null;
      } else {
        _errorMessage = resp.errorMessage;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.navyText, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'KYC & Verification',
          style: TextStyle(fontSize: 17.5, fontWeight: FontWeight.w800, color: AppColors.navyText),
        ),
        centerTitle: false,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: _isLoading && _kycData == null
              ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
              : _errorMessage != null && _kycData == null
                  ? _buildSubscreenError(_errorMessage!, _loadKyc)
                  : RefreshIndicator(
                      onRefresh: _loadKyc,
                      color: AppColors.primaryBlue,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                        child: _buildKycContent(context, _kycData!),
                      ),
                    ),
        ),
      ),
    );
  }

  Widget _buildKycContent(BuildContext context, MobileKycData kyc) {
    final isVerified = kyc.kycStatus.toUpperCase() == 'VERIFIED';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Top Banner from backend KYC status
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isVerified ? AppColors.greenLightTint : AppColors.stockAmberBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isVerified ? AppColors.stockGreenBorder : AppColors.stockAmberBorder,
              width: 1.2,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: isVerified ? AppColors.stockGreen : AppColors.stockAmber,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(
                  isVerified ? Icons.check : Icons.access_time_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kyc.statusBadgeTitle.isNotEmpty ? kyc.statusBadgeTitle : kyc.kycStatus,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: isVerified ? AppColors.stockGreen : AppColors.stockAmber,
                      ),
                    ),
                    if (kyc.statusBadgeSubtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        kyc.statusBadgeSubtitle,
                        style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Section 1: Identity Documents
        _buildSectionTitle('IDENTITY DOCUMENTS'),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderSubtle, width: 1.2),
          ),
          child: Column(
            children: [
              _buildDocRow(
                label: 'PAN Card',
                value: kyc.panNumberMasked,
                subtitle: kyc.panStatus,
                verified: kyc.panVerified,
                onView: () => _showDocPreview(context, 'PAN Card', kyc.panNumberMasked, kyc.panStatus),
              ),
              const Divider(height: 1, color: AppColors.divider),
              _buildDocRow(
                label: 'Aadhaar Card',
                value: kyc.aadhaarNumberMasked,
                subtitle: kyc.aadhaarAuthMethod,
                verified: kyc.aadhaarVerified,
                onView: () => _showDocPreview(context, 'Aadhaar Card', kyc.aadhaarNumberMasked, kyc.aadhaarAuthMethod),
              ),
            ],
          ),
        ),
        if (kyc.verifiedAddress.isNotEmpty) ...[
          const SizedBox(height: 18),
          _buildSectionTitle('ADDRESS PROOF'),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderSubtle, width: 1.2),
            ),
            child: _buildDocRow(
              label: 'Verified Address',
              value: kyc.verifiedAddress,
              subtitle: kyc.aadhaarAuthMethod,
              verified: kyc.aadhaarVerified,
              onView: () => _showDocPreview(context, 'Verified Address', kyc.verifiedAddress, kyc.aadhaarAuthMethod),
            ),
          ),
        ],
        if (kyc.bankName.isNotEmpty || kyc.accountNumberMasked.isNotEmpty) ...[
          const SizedBox(height: 18),
          _buildSectionTitle('BANK & DEMAT'),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderSubtle, width: 1.2),
            ),
            child: _buildDocRow(
              label: kyc.bankName,
              value: kyc.accountNumberMasked,
              subtitle: kyc.internalDpId.isNotEmpty ? 'DP ID: ${kyc.internalDpId}' : kyc.ifscCode,
              verified: kyc.bankVerified,
              onView: () => _showDocPreview(context, kyc.bankName, kyc.accountNumberMasked, kyc.ifscCode),
            ),
          ),
        ],
        const SizedBox(height: 24),
      ],
    );
  }

  static Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: AppColors.textSecondary,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  static Widget _buildDocRow({
    required String label,
    required String value,
    required String subtitle,
    required bool verified,
    required VoidCallback onView,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11.0),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: verified ? AppColors.greenLightTint : AppColors.stockAmberBg,
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Icon(
              verified ? Icons.check : Icons.pending_outlined,
              color: verified ? AppColors.stockGreen : AppColors.stockAmber,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.navyText),
                ),
                if (value.isNotEmpty) ...[
                  const SizedBox(height: 1),
                  Text(
                    value,
                    style: const TextStyle(fontSize: 11, fontFamily: 'monospace', color: AppColors.textSecondary),
                  ),
                ],
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
            decoration: BoxDecoration(
              color: verified ? AppColors.greenLightTint : AppColors.stockAmberBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: verified ? AppColors.stockGreenBorder : AppColors.stockAmberBorder),
            ),
            child: Text(
              verified ? 'VERIFIED' : 'PENDING',
              style: TextStyle(
                fontSize: 8.5,
                fontWeight: FontWeight.w800,
                color: verified ? AppColors.stockGreen : AppColors.stockAmber,
              ),
            ),
          ),
          const SizedBox(width: 6),
          IconButton(
            icon: const Icon(Icons.visibility_outlined, size: 18, color: AppColors.primaryBlue),
            onPressed: onView,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  static void _showDocPreview(BuildContext context, String docTitle, String docDetails, String docStatus) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(docTitle, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.navyText)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (docDetails.isNotEmpty)
              Text('Document: $docDetails', style: const TextStyle(color: AppColors.navyText, fontSize: 13)),
            if (docStatus.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(docStatus, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close', style: TextStyle(color: AppColors.primaryBlue)),
          ),
        ],
      ),
    );
  }
}

Widget _buildSubscreenError(String message, VoidCallback onRetry) {
  return Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline_rounded, size: 48, color: AppColors.stockRed),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: onRetry,
            child: const Text('Retry', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    ),
  );
}

// ============================================================================
// 2. BANK & SETTLEMENT ACCOUNTS SCREEN (Figma 9.3)
// ============================================================================
class FigmaBankAccountsScreen extends StatefulWidget {
  const FigmaBankAccountsScreen({super.key});

  @override
  State<FigmaBankAccountsScreen> createState() => _FigmaBankAccountsScreenState();
}

class _FigmaBankAccountsScreenState extends State<FigmaBankAccountsScreen> {
  MobileBankAccountsPageData? _bankPageData;
  bool _isLoading = true;
  String? _errorMessage;

  List<MobileBankAccount> get _accounts => _bankPageData?.accounts ?? const [];

  @override
  void initState() {
    super.initState();
    _loadAccounts();
  }

  Future<void> _loadAccounts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    final resp = await MobileProfileApiService.instance.getBankAccountsPage();
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (resp.success && resp.data != null) {
        _bankPageData = resp.data;
        _errorMessage = null;
      } else {
        _errorMessage = resp.errorMessage;
      }
    });
  }

  void _showAddBankSheet() {
    final bankCtrl = TextEditingController();
    final accCtrl = TextEditingController();
    final ifscCtrl = TextEditingController();
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Add Bank Account',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.navyText),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: AppColors.slateGray400),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: bankCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Bank Name',
                    hintText: 'e.g. State Bank of India',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: accCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Account Number',
                    hintText: 'e.g. 1234567890',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: ifscCtrl,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'IFSC Code',
                    hintText: 'e.g. SBIN0001234',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: isSaving
                      ? null
                      : () async {
                          if (bankCtrl.text.trim().isEmpty || accCtrl.text.trim().isEmpty || ifscCtrl.text.trim().isEmpty) {
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              const SnackBar(content: Text('Please fill all bank details')),
                            );
                            return;
                          }
                          setSheetState(() => isSaving = true);
                          final resp = await MobileProfileApiService.instance.addBankAccount({
                            'bankName': bankCtrl.text.trim(),
                            'accountNumber': accCtrl.text.trim(),
                            'ifscCode': ifscCtrl.text.trim().toUpperCase(),
                          });
                          if (!mounted) return;
                          setSheetState(() => isSaving = false);
                          if (resp.success) {
                            if (ctx.mounted) Navigator.pop(ctx);
                            if (resp.data != null) {
                              setState(() {
                                _bankPageData = resp.data;
                                _errorMessage = null;
                              });
                            } else {
                              _loadAccounts();
                            }
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              SnackBar(
                                content: Text(resp.message ?? 'Bank account added successfully'),
                                backgroundColor: AppColors.stockGreen,
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              SnackBar(
                                content: Text(resp.errorMessage),
                                backgroundColor: AppColors.stockRed,
                              ),
                            );
                          }
                        },
                  child: isSaving
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Add Account (Penny Drop)', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canAdd = _bankPageData?.canAddAccount ?? true;
    final settlementNote = _bankPageData?.settlementNote ?? '';

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.navyText, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Bank Accounts',
          style: TextStyle(fontSize: 17.5, fontWeight: FontWeight.w800, color: AppColors.navyText),
        ),
        centerTitle: false,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: _isLoading && _bankPageData == null
              ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
              : _errorMessage != null && _bankPageData == null
                  ? _buildSubscreenError(_errorMessage!, _loadAccounts)
                  : RefreshIndicator(
                      onRefresh: _loadAccounts,
                      color: AppColors.primaryBlue,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (_accounts.isEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: AppColors.borderSubtle, width: 1.2),
                                ),
                                child: Column(
                                  children: const [
                                    Icon(Icons.account_balance_outlined, size: 42, color: AppColors.neutralIcon),
                                    SizedBox(height: 10),
                                    Text(
                                      'No bank accounts linked yet',
                                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.navyText),
                                    ),
                                  ],
                                ),
                              )
                            else
                              for (final acc in _accounts) ...[
                                _buildBankCard(
                                  id: acc.id,
                                  bankName: acc.bankName,
                                  accountNo: acc.accountNumber,
                                  type: acc.accountType,
                                  ifsc: acc.ifscCode,
                                  upi: acc.upiId,
                                  isPrimary: acc.isPrimary,
                                ),
                                const SizedBox(height: 12),
                              ],
                            if (canAdd) ...[
                              const SizedBox(height: 6),
                              InkWell(
                                onTap: _showAddBankSheet,
                                borderRadius: BorderRadius.circular(14),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.4), width: 1.2, style: BorderStyle.solid),
                                  ),
                                  alignment: Alignment.center,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: const [
                                      Icon(Icons.add, color: AppColors.primaryBlue, size: 18),
                                      SizedBox(width: 6),
                                      Text(
                                        'Add Bank Account',
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primaryBlue,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                            if (settlementNote.isNotEmpty) ...[
                              const SizedBox(height: 18),
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppColors.stockBlueBg,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: AppColors.stockBlueBorder),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(Icons.info_outline, color: AppColors.primaryBlue, size: 20),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        settlementNote,
                                        style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary, height: 1.35),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
        ),
      ),
    );
  }

  Widget _buildBankCard({
    dynamic id,
    required String bankName,
    required String accountNo,
    required String type,
    required String ifsc,
    required String? upi,
    required bool isPrimary,
  }) {
    final footerParts = <String>[
      if (type.isNotEmpty) type,
      if (ifsc.isNotEmpty) 'IFSC: $ifsc',
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isPrimary ? AppColors.primaryBlue.withValues(alpha: 0.3) : AppColors.borderSubtle, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.stockBlueBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.account_balance_rounded, color: AppColors.primaryBlue, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            bankName,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.navyText),
                          ),
                        ),
                        if (isPrimary) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.stockBlueBg,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: AppColors.stockBlueBorder),
                            ),
                            child: const Text(
                              'PRIMARY',
                              style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w800, color: AppColors.primaryBlue),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (accountNo.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        accountNo,
                        style: const TextStyle(fontSize: 13, fontFamily: 'monospace', fontWeight: FontWeight.w600, color: AppColors.navyText),
                      ),
                    ],
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (!isPrimary && id != null && id.toString().isNotEmpty)
                    GestureDetector(
                      onTap: () async {
                        final resp = await MobileProfileApiService.instance.setPrimaryBankAccount(id);
                        if (!mounted) return;
                        if (resp.success) {
                          if (resp.data != null) {
                            setState(() => _bankPageData = resp.data);
                          } else {
                            _loadAccounts();
                          }
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(resp.message ?? 'Primary settlement account updated'),
                              backgroundColor: AppColors.stockGreen,
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(resp.errorMessage),
                              backgroundColor: AppColors.stockRed,
                            ),
                          );
                        }
                      },
                      child: const Text('Set Primary', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primaryBlue)),
                    ),
                ],
              ),
            ],
          ),
          if (footerParts.isNotEmpty || (upi != null && upi.isNotEmpty)) ...[
            const SizedBox(height: 10),
            const Divider(height: 1, color: AppColors.divider),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  footerParts.join(' · '),
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
                if (upi != null && upi.isNotEmpty)
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: AppColors.stockPurpleBg,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: AppColors.stockPurpleBorder),
                        ),
                        child: const Text('UPI', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w800, color: AppColors.stockPurple)),
                      ),
                      const SizedBox(width: 4),
                      Text(upi, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    ],
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ============================================================================
// 3. SECURITY SETTINGS SCREEN (Figma 9.4)
// ============================================================================
class FigmaSecurityScreen extends StatefulWidget {
  const FigmaSecurityScreen({super.key});

  @override
  State<FigmaSecurityScreen> createState() => _FigmaSecurityScreenState();
}

class _FigmaSecurityScreenState extends State<FigmaSecurityScreen> {
  MobileSecuritySettings? _security;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadSecuritySettings();
  }

  Future<void> _loadSecuritySettings() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    final resp = await MobileProfileApiService.instance.getSecuritySettings();
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (resp.success && resp.data != null) {
        _security = resp.data;
        _errorMessage = null;
      } else {
        _errorMessage = resp.errorMessage;
      }
    });
  }

  Future<void> _handleToggle2fa(bool val) async {
    final prev = _security;
    if (prev == null) return;
    setState(() {
      _security = MobileSecuritySettings(
        twoFactorEnabled: val,
        twoFactorSubtitle: prev.twoFactorSubtitle,
        loginAlertsEnabled: prev.loginAlertsEnabled,
        loginAlertsSubtitle: prev.loginAlertsSubtitle,
        biometricSupported: prev.biometricSupported,
        biometricEnabled: prev.biometricEnabled,
        lastPasswordChanged: prev.lastPasswordChanged,
        activeDevicesCount: prev.activeDevicesCount,
        activeDevicesSummary: prev.activeDevicesSummary,
      );
    });
    final resp = await MobileProfileApiService.instance.toggle2fa(val);
    if (!mounted) return;
    if (resp.success && resp.data != null) {
      setState(() => _security = resp.data);
      if (resp.message != null && resp.message!.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(resp.message!)),
        );
      }
    } else {
      setState(() => _security = prev);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(resp.errorMessage),
          backgroundColor: AppColors.stockRed,
        ),
      );
    }
  }

  Future<void> _handleToggleLoginAlerts(bool val) async {
    final prev = _security;
    if (prev == null) return;
    setState(() {
      _security = MobileSecuritySettings(
        twoFactorEnabled: prev.twoFactorEnabled,
        twoFactorSubtitle: prev.twoFactorSubtitle,
        loginAlertsEnabled: val,
        loginAlertsSubtitle: prev.loginAlertsSubtitle,
        biometricSupported: prev.biometricSupported,
        biometricEnabled: prev.biometricEnabled,
        lastPasswordChanged: prev.lastPasswordChanged,
        activeDevicesCount: prev.activeDevicesCount,
        activeDevicesSummary: prev.activeDevicesSummary,
      );
    });
    final resp = await MobileProfileApiService.instance.toggleLoginAlerts(val);
    if (!mounted) return;
    if (resp.success && resp.data != null) {
      setState(() => _security = resp.data);
      if (resp.message != null && resp.message!.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(resp.message!)),
        );
      }
    } else {
      setState(() => _security = prev);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(resp.errorMessage),
          backgroundColor: AppColors.stockRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBiometricOn = AuthService.instance.isBiometricEnabled;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.navyText, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Security',
          style: TextStyle(fontSize: 17.5, fontWeight: FontWeight.w800, color: AppColors.navyText),
        ),
        centerTitle: false,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: _isLoading && _security == null
              ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
              : _errorMessage != null && _security == null
                  ? _buildSubscreenError(_errorMessage!, _loadSecuritySettings)
                  : RefreshIndicator(
                      onRefresh: _loadSecuritySettings,
                      color: AppColors.primaryBlue,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Section 1: Authentication
                            _buildSectionHeader('AUTHENTICATION'),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.borderSubtle, width: 1.2),
                              ),
                              child: Column(
                                children: [
                                  // Change Password
                                  _buildActionItem(
                                    icon: Icons.key_rounded,
                                    title: 'Change Password',
                                    subtitle: _security!.lastPasswordChanged,
                                    action: TextButton(
                                      onPressed: () {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Password change dialog opened.')),
                                        );
                                      },
                                      child: const Text('Change', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.primaryBlue)),
                                    ),
                                  ),
                                  const Divider(height: 1, color: AppColors.divider),

                                  // Biometric Login
                                  _buildActionItem(
                                    icon: Icons.fingerprint_rounded,
                                    title: 'Biometric Login',
                                    subtitle: isBiometricOn
                                        ? 'Enabled on this device'
                                        : (_security!.biometricEnabled ? 'Enabled' : 'Disabled'),
                                    action: Switch(
                                      value: isBiometricOn,
                                      activeThumbColor: AppColors.primaryBlue,
                                      onChanged: (val) async {
                                        if (val) {
                                          await Navigator.push(
                                            context,
                                            MaterialPageRoute(builder: (_) => const BiometricSetupScreen(isFromSettings: true)),
                                          );
                                        } else {
                                          await AuthService.instance.disableBiometric();
                                        }
                                        if (mounted) setState(() {});
                                      },
                                    ),
                                  ),
                                  const Divider(height: 1, color: AppColors.divider),

                                  // 2FA
                                  _buildActionItem(
                                    icon: Icons.smartphone_rounded,
                                    title: 'Two-Factor Auth (2FA)',
                                    subtitle: _security!.twoFactorSubtitle.isNotEmpty
                                        ? _security!.twoFactorSubtitle
                                        : (_security!.twoFactorEnabled ? 'Enabled' : 'Disabled'),
                                    action: Switch(
                                      value: _security!.twoFactorEnabled,
                                      activeThumbColor: AppColors.primaryBlue,
                                      onChanged: _handleToggle2fa,
                                    ),
                                  ),
                                  const Divider(height: 1, color: AppColors.divider),

                                  // Login Alerts
                                  _buildActionItem(
                                    icon: Icons.notifications_active_outlined,
                                    title: 'Login Alerts',
                                    subtitle: _security!.loginAlertsSubtitle.isNotEmpty
                                        ? _security!.loginAlertsSubtitle
                                        : (_security!.loginAlertsEnabled ? 'Enabled' : 'Disabled'),
                                    action: Switch(
                                      value: _security!.loginAlertsEnabled,
                                      activeThumbColor: AppColors.primaryBlue,
                                      onChanged: _handleToggleLoginAlerts,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Section 2: Devices & Sessions
                            _buildSectionHeader('DEVICES & SESSIONS'),
                            const SizedBox(height: 6),
                            InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const FigmaActiveDevicesScreen()),
                                ).then((_) => _loadSecuritySettings());
                              },
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: AppColors.borderSubtle, width: 1.2),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: AppColors.metricCardBgBlue,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      alignment: Alignment.center,
                                      child: const Icon(Icons.devices_rounded, color: AppColors.primaryBlue, size: 20),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Active Devices',
                                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.navyText),
                                          ),
                                          const SizedBox(height: 1),
                                          Text(
                                            _security!.activeDevicesSummary.isNotEmpty
                                                ? _security!.activeDevicesSummary
                                                : '${_security!.activeDevicesCount} device(s)',
                                            style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(Icons.chevron_right, color: AppColors.textMuted, size: 20),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Section 3: Account Actions
                            _buildSectionHeader('ACCOUNT ACTIONS'),
                            const SizedBox(height: 6),
                            InkWell(
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    backgroundColor: Colors.white,
                                    title: const Text('Sign Out Everywhere?', style: TextStyle(fontWeight: FontWeight.w700)),
                                    content: const Text('This will log out all other active sessions and devices.'),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                                      TextButton(
                                        onPressed: () async {
                                          Navigator.pop(ctx);
                                          final resp = await MobileProfileApiService.instance.signOutAllSecurity();
                                          if (!mounted) return;
                                          ScaffoldMessenger.of(this.context).showSnackBar(
                                            SnackBar(
                                              content: Text(resp.success
                                                  ? (resp.message ?? 'All other sessions signed out.')
                                                  : resp.errorMessage),
                                              backgroundColor: resp.success ? AppColors.stockGreen : AppColors.stockRed,
                                            ),
                                          );
                                          if (resp.success) _loadSecuritySettings();
                                        },
                                        child: const Text('Sign Out', style: TextStyle(color: AppColors.stockRed)),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: AppColors.borderSubtle, width: 1.2),
                                ),
                                child: Row(
                                  children: const [
                                    Icon(Icons.logout_rounded, color: AppColors.stockRed, size: 20),
                                    SizedBox(width: 14),
                                    Expanded(
                                      child: Text(
                                        'Sign Out of All Devices',
                                        style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.stockRed),
                                      ),
                                    ),
                                    Icon(Icons.chevron_right, color: AppColors.stockRed, size: 18),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2.0),
      child: Text(
        title,
        style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: AppColors.textSecondary, letterSpacing: 1.2),
      ),
    );
  }

  Widget _buildActionItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget action,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.grayLightBg,
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: AppColors.navyText, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.navyText)),
                Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
          action,
        ],
      ),
    );
  }
}

// ============================================================================
// 4. ACTIVE DEVICES SCREEN (Figma 9.5)
// ============================================================================
class FigmaActiveDevicesScreen extends StatefulWidget {
  const FigmaActiveDevicesScreen({super.key});

  @override
  State<FigmaActiveDevicesScreen> createState() => _FigmaActiveDevicesScreenState();
}

class _FigmaActiveDevicesScreenState extends State<FigmaActiveDevicesScreen> {
  MobileActiveDevicesPageData? _devicesData;
  bool _isLoading = true;
  String? _errorMessage;

  List<MobileActiveDevice> get _devices => _devicesData?.devices ?? const [];

  @override
  void initState() {
    super.initState();
    _loadDevices();
  }

  Future<void> _loadDevices() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    final resp = await MobileProfileApiService.instance.getActiveDevicesPage();
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (resp.success && resp.data != null) {
        _devicesData = resp.data;
        _errorMessage = null;
      } else {
        _errorMessage = resp.errorMessage;
      }
    });
  }

  Future<void> _signOutDevice(dynamic deviceId, String name) async {
    final resp = await MobileProfileApiService.instance.signOutDevice(deviceId);
    if (!mounted) return;
    if (resp.success) {
      if (resp.data != null) {
        setState(() => _devicesData = resp.data);
      } else {
        _loadDevices();
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(resp.message ?? 'Signed out from $name.'),
          backgroundColor: AppColors.stockGreen,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(resp.errorMessage),
          backgroundColor: AppColors.stockRed,
        ),
      );
    }
  }

  Future<void> _signOutAllDevices() async {
    final resp = await MobileProfileApiService.instance.signOutAllDevices();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(resp.success
            ? (resp.message ?? 'All other devices signed out.')
            : resp.errorMessage),
        backgroundColor: resp.success ? AppColors.stockGreen : AppColors.stockRed,
      ),
    );
    if (resp.success) {
      _loadDevices();
    }
  }

  @override
  Widget build(BuildContext context) {
    final infoText = (_devicesData?.infoText ?? '').isNotEmpty
        ? _devicesData!.infoText
        : (_devicesData != null
            ? '${_devicesData!.totalDevices} active device(s)'
            : '');

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.navyText, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Active Devices',
          style: TextStyle(fontSize: 17.5, fontWeight: FontWeight.w800, color: AppColors.navyText),
        ),
        actions: [
          if (_devices.any((d) => !d.isCurrent))
            TextButton(
              onPressed: _signOutAllDevices,
              child: const Text('Sign Out All', style: TextStyle(color: AppColors.stockRed, fontWeight: FontWeight.w700, fontSize: 12)),
            ),
        ],
        centerTitle: false,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: _isLoading && _devicesData == null
              ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
              : _errorMessage != null && _devicesData == null
                  ? _buildSubscreenError(_errorMessage!, _loadDevices)
                  : RefreshIndicator(
                      onRefresh: _loadDevices,
                      color: AppColors.primaryBlue,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (infoText.isNotEmpty) ...[
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppColors.stockBlueBg,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: AppColors.stockBlueBorder),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(Icons.info_outline, color: AppColors.primaryBlue, size: 20),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        infoText,
                                        style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary, height: 1.35),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],
                            if (_devices.isEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: AppColors.borderSubtle, width: 1.2),
                                ),
                                child: Column(
                                  children: const [
                                    Icon(Icons.devices_outlined, size: 42, color: AppColors.neutralIcon),
                                    SizedBox(height: 10),
                                    Text(
                                      'No active devices found',
                                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.navyText),
                                    ),
                                  ],
                                ),
                              )
                            else
                              for (final d in _devices) ...[
                                _buildDeviceCard(
                                  deviceId: d.deviceId,
                                  name: d.deviceName,
                                  os: [d.os, d.location].where((s) => s.isNotEmpty).join(' · '),
                                  lastActive: d.lastActive,
                                  icon: d.os.toLowerCase().contains('mac') ||
                                          d.os.toLowerCase().contains('windows') ||
                                          d.deviceType.toLowerCase().contains('desktop')
                                      ? Icons.laptop_mac_rounded
                                      : Icons.phone_android_rounded,
                                  isCurrent: d.isCurrent,
                                  context: context,
                                ),
                                const SizedBox(height: 12),
                              ],
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
                    ),
        ),
      ),
    );
  }

  Widget _buildDeviceCard({
    required dynamic deviceId,
    required String name,
    required String os,
    required String lastActive,
    required IconData icon,
    required bool isCurrent,
    required BuildContext context,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isCurrent ? AppColors.primaryBlue.withValues(alpha: 0.3) : AppColors.borderSubtle, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: isCurrent ? AppColors.primaryBlue : AppColors.grayLightBg,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: isCurrent ? Colors.white : AppColors.navyText, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      name,
                      style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: AppColors.navyText),
                    ),
                    if (isCurrent) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.greenLightTint,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text('ONLINE', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w800, color: AppColors.stockGreen)),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(os, style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                const SizedBox(height: 1),
                Text(lastActive, style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted)),
              ],
            ),
          ),
          if (!isCurrent)
            TextButton(
              onPressed: () => _signOutDevice(deviceId, name),
              child: const Text('Sign Out', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.stockRed)),
            ),
        ],
      ),
    );
  }
}

// ============================================================================
// 5. DOCUMENTS SCREEN (Figma 9.7)
// ============================================================================
class FigmaDocumentsScreen extends StatefulWidget {
  const FigmaDocumentsScreen({super.key});

  @override
  State<FigmaDocumentsScreen> createState() => _FigmaDocumentsScreenState();
}

class _FigmaDocumentsScreenState extends State<FigmaDocumentsScreen> {
  MobileDocumentsPageData? _docsPage;
  bool _isLoading = true;
  String? _errorMessage;

  List<MobileDocumentGroup> get _groups =>
      (_docsPage?.groups ?? const []).where((g) => g.documents.isNotEmpty).toList();

  @override
  void initState() {
    super.initState();
    _loadDocs();
  }

  Future<void> _loadDocs() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    final resp = await MobileProfileApiService.instance.getDocumentsGrouped();
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (resp.success && resp.data != null) {
        _docsPage = resp.data;
        _errorMessage = null;
      } else {
        _errorMessage = resp.errorMessage;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.navyText, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Documents',
          style: TextStyle(fontSize: 17.5, fontWeight: FontWeight.w800, color: AppColors.navyText),
        ),
        centerTitle: false,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: _isLoading && _docsPage == null
              ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
              : _errorMessage != null && _docsPage == null
                  ? _buildSubscreenError(_errorMessage!, _loadDocs)
                  : RefreshIndicator(
                      onRefresh: _loadDocs,
                      color: AppColors.primaryBlue,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (_groups.isEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: AppColors.borderSubtle, width: 1.2),
                                ),
                                child: Column(
                                  children: const [
                                    Icon(Icons.folder_open_rounded, size: 44, color: AppColors.neutralIcon),
                                    SizedBox(height: 10),
                                    Text(
                                      'No documents available yet',
                                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.navyText),
                                    ),
                                  ],
                                ),
                              )
                            else
                              for (final group in _groups) ...[
                                _buildDocGroup(group.groupTitle, group.documents, context),
                                const SizedBox(height: 16),
                              ],
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
        ),
      ),
    );
  }

  Widget _buildDocGroup(String title, List<MobileDocumentItem> docs, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2.0),
          child: Text(
            title,
            style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: AppColors.textSecondary, letterSpacing: 1.2),
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderSubtle, width: 1.2),
          ),
          child: Column(
            children: docs.asMap().entries.map((entry) {
              final idx = entry.key;
              final doc = entry.value;
              final metaParts = <String>[
                if (doc.subtitle.isNotEmpty)
                  doc.subtitle
                else if (doc.uploadDate.isNotEmpty)
                  doc.uploadDate,
                if (doc.fileType.isNotEmpty) doc.fileType,
                if (doc.fileSize.isNotEmpty) doc.fileSize,
              ];
              return Column(
                children: [
                  if (idx > 0) const Divider(height: 1, color: AppColors.divider),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10.0),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.redLightSurface,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: const Icon(Icons.picture_as_pdf_rounded, color: AppColors.stockRed, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(doc.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.navyText)),
                                  ),
                                  if (doc.verified) ...[
                                    const SizedBox(width: 6),
                                    const Icon(Icons.verified_rounded, color: AppColors.stockGreen, size: 14),
                                  ],
                                ],
                              ),
                              if (metaParts.isNotEmpty)
                                Text(metaParts.join(' · '), style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.file_download_outlined, color: AppColors.primaryBlue, size: 20),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Downloading ${doc.name}...')));
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// 6. APP SETTINGS SCREEN (Figma 9.8)
// ============================================================================
class FigmaSettingsScreen extends StatefulWidget {
  const FigmaSettingsScreen({super.key});

  @override
  State<FigmaSettingsScreen> createState() => _FigmaSettingsScreenState();
}

class _FigmaSettingsScreenState extends State<FigmaSettingsScreen> {
  MobileAppSettings? _settings;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    final resp = await MobileProfileApiService.instance.getAppSettings();
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (resp.success && resp.data != null) {
        _settings = resp.data;
        _errorMessage = null;
      } else {
        _errorMessage = resp.errorMessage;
      }
    });
  }

  Future<void> _updateSettings(MobileAppSettings updated) async {
    final prev = _settings;
    setState(() => _settings = updated);
    final resp = await MobileProfileApiService.instance.updateAppSettings(updated.toJson());
    if (!mounted) return;
    if (resp.success && resp.data != null) {
      setState(() => _settings = resp.data);
    } else if (!resp.success) {
      setState(() => _settings = prev);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(resp.errorMessage),
          backgroundColor: AppColors.stockRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.navyText, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Settings',
          style: TextStyle(fontSize: 17.5, fontWeight: FontWeight.w800, color: AppColors.navyText),
        ),
        centerTitle: false,
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: _isLoading && _settings == null
              ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
              : _errorMessage != null && _settings == null
                  ? Center(child: _buildSubscreenError(_errorMessage!, _loadSettings))
                  : RefreshIndicator(
                      onRefresh: _loadSettings,
                      color: AppColors.primaryBlue,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Section 1: Display
                            _buildSectionHeader('DISPLAY'),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.borderSubtle, width: 1.2),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: const [
                                            Text('Theme', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.navyText)),
                                            SizedBox(height: 2),
                                            Text('Choose your preferred theme', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: ['Dark', 'Light', 'Auto'].map((theme) {
                                          final isSelected = _settings!.theme.toLowerCase() == theme.toLowerCase();
                                          return GestureDetector(
                                            onTap: () {
                                              _updateSettings(MobileAppSettings(
                                                theme: theme,
                                                language: _settings!.language,
                                                currency: _settings!.currency,
                                                tradeAlerts: _settings!.tradeAlerts,
                                                negotiationUpdates: _settings!.negotiationUpdates,
                                                escrowAlerts: _settings!.escrowAlerts,
                                                portfolioAlerts: _settings!.portfolioAlerts,
                                                marketUpdates: _settings!.marketUpdates,
                                                securityAlerts: _settings!.securityAlerts,
                                                appVersion: _settings!.appVersion,
                                              ));
                                            },
                                            child: Container(
                                              margin: const EdgeInsets.only(left: 4),
                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                              decoration: BoxDecoration(
                                                color: isSelected ? AppColors.primaryBlue : AppColors.grayLightBg,
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                theme,
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color: isSelected ? Colors.white : AppColors.textSecondary,
                                                ),
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                  ),
                                  if (_settings!.language.isNotEmpty && _settings!.language.toLowerCase() != 'null') ...[
                                    const SizedBox(height: 12),
                                    const Divider(height: 1, color: AppColors.divider),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        const Expanded(
                                          child: Text('Language', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.navyText)),
                                        ),
                                        const SizedBox(width: 12),
                                        Flexible(
                                          child: Text(
                                            _settings!.language,
                                            textAlign: TextAlign.right,
                                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primaryBlue),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                  if (_settings!.currency.isNotEmpty && _settings!.currency.toLowerCase() != 'null') ...[
                                    const SizedBox(height: 12),
                                    const Divider(height: 1, color: AppColors.divider),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        const Expanded(
                                          child: Text('Currency Display', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.navyText)),
                                        ),
                                        const SizedBox(width: 12),
                                        Flexible(
                                          child: Text(
                                            _settings!.currency,
                                            textAlign: TextAlign.right,
                                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primaryBlue),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Section 2: Notifications
                            _buildSectionHeader('NOTIFICATIONS'),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.borderSubtle, width: 1.2),
                              ),
                              child: Column(
                                children: [
                                  _buildSwitchTile('Trade Alerts', 'Order executions and updates', _settings!.tradeAlerts, (v) {
                                    _updateSettings(MobileAppSettings(
                                      theme: _settings!.theme,
                                      language: _settings!.language,
                                      currency: _settings!.currency,
                                      tradeAlerts: v,
                                      negotiationUpdates: _settings!.negotiationUpdates,
                                      escrowAlerts: _settings!.escrowAlerts,
                                      portfolioAlerts: _settings!.portfolioAlerts,
                                      marketUpdates: _settings!.marketUpdates,
                                      securityAlerts: _settings!.securityAlerts,
                                      appVersion: _settings!.appVersion,
                                    ));
                                  }),
                                  const Divider(height: 1, color: AppColors.divider),
                                  _buildSwitchTile('Negotiation Updates', 'New offers and responses', _settings!.negotiationUpdates, (v) {
                                    _updateSettings(MobileAppSettings(
                                      theme: _settings!.theme,
                                      language: _settings!.language,
                                      currency: _settings!.currency,
                                      tradeAlerts: _settings!.tradeAlerts,
                                      negotiationUpdates: v,
                                      escrowAlerts: _settings!.escrowAlerts,
                                      portfolioAlerts: _settings!.portfolioAlerts,
                                      marketUpdates: _settings!.marketUpdates,
                                      securityAlerts: _settings!.securityAlerts,
                                      appVersion: _settings!.appVersion,
                                    ));
                                  }),
                                  const Divider(height: 1, color: AppColors.divider),
                                  _buildSwitchTile('Escrow Alerts', 'Funding and transfer status', _settings!.escrowAlerts, (v) {
                                    _updateSettings(MobileAppSettings(
                                      theme: _settings!.theme,
                                      language: _settings!.language,
                                      currency: _settings!.currency,
                                      tradeAlerts: _settings!.tradeAlerts,
                                      negotiationUpdates: _settings!.negotiationUpdates,
                                      escrowAlerts: v,
                                      portfolioAlerts: _settings!.portfolioAlerts,
                                      marketUpdates: _settings!.marketUpdates,
                                      securityAlerts: _settings!.securityAlerts,
                                      appVersion: _settings!.appVersion,
                                    ));
                                  }),
                                  const Divider(height: 1, color: AppColors.divider),
                                  _buildSwitchTile('Portfolio Alerts', 'Significant P&L changes', _settings!.portfolioAlerts, (v) {
                                    _updateSettings(MobileAppSettings(
                                      theme: _settings!.theme,
                                      language: _settings!.language,
                                      currency: _settings!.currency,
                                      tradeAlerts: _settings!.tradeAlerts,
                                      negotiationUpdates: _settings!.negotiationUpdates,
                                      escrowAlerts: _settings!.escrowAlerts,
                                      portfolioAlerts: v,
                                      marketUpdates: _settings!.marketUpdates,
                                      securityAlerts: _settings!.securityAlerts,
                                      appVersion: _settings!.appVersion,
                                    ));
                                  }),
                                  const Divider(height: 1, color: AppColors.divider),
                                  _buildSwitchTile('Market Updates', 'Price and volume alerts', _settings!.marketUpdates, (v) {
                                    _updateSettings(MobileAppSettings(
                                      theme: _settings!.theme,
                                      language: _settings!.language,
                                      currency: _settings!.currency,
                                      tradeAlerts: _settings!.tradeAlerts,
                                      negotiationUpdates: _settings!.negotiationUpdates,
                                      escrowAlerts: _settings!.escrowAlerts,
                                      portfolioAlerts: _settings!.portfolioAlerts,
                                      marketUpdates: v,
                                      securityAlerts: _settings!.securityAlerts,
                                      appVersion: _settings!.appVersion,
                                    ));
                                  }),
                                  const Divider(height: 1, color: AppColors.divider),
                                  _buildSwitchTile('Security Alerts', 'Login alerts and password changes', _settings!.securityAlerts, (v) {
                                    _updateSettings(MobileAppSettings(
                                      theme: _settings!.theme,
                                      language: _settings!.language,
                                      currency: _settings!.currency,
                                      tradeAlerts: _settings!.tradeAlerts,
                                      negotiationUpdates: _settings!.negotiationUpdates,
                                      escrowAlerts: _settings!.escrowAlerts,
                                      portfolioAlerts: _settings!.portfolioAlerts,
                                      marketUpdates: _settings!.marketUpdates,
                                      securityAlerts: v,
                                      appVersion: _settings!.appVersion,
                                    ));
                                  }),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Section 3: About
                            _buildSectionHeader('ABOUT'),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.borderSubtle, width: 1.2),
                              ),
                              child: Column(
                                children: [
                                  if (_settings!.appVersion.isNotEmpty && _settings!.appVersion.toLowerCase() != 'null') ...[
                                    _buildRowItem('App Version', value: _settings!.appVersion),
                                    const Divider(height: 1, color: AppColors.divider),
                                  ],
                                  _buildRowItem('Terms of Service', showChevron: true),
                                  const Divider(height: 1, color: AppColors.divider),
                                  _buildRowItem('Privacy Policy', showChevron: true),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2.0),
      child: Text(
        title,
        style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: AppColors.textSecondary, letterSpacing: 1.2),
      ),
    );
  }

  Widget _buildSwitchTile(String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.navyText)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch(
            value: value,
            activeThumbColor: AppColors.primaryBlue,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildRowItem(String title, {String? value, bool showChevron = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.navyText),
            ),
          ),
          if (value != null && value.trim().isNotEmpty && value.trim().toLowerCase() != 'null') ...[
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                value.trim(),
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ),
          ] else if (showChevron) ...[
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.slateGray400),
          ],
        ],
      ),
    );
  }
}
