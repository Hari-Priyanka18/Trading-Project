import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../models/kyc_data_model.dart';
import '../widgets/brand_logo.dart';
import 'main_navigation_shell.dart';

class KycFlowScreen extends StatefulWidget {
  final int initialStep;

  const KycFlowScreen({
    super.key,
    this.initialStep = 1,
  });

  @override
  State<KycFlowScreen> createState() => _KycFlowScreenState();
}

class _KycFlowScreenState extends State<KycFlowScreen> {
  late int _currentStep; // 1: Identity, 2: Address, 3: Selfie, 4: Review
  final KycData _data = KycData();

  // Controllers for editable fields
  late TextEditingController _panController;
  late TextEditingController _nameController;
  late TextEditingController _aadhaarController;
  late TextEditingController _addressController;
  late TextEditingController _cityController;
  late TextEditingController _stateController;
  late TextEditingController _pincodeController;
  late TextEditingController _bankNameController;
  late TextEditingController _accountNumberController;
  late TextEditingController _ifscController;
  late TextEditingController _nomineeNameController;

  bool _isSubmitting = false;
  bool _isSubmittedSuccess = false;
  bool _agreedToTerms = true;

  @override
  void initState() {
    super.initState();
    _currentStep = widget.initialStep;
    _panController = TextEditingController(text: _data.panNumber);
    _nameController = TextEditingController(text: _data.fullName);
    _aadhaarController = TextEditingController(text: _data.aadhaarNumber);
    _addressController = TextEditingController(text: _data.addressLine1);
    _cityController = TextEditingController(text: _data.city);
    _stateController = TextEditingController(text: _data.state);
    _pincodeController = TextEditingController(text: _data.pincode);
    _bankNameController = TextEditingController(text: _data.bankName);
    _accountNumberController = TextEditingController(text: _data.accountNumber);
    _ifscController = TextEditingController(text: _data.ifscCode);
    _nomineeNameController = TextEditingController(text: _data.nomineeName);
  }

  @override
  void dispose() {
    _panController.dispose();
    _nameController.dispose();
    _aadhaarController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    _bankNameController.dispose();
    _accountNumberController.dispose();
    _ifscController.dispose();
    _nomineeNameController.dispose();
    super.dispose();
  }

  String? _getStepValidationError() {
    switch (_currentStep) {
      case 1:
        if (!_data.isPanUploaded) {
          return 'Please upload your PAN Card proof.';
        }
        if (_nameController.text.trim().isEmpty) {
          return 'Please enter your full name.';
        }
        if (_panController.text.trim().isEmpty) {
          return 'Please enter your PAN number.';
        }
        if (_aadhaarController.text.trim().isEmpty) {
          return 'Please enter your Aadhaar / National ID number.';
        }
        if (_data.dateOfBirth == null) {
          return 'Please select your date of birth.';
        }
        if (_data.gender.isEmpty) {
          return 'Please select your gender.';
        }
        return null;
      case 2:
        if (!_data.isAddressProofUploaded) {
          return 'Please upload your Address Proof document.';
        }
        if (_addressController.text.trim().isEmpty) {
          return 'Please enter your address line.';
        }
        if (_cityController.text.trim().isEmpty) {
          return 'Please enter your city.';
        }
        if (_stateController.text.trim().isEmpty) {
          return 'Please enter your state.';
        }
        if (_pincodeController.text.trim().isEmpty) {
          return 'Please enter your postal pincode.';
        }
        return null;
      case 3:
        if (!_data.isSelfieCaptured) {
          return 'Please capture your live selfie to continue.';
        }
        return null;
      case 4:
        if (_bankNameController.text.trim().isEmpty) {
          return 'Please enter your bank name.';
        }
        if (_accountNumberController.text.trim().isEmpty) {
          return 'Please enter your bank account number.';
        }
        if (_ifscController.text.trim().isEmpty) {
          return 'Please enter your IFSC code.';
        }
        if (_nomineeNameController.text.trim().isEmpty) {
          return 'Please enter your nominee name.';
        }
        if (!_agreedToTerms) {
          return 'Please agree to the declaration to submit KYC.';
        }
        return null;
      default:
        return null;
    }
  }

