import 'package:flutter/material.dart';
import '../../../core/app_colors.dart';
import '../../../models/registration_data.dart';
import '../widgets/registration_stepper.dart';

class RegStep3Preview extends StatefulWidget {
  final RegistrationData data;
  final VoidCallback onPrevious;
  final VoidCallback onEditBasicDetails;
  final VoidCallback onEditKycDetails;
  final Future<void> Function() onSubmitApplication;

  const RegStep3Preview({
    super.key,
    required this.data,
    required this.onPrevious,
    required this.onEditBasicDetails,
    required this.onEditKycDetails,
    required this.onSubmitApplication,
  });

  @override
  State<RegStep3Preview> createState() => _RegStep3PreviewState();
}

class _RegStep3PreviewState extends State<RegStep3Preview> {
  bool _isSubmitting = false;

  Future<void> _handleSubmit() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);
    try {
      await widget.onSubmitApplication();
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  String _val(String s) => s.trim().isNotEmpty ? s.trim() : '—';

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final bool isCorporate = data.accountType == 'CORPORATE';
    final List<String> uploadedDocs = [
      if (data.profilePhotoPath != null && data.profilePhotoPath!.trim().isNotEmpty)
        'Live Photo (Selfie)',
      if (data.addressProofName != null && data.addressProofName!.trim().isNotEmpty)
        data.addressProofName!.trim(),
      if (data.identityProofName != null && data.identityProofName!.trim().isNotEmpty)
        data.identityProofName!.trim(),
      if (data.bankProofName != null && data.bankProofName!.trim().isNotEmpty)
        data.bankProofName!.trim(),
    ];

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final bool twoCol = constraints.maxWidth >= 460;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: _isSubmitting ? null : widget.onPrevious,
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.arrow_back_rounded,
                          size: 16,
                          color: AppColors.navyDark,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Previous',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.navyDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Text(
                    'Step 3 of 4',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const RegistrationStepper(activeStep: 3),
              const SizedBox(height: 20),

              const Text(
                'Application Preview',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navyDark,
                ),
              ),
              const SizedBox(height: 3),
              const Text(
                'Please review your details before submitting.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),

              // 1. Basic Details Card
              _buildSectionCard(
                icon: Icons.person_outline_rounded,
                title: 'Basic Details',
                trailing: _buildEditButton(widget.onEditBasicDetails),
                child: Column(
                  children: [
                    _buildPairRow(
                      _buildFieldItem('Account Type', isCorporate ? 'Corporate' : 'Individual'),
                      _buildFieldItem(
                        'Account Name',
                        _val(isCorporate ? data.companyName : data.fullName),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildPairRow(
                      _buildFieldItem('Email Address', _val(data.emailAddress)),
                      _buildFieldItem('Phone Number', _val(data.formattedMobile)),
                    ),
                    const SizedBox(height: 12),
                    if (isCorporate)
                      _buildPairRow(
                        _buildFieldItem('Industry', _val(data.industry)),
                        _buildFieldItem(
                          'Registration Number / CIN',
                          _val(data.registrationNumber),
                        ),
                      )
                    else
                      _buildPairRow(
                        _buildFieldItem('Company Name', _val(data.companyName)),
                        _buildFieldItem('Gender', _val(data.gender)),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 2. Verification Card
              _buildSectionCard(
                icon: Icons.verified_user_outlined,
                title: 'Verification',
                trailing: _buildDoneBadge(
                  done: data.isMobileVerified && data.isEmailVerified,
                ),
                child: _buildTwoColOrStack(
                  twoCol,
                  _buildVerificationMiniCard(
                    label: 'Mobile Verification',
                    value: _val(data.formattedMobile),
                    done: data.isMobileVerified,
                  ),
                  _buildVerificationMiniCard(
                    label: 'Email Verification',
                    value: _val(data.emailAddress),
                    done: data.isEmailVerified,
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 3. Identity Details Card
              _buildSectionCard(
                icon: Icons.badge_outlined,
                title: 'Identity Details',
                trailing: _buildEditButton(widget.onEditKycDetails),
                child: Column(
                  children: [
                    _buildPairRow(
                      _buildFieldItem('Full Name (as per PAN)', _val(data.panFullName)),
                      _buildFieldItem('Date of Birth', _val(data.dateOfBirth)),
                    ),
                    const SizedBox(height: 12),
                    _buildPairRow(
                      _buildFieldItem('PAN Number', _val(data.panNumber)),
                      _buildFieldItem('Aadhaar Number', _val(data.aadhaarNumber)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 4. Bank Details Card
              _buildSectionCard(
                icon: Icons.account_balance_outlined,
                title: 'Bank Details',
                trailing: _buildEditButton(widget.onEditKycDetails),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPairRow(
                      _buildFieldItem('Bank Name', _val(data.bankName)),
                      _buildFieldItem('Branch Name', _val(data.branchName)),
                    ),
                    const SizedBox(height: 12),
                    _buildPairRow(
                      _buildFieldItem('Account Holder Name', _val(data.accountHolderName)),
                      _buildFieldItem('Account Number', _val(data.accountNumber)),
                    ),
                    const SizedBox(height: 12),
                    _buildFieldItem('IFSC Code', _val(data.ifscCode)),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 5. Uploaded Documents Card
              _buildSectionCard(
                icon: Icons.upload_outlined,
                title: 'Uploaded Documents',
                trailing: _buildEditButton(widget.onEditKycDetails),
                child: uploadedDocs.isEmpty
                    ? const Text(
                        'No documents uploaded',
                        style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                      )
                    : Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: uploadedDocs
                            .map(
                              (doc) => SizedBox(
                                width: twoCol
                                    ? (constraints.maxWidth - 46) / 2
                                    : double.infinity,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: AppColors.borderSubtle,
                                      width: 1.1,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.check_circle_outline_rounded,
                                        size: 16,
                                        color: AppColors.stockGreen,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          doc,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.navyDark,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
              ),
              const SizedBox(height: 14),

              // Info Banner
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.stockBlueBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.bannerBorder, width: 1),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: AppColors.blueLight,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'By submitting, you agree to all the terms and verify that the provided information is accurate.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.navyText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Bottom Buttons: Previous / Submit Application
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton(
                        onPressed: _isSubmitting ? null : widget.onPrevious,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primaryBlue,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          side: const BorderSide(
                            color: AppColors.borderSubtle,
                            width: 1.2,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.arrow_back_rounded, size: 16),
                              SizedBox(width: 6),
                              Text(
                                'Previous',
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : _handleSubmit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Submit Application',
                                      maxLines: 1,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    SizedBox(width: 6),
                                    Icon(Icons.check_circle_outline_rounded, size: 16),
                                  ],
                                ),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionCard({
    required IconData icon,
    required String title,
    required Widget trailing,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderSubtle, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: AppColors.blueSoftBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 17, color: AppColors.blueLight),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navyDark,
                  ),
                ),
              ),
              trailing,
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildEditButton(VoidCallback onTap) {
    return InkWell(
      onTap: _isSubmitting ? null : onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.grayLightBg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.edit_outlined, size: 13, color: AppColors.navyDark),
            SizedBox(width: 4),
            Text(
              'Edit',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppColors.navyDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDoneBadge({required bool done}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: done ? AppColors.stockGreenBg : AppColors.stockAmberBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            done ? Icons.check_circle_outline_rounded : Icons.schedule_rounded,
            size: 13,
            color: done ? AppColors.stockGreen : AppColors.deepAmber,
          ),
          const SizedBox(width: 4),
          Text(
            done ? 'Done' : 'Pending',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: done ? AppColors.stockGreen : AppColors.deepAmber,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerificationMiniCard({
    required String label,
    required String value,
    required bool done,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.offWhiteSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderSubtle, width: 1.1),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navyDark,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _buildDoneBadge(done: done),
        ],
      ),
    );
  }

  Widget _buildPairRow(Widget left, Widget right) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        const SizedBox(width: 12),
        Expanded(child: right),
      ],
    );
  }

  Widget _buildTwoColOrStack(bool twoCol, Widget left, Widget right) {
    if (twoCol) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: left),
          const SizedBox(width: 10),
          Expanded(child: right),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        left,
        const SizedBox(height: 10),
        right,
      ],
    );
  }

  Widget _buildFieldItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.navyDark,
          ),
        ),
      ],
    );
  }
}
