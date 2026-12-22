import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../models/mobile_profile_models.dart';
import '../services/mobile_profile_api_service.dart';

class KycScreen extends StatefulWidget {
  const KycScreen({super.key});

  @override
  State<KycScreen> createState() => _KycScreenState();
}

class _KycScreenState extends State<KycScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  MobileKycData? _kycData;

  @override
  void initState() {
    super.initState();
    _fetchKycDetails();
  }

  // A. Get KYC Details (GET /profile/mobile/kyc or /mobile/kyc)
  Future<void> _fetchKycDetails() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final resp = await MobileProfileApiService.instance.getKycDetails();

    if (!mounted) return;

    if (resp.success && resp.data != null) {
      setState(() {
        _kycData = resp.data;
        _isLoading = false;
        _errorMessage = null;
      });
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = resp.errorMessage.isNotEmpty
            ? resp.errorMessage
            : 'Failed to load KYC details';
      });
    }
  }

  // B. Submit / Update KYC Details (POST /profile/mobile/kyc)
  void _openUpdateKycModal() {
    final formKey = GlobalKey<FormState>();
    final panCtrl = TextEditingController(
      text: _kycData?.panNumberMasked.contains('*') == false ? _kycData?.panNumberMasked : '',
    );
    final nameCtrl = TextEditingController(text: _kycData?.nameOnPan ?? '');
    final aadhaarCtrl = TextEditingController(
      text: _kycData?.aadhaarNumberMasked.contains('X') == false ? _kycData?.aadhaarNumberMasked : '',
    );
    final dobCtrl = TextEditingController();
    final bankCtrl = TextEditingController(text: _kycData?.bankName ?? '');
    final accountCtrl = TextEditingController();
    final ifscCtrl = TextEditingController(text: _kycData?.ifscCode ?? '');

    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Handle Bar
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

                    // Title
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Submit / Update KYC',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.navyText,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: AppColors.slateGray400),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Please provide your government identification and bank details for database verification.',
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 16),

                    // 1. PAN Number
                    _buildTextField(
                      controller: panCtrl,
                      label: 'PAN Number',
                      hint: 'e.g. ABCDE1234F',
                      textCapitalization: TextCapitalization.characters,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'PAN number is required';
                        }
                        if (val.trim().length != 10) {
                          return 'PAN must be 10 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),

                    // 2. Full Name on PAN
                    _buildTextField(
                      controller: nameCtrl,
                      label: 'Name on PAN',
                      hint: 'e.g. Sairam V',
                      textCapitalization: TextCapitalization.words,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Full name is required';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),

                    // 3. Aadhaar Number
                    _buildTextField(
                      controller: aadhaarCtrl,
                      label: 'Aadhaar Number (12 digits)',
                      hint: 'e.g. 123456789012',
                      keyboardType: TextInputType.number,
                      validator: (val) {
                        final clean = (val ?? '').replaceAll(RegExp(r'\D'), '');
                        if (clean.isEmpty) {
                          return 'Aadhaar number is required';
                        }
                        if (clean.length != 12) {
                          return 'Aadhaar must be 12 digits';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),

                    // 4. Date of Birth (YYYY-MM-DD)
                    _buildTextField(
                      controller: dobCtrl,
                      label: 'Date of Birth (YYYY-MM-DD)',
                      hint: 'e.g. 1995-05-15',
                      keyboardType: TextInputType.datetime,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Date of birth is required';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),

                    // 5. Bank Name
                    _buildTextField(
                      controller: bankCtrl,
                      label: 'Bank Name',
                      hint: 'e.g. State Bank of India',
                      textCapitalization: TextCapitalization.words,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Bank name is required';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),

                    // 6. Account Number
                    _buildTextField(
                      controller: accountCtrl,
                      label: 'Bank Account Number',
                      hint: 'e.g. 1234567890',
                      keyboardType: TextInputType.number,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Account number is required';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),

                    // 7. IFSC Code
                    _buildTextField(
                      controller: ifscCtrl,
                      label: 'IFSC Code',
                      hint: 'e.g. SBIN0001234',
                      textCapitalization: TextCapitalization.characters,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'IFSC code is required';
                        }
                        if (val.trim().length != 11) {
                          return 'IFSC code must be 11 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Submit Button
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: isSubmitting
                          ? null
                          : () async {
                              if (!formKey.currentState!.validate()) {
                                return;
                              }

                              setSheetState(() => isSubmitting = true);

                              final req = MobileKycSubmitRequest(
                                panNumber: panCtrl.text.trim().toUpperCase(),
                                panFullName: nameCtrl.text.trim(),
                                aadhaarNumber: aadhaarCtrl.text.replaceAll(RegExp(r'\D'), '').trim(),
                                dateOfBirth: dobCtrl.text.trim(),
                                bankName: bankCtrl.text.trim(),
                                accountNumber: accountCtrl.text.trim(),
                                ifscCode: ifscCtrl.text.trim().toUpperCase(),
                              );

                              final resp = await MobileProfileApiService.instance.submitKyc(req);

                              if (!mounted) return;
                              setSheetState(() => isSubmitting = false);

                              if (resp.success) {
                                if (ctx.mounted) Navigator.pop(ctx);
                                if (!mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(resp.message ?? 'KYC details submitted successfully!'),
                                    backgroundColor: AppColors.stockGreen,
                                  ),
                                );
                                _fetchKycDetails();
                              } else {
                                if (!mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(resp.errorMessage.isNotEmpty
                                        ? resp.errorMessage
                                        : 'Failed to submit KYC details'),
                                    backgroundColor: AppColors.stockRed,
                                  ),
                                );
                              }
                            },
                      child: isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : const Text(
                              'Submit KYC Details',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType? keyboardType,
    TextCapitalization textCapitalization = TextCapitalization.none,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: AppColors.navyText,
          ),
        ),
        const SizedBox(height: 5),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          validator: validator,
          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppColors.navyText),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 12.5, color: AppColors.slateGray400),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            filled: true,
            fillColor: AppColors.scaffoldBg,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.borderSubtle),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.borderSubtle),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  Color _resolveBannerColor(String colorName) {
    switch (colorName.toLowerCase().trim()) {
      case 'green':
      case 'emerald':
        return AppColors.stockGreen;
      case 'orange':
      case 'amber':
        return AppColors.stockAmber;
      case 'red':
        return AppColors.stockRed;
      case 'blue':
      default:
        return AppColors.primaryBlue;
    }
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
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'KYC & Shareholder Verification',
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: AppColors.navyText,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
          : _errorMessage != null && _kycData == null
              ? _buildErrorView()
              : _buildKycBody(_kycData!),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded, size: 48, color: AppColors.stockRed),
            const SizedBox(height: 12),
            Text(
              _errorMessage ?? 'Unable to load KYC details',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: _fetchKycDetails,
              child: const Text('Try Again', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKycBody(MobileKycData kyc) {
    final bannerColor = _resolveBannerColor(kyc.statusColor);
    final isVerified = kyc.kycStatus.toUpperCase() == 'VERIFIED';

    return RefreshIndicator(
      color: AppColors.primaryBlue,
      onRefresh: _fetchKycDetails,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1, 2, 3, 4. Status Header Banner with dynamic data
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [bannerColor, bannerColor.withValues(alpha: 0.85)],
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: bannerColor.withValues(alpha: 0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isVerified ? Icons.verified_user_rounded : Icons.pending_actions_rounded,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              kyc.statusBadgeTitle.trim().isNotEmpty
                                  ? kyc.statusBadgeTitle
                                  : (kyc.kycStatus.trim().isNotEmpty
                                      ? kyc.kycStatus
                                      : (isVerified ? 'KYC Verified' : 'KYC Pending')),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            if (kyc.statusBadgeSubtitle.trim().isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                kyc.statusBadgeSubtitle,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: Colors.white,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // Completion Percentage Bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Completion Progress',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white),
                      ),
                      Text(
                        '${kyc.completionPercentage}%',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: (kyc.completionPercentage / 100).clamp(0.0, 1.0),
                      backgroundColor: Colors.white.withValues(alpha: 0.3),
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                      minHeight: 6,
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Trading Eligibility pill
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          kyc.eligibleToTrade ? Icons.check_circle_rounded : Icons.cancel_rounded,
                          size: 13,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          kyc.eligibleToTrade ? 'Eligible to Trade' : 'Trading Restricted',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 5. Step 1: PAN Card Verification
            _buildKycStepCard(
              title: 'PAN Card Verification',
              subtitle: 'Income Tax Department Linked',
              details: [
                _buildFieldRow('Permanent Account Number', kyc.panNumberMasked),
                _buildFieldRow('Name on PAN', kyc.nameOnPan),
                _buildFieldRow('Status', kyc.panStatus),
              ],
              isVerified: kyc.panVerified,
              icon: Icons.credit_card,
            ),
            const SizedBox(height: 14),

            // 6 & 7. Step 2: Aadhaar e-KYC Verification & Registered Address
            _buildKycStepCard(
              title: 'Aadhaar e-KYC',
              subtitle: 'UIDAI Paperless e-KYC Complete',
              details: [
                _buildFieldRow('Aadhaar Number', kyc.aadhaarNumberMasked),
                _buildFieldRow('Authentication Method', kyc.aadhaarAuthMethod),
                _buildFieldRow('Address Verified', kyc.verifiedAddress),
              ],
              isVerified: kyc.aadhaarVerified,
              icon: Icons.fingerprint,
            ),
            const SizedBox(height: 14),

            // 8 & 9. Step 3: Bank Account & Demat Verification & Internal DP ID
            _buildKycStepCard(
              title: 'Bank & Demat Verification',
              subtitle: 'Internal Share Custody & Payout Desk',
              details: [
                _buildFieldRow('Primary Bank', kyc.bankName),
                _buildFieldRow('Account Number', kyc.accountNumberMasked),
                _buildFieldRow('IFSC Code', kyc.ifscCode),
                _buildFieldRow('Internal DP ID', kyc.internalDpId),
              ],
              isVerified: kyc.bankVerified,
              icon: Icons.account_balance,
            ),
            const SizedBox(height: 18),

            // Shareholder Compliance Policy
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderSubtle, width: 1.2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Atirath Group Internal Trading Policy',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navyText,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'As a verified participant, your internal trades are monitored in compliance with corporate governance bylaws. Share allotments and settlements are deposited directly to your internal Demat ledger.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // B. Submit / Update KYC Button
            OutlinedButton.icon(
              onPressed: _openUpdateKycModal,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Update or Re-Submit Documents'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primaryBlue,
                side: const BorderSide(color: AppColors.primaryBlue),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // 10. Show verification indicators based on backend boolean values
  Widget _buildKycStepCard({
    required String title,
    required String subtitle,
    required List<Widget> details,
    required bool isVerified,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSubtle, width: 1.2),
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
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.metricCardBgBlue,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(icon, color: AppColors.primaryBlue, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navyText,
                            ),
                          ),
                          Text(
                            subtitle,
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
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isVerified ? AppColors.stockGreenLight : AppColors.stockAmberBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isVerified ? Icons.check_circle : Icons.pending,
                      size: 13,
                      color: isVerified ? AppColors.stockGreen : AppColors.stockAmber,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isVerified ? 'VERIFIED' : 'PENDING',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: isVerified ? AppColors.stockGreen : AppColors.stockAmber,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.grayLightBg),
          const SizedBox(height: 10),
          ...details,
        ],
      ),
    );
  }

  Widget _buildFieldRow(String label, String value) {
    final trimmed = value.trim();
    final isEmpty = trimmed.isEmpty || trimmed.toLowerCase() == 'null';
    final displayValue = isEmpty ? 'Not provided' : trimmed;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 6,
            child: Text(
              displayValue,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: isEmpty ? AppColors.textMuted : AppColors.navyText,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