  void _nextStep() {
    final error = _getStepValidationError();
    if (error != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(error),
            backgroundColor: AppColors.stockRed,
            duration: const Duration(seconds: 2),
          ),
        );
      return;
    }
    if (_currentStep < 4) {
      setState(() => _currentStep++);
    } else {
      _submitKyc();
    }
  }

  void _previousStep() {
    if (_currentStep > 1) {
      setState(() => _currentStep--);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _submitKyc() async {
    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      _isSubmittedSuccess = true;
    });
  }

  Future<void> _pickDateOfBirth() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _data.dateOfBirth ?? DateTime(now.year - 18, now.month, now.day),
      firstDate: DateTime(1920),
      lastDate: now,
    );
    if (picked != null) {
      setState(() => _data.dateOfBirth = picked);
    }
  }

  String _formatDateOfBirth(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day / $month / ${date.year}';
  }

  void _simulateUpload(String docType) {
    setState(() {
      if (docType == 'PAN Card') {
        _data.isPanUploaded = true;
      } else if (docType == 'Address Proof') {
        _data.isAddressProofUploaded = true;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Text('$docType document attached successfully.'),
          ],
        ),
        backgroundColor: AppColors.stockGreen,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _simulateCamera() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.all(20),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 130,
              height: 160,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.primaryBlue, width: 2),
                borderRadius: BorderRadius.circular(65),
                color: AppColors.metricCardBgBlue,
              ),
              child: const Icon(
                Icons.face_retouching_natural,
                size: 70,
                color: AppColors.primaryBlue,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Face Verification Captured',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.navyText,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Liveness test passed. Identity match 98.4%',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: () {
                  setState(() => _data.isSelfieCaptured = true);
                  Navigator.pop(ctx);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                ),
                child: const Text('Confirm Selfie', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isSubmittedSuccess) {
      return _buildSuccessScreen();
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 84,
        centerTitle: true,
        leading: TextButton.icon(
          onPressed: _previousStep,
          icon: const Icon(Icons.arrow_back, color: AppColors.navyText, size: 20),
          label: const Text(
            'Back',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.navyText,
            ),
          ),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 10),
          ),
        ),
        leadingWidth: 90,
        title: const BrandLogo(height: 48, showUnderline: false),
        actions: [
          TextButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Atirath Support Desk: 1800-419-8900')),
              );
            },
            child: const Text(
              'Need Help?',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryBlue,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Top Section: Title & Subtitle
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
              child: Column(
                children: const [
                  Text(
                    'Complete Your KYC',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.navyText,
                      letterSpacing: -0.3,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'As per regulatory requirements, please complete your KYC\nto start trading within the group.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),

            // Step Progress Indicator (Matching Image 2 exactly)
            _buildStepIndicator(),
            const SizedBox(height: 12),

            // Scrollable Content per step
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_currentStep == 1) _buildStep1Identity(),
                    if (_currentStep == 2) _buildStep2Address(),
                    if (_currentStep == 3) _buildStep3Selfie(),
                    if (_currentStep == 4) _buildStep4Review(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // Sticky Bottom Section (Continue Button & Encrypted Footer)
            _buildBottomBar(),
          ],
        ),
      ),
    );
  }

  // Exact 4-step progress indicator matching Image 2
  Widget _buildStepIndicator() {
    final steps = ['Identity', 'Address', 'Selfie', 'Review'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 8.0),
      child: Row(
        children: List.generate(steps.length * 2 - 1, (index) {
          if (index.isOdd) {
            // Divider line between steps
            final stepBefore = (index ~/ 2) + 1;
            final isCompleted = _currentStep > stepBefore;
            return Expanded(
              child: Container(
                height: 1.5,
                color: isCompleted ? AppColors.primaryBlue : AppColors.borderSubtitle,
              ),
            );
          } else {
            // Step Circle + Label
            final stepIndex = (index ~/ 2) + 1;
            final isActive = _currentStep == stepIndex;
            final isCompleted = _currentStep > stepIndex;

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: (isActive || isCompleted)
                        ? AppColors.primaryBlue
                        : AppColors.neutralBackground,
                  ),
                  alignment: Alignment.center,
                  child: isCompleted
                      ? const Icon(Icons.check, size: 16, color: Colors.white)
                      : Text(
                          '$stepIndex',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isActive ? Colors.white : AppColors.textGrayMedium,
                          ),
                        ),
                ),
                const SizedBox(height: 4),
                Text(
                  steps[stepIndex - 1],
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: (isActive || isCompleted) ? FontWeight.w700 : FontWeight.w500,
                    color: (isActive || isCompleted)
                        ? AppColors.primaryBlue
                        : AppColors.textGrayMedium,
                  ),
                ),
              ],
            );
          }
        }),
      ),
    );
  }

  // STEP 1: IDENTITY PROOF (PAN, Aadhaar, Personal Details, Date of Birth)
  Widget _buildStep1Identity() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Identity Proof Card (Image 2 style)
        _buildProofCard(
          icon: Icons.badge_outlined,
          title: '1. Identity Proof',
          subtitle: 'Upload a clear image of your PAN card',
          isRequired: true,
          uploadBoxText: 'Tap to upload PAN Card',
          uploadBoxSub: 'JPG, PNG or PDF (Max 5 MB)',
          onUploadTap: () => _simulateUpload('PAN Card'),
          previewWidget: _buildPanSamplePreview(),
        ),
        const SizedBox(height: 18),

        // Personal Details & PAN input fields
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.offWhiteSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Personal & Tax Details',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navyText,
                ),
              ),
              const SizedBox(height: 12),

              _buildCustomTextField(
                label: 'Full Name (as per PAN Card)',
                controller: _nameController,
                hintText: 'Enter legal full name',
              ),
              const SizedBox(height: 12),

              _buildCustomTextField(
                label: 'PAN Number',
                controller: _panController,
                hintText: 'e.g. ABCDE1234F',
                textCapitalization: TextCapitalization.characters,
              ),
              const SizedBox(height: 12),

              _buildCustomTextField(
                label: 'Aadhaar / National ID Number',
                controller: _aadhaarController,
                hintText: '12-digit Aadhaar Number',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),

              // Date of Birth & Gender row
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Date of Birth',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 6),
                        InkWell(
                          onTap: _pickDateOfBirth,
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            height: 44,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.borderSubtitle),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    _data.dateOfBirth != null
                                        ? _formatDateOfBirth(_data.dateOfBirth!)
                                        : 'DD / MM / YYYY',
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: _data.dateOfBirth != null ? 13 : 12.5,
                                      fontWeight: _data.dateOfBirth != null ? FontWeight.w600 : FontWeight.w400,
                                      color: _data.dateOfBirth != null ? AppColors.navyText : AppColors.slateGray400,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(Icons.calendar_today, size: 16, color: AppColors.primaryBlue),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Gender',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.borderSubtitle),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _data.gender.isEmpty ? null : _data.gender,
                              isExpanded: true,
                              dropdownColor: Colors.white,
                              icon: const Icon(Icons.arrow_drop_down, size: 20, color: AppColors.textSecondary),
                              hint: const Text(
                                'Select Gender',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 12.5, color: AppColors.slateGray400),
                              ),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.navyText,
                              ),
                              items: const ['Male', 'Female', 'Other']
                                  .map(
                                    (g) => DropdownMenuItem<String>(
                                      value: g,
                                      child: Text(g),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _data.gender = val);
                                }
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // STEP 2: ADDRESS PROOF (Image 2 style)
  Widget _buildStep2Address() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 2. Address Proof Card
        _buildProofCard(
          icon: Icons.home_outlined,
          title: '2. Address Proof',
          subtitle: 'Upload any one of the following: Aadhaar, Passport, Voter ID or Driving License',
          isRequired: true,
          uploadBoxText: 'Tap to upload Address Proof',
          uploadBoxSub: 'JPG, PNG or PDF (Max 5 MB)',
          onUploadTap: () => _simulateUpload('Address Proof'),
          infoNote: 'Accepted documents:\nAadhaar Card | Passport | Voter ID | Driving License | Utility Bill (not older than 3 months)',
        ),
        const SizedBox(height: 18),

        // Address Fields
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.offWhiteSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Permanent & Communication Address',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navyText,
                ),
              ),
              const SizedBox(height: 12),

              _buildCustomTextField(
                label: 'Flat / Door / Building / Street',
                controller: _addressController,
                hintText: 'Enter address line',
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _buildCustomTextField(
                      label: 'City',
                      controller: _cityController,
                      hintText: 'City',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildCustomTextField(
                      label: 'State',
                      controller: _stateController,
                      hintText: 'State',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              _buildCustomTextField(
                label: 'Postal Pincode',
                controller: _pincodeController,
                hintText: '6-digit PIN',
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // STEP 3: LIVE SELFIE (Image 2 style)
  Widget _buildStep3Selfie() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 3. Live Selfie Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.borderSubtle, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.metricCardBgBlue,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.face_retouching_natural, color: AppColors.primaryBlue, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            '3. Live Selfie',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navyText,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Take a live selfie for identity verification',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  _buildRequiredBadge(),
                ],
              ),
              const SizedBox(height: 20),

              // Open Camera Button
              InkWell(
                onTap: _simulateCamera,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.metricCardBgBlue,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderBlueContainer),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _data.isSelfieCaptured ? Icons.check_circle : Icons.camera_alt_outlined,
                        color: _data.isSelfieCaptured ? AppColors.stockGreen : AppColors.primaryBlue,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _data.isSelfieCaptured ? 'Selfie Captured & Verified' : 'Open Camera',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: _data.isSelfieCaptured ? AppColors.stockGreen : AppColors.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const Center(
                child: Text(
                  'Ensure good lighting and a clear view of your face.',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Live Face Match & Guidelines
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.offWhiteSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'Selfie Guidelines:',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navyText,
                ),
              ),
              SizedBox(height: 8),
              _GuidelineItem(text: 'Do not wear sunglasses, caps, or face masks.'),
              _GuidelineItem(text: 'Keep your camera at eye level against a neutral background.'),
              _GuidelineItem(text: 'Ensure both ears and full face are clearly visible.'),
            ],
          ),
        ),
      ],
    );
  }

  // STEP 4: REVIEW, OCCUPATION, INCOME, BANK, NOMINEE (Covers all user requested items)
  Widget _buildStep4Review() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Occupation & Income Range Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderSubtle, width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Occupation & Income Range',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navyText,
                ),
              ),
              const SizedBox(height: 12),
              _buildSelectorRow('Occupation', _data.occupation),
              const Divider(height: 16, color: AppColors.grayLightBg),
              _buildSelectorRow('Annual Income Range', _data.incomeRange),
              const Divider(height: 16, color: AppColors.grayLightBg),
              _buildSelectorRow('Trading Experience', _data.tradingExperience),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Bank Account Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderSubtle, width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text(
                    'Bank Account & Demat Settlement',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navyText,
                    ),
                  ),
                  Icon(Icons.account_balance, size: 18, color: AppColors.primaryBlue),
                ],
              ),
              const SizedBox(height: 12),
              _buildCustomTextField(
                label: 'Bank Name',
                controller: _bankNameController,
                hintText: 'e.g. HDFC Bank Ltd',
              ),
              const SizedBox(height: 10),
              _buildCustomTextField(
                label: 'Bank Account Number',
                controller: _accountNumberController,
                hintText: 'Account number',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 10),
              _buildCustomTextField(
                label: 'IFSC Code',
                controller: _ifscController,
                hintText: 'e.g. HDFC0001824',
                textCapitalization: TextCapitalization.characters,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Nominee Details Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderSubtle, width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Nominee Details',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navyText,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.stockGreenLight,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text('100% Share', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.stockGreen)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildCustomTextField(
                label: 'Nominee Name',
                controller: _nomineeNameController,
                hintText: 'Full name of nominee',
              ),
              const SizedBox(height: 10),
              _buildSelectorRow('Relationship', _data.nomineeRelation),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Terms and Declaration
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: _agreedToTerms,
              activeColor: AppColors.primaryBlue,
              onChanged: (val) => setState(() => _agreedToTerms = val ?? false),
            ),
            const Expanded(
              child: Padding(
                padding: EdgeInsets.only(top: 8.0),
                child: Text(
                  'I hereby declare that the details provided are true and accurate to the best of my knowledge and comply with Atirath Group internal shareholding governance.',
                  style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary, height: 1.35),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Sticky Bottom Bar with Continue button & security message
  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Continue Button
          ElevatedButton(
            onPressed: _isSubmitting ? null : _nextStep,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.blueRoyal,
              foregroundColor: Colors.white,
              elevation: 0,
              minimumSize: const Size(double.infinity, 48),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            child: _isSubmitting
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _currentStep == 4 ? 'Submit KYC' : 'Continue',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward, size: 18),
                    ],
                  ),
          ),
          const SizedBox(height: 10),

          // Security Lock Message (Image 2 style)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.lock_outline, size: 14, color: AppColors.textSubdued),
              SizedBox(width: 6),
              Text(
                'Your information is secure and encrypted',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSubdued,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Reusable Proof Card (Image 2 style)
  Widget _buildProofCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isRequired,
    required String uploadBoxText,
    required String uploadBoxSub,
    required VoidCallback onUploadTap,
    Widget? previewWidget,
    String? infoNote,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderSubtle, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                      child: Icon(icon, color: AppColors.primaryBlue, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navyText,
                            ),
                          ),
                          const SizedBox(height: 2),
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
              if (isRequired) _buildRequiredBadge(),
            ],
          ),
          const SizedBox(height: 16),

          // Upload Container (Dotted Border look)
          InkWell(
            onTap: onUploadTap,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.inputBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.borderBlueSubtle,
                  width: 1.2,
                  style: BorderStyle.solid,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.cloud_upload_outlined,
                    size: 32,
                    color: AppColors.primaryBlue,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    uploadBoxText,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navyText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    uploadBoxSub,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (previewWidget != null) ...[
            const SizedBox(height: 14),
            previewWidget,
          ],

          if (infoNote != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.bannerBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline, size: 16, color: AppColors.primaryBlue),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      infoNote,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRequiredBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.stockGreenLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        'Required',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.stockGreen,
        ),
      ),
    );
  }

  Widget _buildPanSamplePreview() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.scaffoldBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        children: [
          // Mini Card Graphic
          Container(
            width: 58,
            height: 38,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.blueIceBg, AppColors.progressBlueFill],
              ),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColors.borderBlueCard),
            ),
            child: const Center(
              child: Icon(Icons.credit_card, size: 22, color: AppColors.primaryBlue),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'PAN Card',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navyText,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Ensure the document is clear and all details are visible.',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomTextField({
    required String label,
    required TextEditingController controller,
    required String hintText,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.borderSubtitle),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            textCapitalization: textCapitalization,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.navyText,
            ),
            decoration: InputDecoration(
              isDense: true,
              hintText: hintText,
              hintStyle: const TextStyle(fontSize: 12.5, color: AppColors.slateGray400),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              border: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSelectorRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.navyText,
          ),
        ),
      ],
    );
  }

  Widget _buildSuccessScreen() {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              Center(
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.stockGreen,
                  ),
                  child: const Icon(Icons.check, size: 52, color: Colors.white),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'KYC Submitted Successfully!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navyText,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Your shareholder verification application has been submitted for automated compliance clearing.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary, height: 1.4),
              ),
              const SizedBox(height: 24),

              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.offWhiteSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: Column(
                  children: [
                    _buildSelectorRow('Application Ref No', _data.applicationNumber),
                    const Divider(height: 16, color: AppColors.grayLightBg),
                    _buildSelectorRow('Submission Date', '24 Sep 2026'),
                    const Divider(height: 16, color: AppColors.grayLightBg),
                    _buildSelectorRow('Estimated Approval', 'Instant / 15 Minutes'),
                  ],
                ),
              ),
              const SizedBox(height: 36),

              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const MainNavigationShell(initialIndex: 0)),
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  ),
                  child: const Text('Back to Home Dashboard', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuidelineItem extends StatelessWidget {
  final String text;

  const _GuidelineItem({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.circle, size: 6, color: AppColors.primaryBlue),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }
}
