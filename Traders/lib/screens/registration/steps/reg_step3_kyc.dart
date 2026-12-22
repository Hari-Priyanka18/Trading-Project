import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/app_colors.dart';
import '../../../models/registration_data.dart';
import '../widgets/registration_stepper.dart';

class RegStep3Kyc extends StatefulWidget {
  final RegistrationData data;
  final VoidCallback onPrevious;
  final Future<void> Function() onSubmit;

  const RegStep3Kyc({
    super.key,
    required this.data,
    required this.onPrevious,
    required this.onSubmit,
  });

  @override
  State<RegStep3Kyc> createState() => _RegStep3KycState();
}

class _RegStep3KycState extends State<RegStep3Kyc> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  late final TextEditingController _panCtrl;
  late final TextEditingController _aadhaarCtrl;
  late final TextEditingController _panNameCtrl;
  late final TextEditingController _dobCtrl;
  late final TextEditingController _bankNameCtrl;
  late final TextEditingController _accountHolderCtrl;
  late final TextEditingController _accountNoCtrl;
  late final TextEditingController _reAccountNoCtrl;
  late final TextEditingController _ifscCtrl;
  late final TextEditingController _branchCtrl;

  bool _obscureReAccount = true;
  bool _isSubmitting = false;
  bool _selfieError = false;

  @override
  void initState() {
    super.initState();
    _panCtrl = TextEditingController(text: widget.data.panNumber);
    _aadhaarCtrl = TextEditingController(text: widget.data.aadhaarNumber);
    _panNameCtrl = TextEditingController(text: widget.data.panFullName);
    _dobCtrl = TextEditingController(text: widget.data.dateOfBirth);
    _bankNameCtrl = TextEditingController(text: widget.data.bankName);
    _accountHolderCtrl =
        TextEditingController(text: widget.data.accountHolderName);
    _accountNoCtrl = TextEditingController(text: widget.data.accountNumber);
    _reAccountNoCtrl = TextEditingController(text: widget.data.reEnterAccountNumber);
    _ifscCtrl = TextEditingController(text: widget.data.ifscCode);
    _branchCtrl = TextEditingController(text: widget.data.branchName);
  }

  @override
  void dispose() {
    _panCtrl.dispose();
    _aadhaarCtrl.dispose();
    _panNameCtrl.dispose();
    _dobCtrl.dispose();
    _bankNameCtrl.dispose();
    _accountHolderCtrl.dispose();
    _accountNoCtrl.dispose();
    _reAccountNoCtrl.dispose();
    _ifscCtrl.dispose();
    _branchCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickSelfie(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1024,
        maxHeight: 1024,
      );
      if (file == null || !mounted) return;
      setState(() {
        widget.data.profilePhotoPath = file.path;
        _selfieError = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not access image: $e'),
          backgroundColor: AppColors.stockRed,
        ),
      );
    }
  }

  Future<void> _pickDocument(String docKey) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (file == null || !mounted) return;
      setState(() {
        if (docKey == 'address') {
          widget.data.addressProofPath = file.path;
          widget.data.addressProofName = file.name;
        } else if (docKey == 'identity') {
          widget.data.identityProofPath = file.path;
          widget.data.identityProofName = file.name;
        } else if (docKey == 'bank') {
          widget.data.bankProofPath = file.path;
          widget.data.bankProofName = file.name;
        }
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not select document: $e'),
          backgroundColor: AppColors.stockRed,
        ),
      );
    }
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 25, 1, 1),
      firstDate: DateTime(1920),
      lastDate: now,
    );
    if (picked == null || !mounted) return;
    final dd = picked.day.toString().padLeft(2, '0');
    final mm = picked.month.toString().padLeft(2, '0');
    final yyyy = picked.year.toString();
    setState(() {
      _dobCtrl.text = '$dd/$mm/$yyyy';
      widget.data.dateOfBirth = _dobCtrl.text;
    });
  }

  String? _validateDob(String? value) {
    final s = (value ?? '').trim();
    if (s.isEmpty) return 'Please enter date of birth (DD/MM/YYYY)';

    final match = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$').firstMatch(s);
    if (match == null) {
      return 'Enter DOB in DD/MM/YYYY format';
    }

    final day = int.tryParse(match.group(1)!);
    final month = int.tryParse(match.group(2)!);
    final year = int.tryParse(match.group(3)!);
    if (day == null || month == null || year == null || month < 1 || month > 12 || day < 1 || day > 31) {
      return 'Enter a valid date (DD/MM/YYYY)';
    }

    final dob = DateTime(year, month, day);
    if (dob.year != year || dob.month != month || dob.day != day) {
      return 'Enter a valid date (DD/MM/YYYY)';
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (dob.isAfter(today)) {
      return 'Date of birth cannot be in the future';
    }

    int age = today.year - dob.year;
    if (today.month < dob.month || (today.month == dob.month && today.day < dob.day)) {
      age--;
    }
    if (age < 18) {
      return 'You must be at least 18 years old to complete KYC';
    }

    return null;
  }

  Future<void> _handleSubmit() async {
    if (_isSubmitting) return;
    final hasSelfie = widget.data.profilePhotoPath != null &&
        widget.data.profilePhotoPath!.trim().isNotEmpty;
    setState(() => _selfieError = !hasSelfie);

    final valid = _formKey.currentState?.validate() ?? false;
    if (!hasSelfie) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please take a selfie or upload your live photo.'),
          backgroundColor: AppColors.stockRed,
        ),
      );
      return;
    }
    if (!valid) return;

    if (widget.data.addressProofPath == null ||
        widget.data.identityProofPath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload Proof of Address and Identity Proof.'),
          backgroundColor: AppColors.stockRed,
        ),
      );
      return;
    }

    widget.data.panNumber = _panCtrl.text.trim().toUpperCase();
    widget.data.aadhaarNumber = _aadhaarCtrl.text.replaceAll(' ', '').trim();
    widget.data.panFullName = _panNameCtrl.text.trim();
    widget.data.dateOfBirth = _dobCtrl.text.trim();
    widget.data.bankName = _bankNameCtrl.text.trim();
    widget.data.accountHolderName = _accountHolderCtrl.text.trim();
    widget.data.accountNumber = _accountNoCtrl.text.trim();
    widget.data.reEnterAccountNumber = _reAccountNoCtrl.text.trim();
    widget.data.ifscCode = _ifscCtrl.text.trim().toUpperCase();
    widget.data.branchName = _branchCtrl.text.trim();

    setState(() => _isSubmitting = true);
    try {
      await widget.onSubmit();
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Form(
        key: _formKey,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bool twoCol = constraints.maxWidth >= 500;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: widget.onPrevious,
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

                // Header + Security Badge
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'KYC Verification',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.navyDark,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Please provide your identity details to complete the KYC process.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.stockBlueBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.bannerBorder, width: 1),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.verified_user_outlined,
                            size: 16,
                            color: AppColors.blueLight,
                          ),
                          SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'Your information is secure and encrypted.',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryBlue,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // 1. Live Photo
                _buildSectionTitle('Live Photo', requiredField: true),
                const SizedBox(height: 8),
                _buildLivePhotoCard(),
                const SizedBox(height: 18),

                // 2. Identity Details
                _buildSectionTitle('Identity Details'),
                const SizedBox(height: 10),
                _buildTwoColOrStack(
                  twoCol,
                  _buildPanField(),
                  _buildAadhaarField(),
                ),
                const SizedBox(height: 12),
                _buildTwoColOrStack(
                  twoCol,
                  _buildPanNameField(),
                  _buildDobField(),
                ),
                const SizedBox(height: 18),

                // 3. Bank Details
                _buildSectionTitle('Bank Details'),
                const SizedBox(height: 10),
                _buildTwoColOrStack(
                  twoCol,
                  _buildBankNameField(),
                  _buildAccountHolderField(),
                ),
                const SizedBox(height: 12),
                _buildTwoColOrStack(
                  twoCol,
                  _buildAccountNumberField(),
                  _buildReAccountNumberField(),
                ),
                const SizedBox(height: 12),
                _buildTwoColOrStack(
                  twoCol,
                  _buildIfscField(),
                  _buildBranchField(),
                ),
                const SizedBox(height: 18),

                // 4. Address & Documents
                _buildSectionTitle('Address & Documents'),
                const SizedBox(height: 10),
                _buildDocumentCard(
                  title: 'Proof of Address',
                  requiredField: true,
                  subtitle:
                      'Upload Address Proof (Aadhaar / Passport / Voter ID)\nPDF, JPG or PNG (Max 5 MB)',
                  uploadedName: widget.data.addressProofName,
                  onUpload: () => _pickDocument('address'),
                ),
                const SizedBox(height: 10),
                _buildDocumentCard(
                  title: 'Identity Proof',
                  requiredField: true,
                  subtitle:
                      'Upload Identity Proof (PAN / Passport / Voter ID)\nPDF, JPG or PNG (Max 5 MB)',
                  uploadedName: widget.data.identityProofName,
                  onUpload: () => _pickDocument('identity'),
                ),
                const SizedBox(height: 10),
                _buildDocumentCard(
                  title: 'Bank Passbook / Cancelled Cheque (Optional)',
                  requiredField: false,
                  subtitle:
                      'Upload for Bank verification (Must show Account No & IFSC)\nPDF, JPG or PNG (Max 5 MB)',
                  uploadedName: widget.data.bankProofName,
                  onUpload: () => _pickDocument('bank'),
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
                          'Please ensure the documents are clear and valid. Your details will be verified securely.',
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

                // Bottom buttons: Previous / Preview Application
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
                            side: const BorderSide(color: AppColors.borderSubtle, width: 1.2),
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
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            elevation: 0,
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
                                        'Preview Application',
                                        maxLines: 1,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      SizedBox(width: 6),
                                      Icon(Icons.arrow_forward_rounded, size: 16),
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
      ),
    );
  }

  Widget _buildTwoColOrStack(bool twoCol, Widget left, Widget right) {
    if (twoCol) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: left),
          const SizedBox(width: 12),
          Expanded(child: right),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        left,
        const SizedBox(height: 12),
        right,
      ],
    );
  }

  Widget _buildSectionTitle(String title, {bool requiredField = false}) {
    if (!requiredField) {
      return Text(
        title,
        style: const TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w800,
          color: AppColors.navyDark,
        ),
      );
    }
    return RichText(
      text: TextSpan(
        text: title,
        style: const TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w800,
          color: AppColors.navyDark,
        ),
        children: const [
          TextSpan(
            text: ' *',
            style: TextStyle(color: AppColors.stockRed),
          ),
        ],
      ),
    );
  }

  Widget _buildLivePhotoCard() {
    final path = widget.data.profilePhotoPath;
    final hasPhoto = path != null && path.trim().isNotEmpty;

    Widget preview;
    if (hasPhoto) {
      if (kIsWeb) {
        preview = ClipOval(
          child: Image.network(
            path,
            width: 72,
            height: 72,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _cameraCircleIcon(),
          ),
        );
      } else {
        final f = File(path);
        preview = f.existsSync()
            ? ClipOval(
                child: Image.file(
                  f,
                  width: 72,
                  height: 72,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => _cameraCircleIcon(),
                ),
              )
            : _cameraCircleIcon();
      }
    } else {
      preview = _cameraCircleIcon();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        color: AppColors.offWhiteSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _selfieError ? AppColors.stockRed : AppColors.slateBorder,
          width: 1.2,
        ),
      ),
      child: Column(
        children: [
          preview,
          const SizedBox(height: 10),
          RichText(
            text: const TextSpan(
              text: 'Take a Selfie',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.navyDark,
              ),
              children: [
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: AppColors.stockRed),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Please ensure your face is clearly visible in good lighting.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: () => _pickSelfie(ImageSource.camera),
                icon: const Icon(Icons.camera_alt_outlined, size: 17),
                label: const Text(
                  'Open Camera',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => _pickSelfie(ImageSource.gallery),
                icon: const Icon(Icons.upload_outlined, size: 17),
                label: const Text(
                  'Upload Photo',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryBlue,
                  side: const BorderSide(color: AppColors.borderSubtle, width: 1.2),
                  backgroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
          if (_selfieError) ...[
            const SizedBox(height: 10),
            const Text(
              'Please take a selfie or upload your live photo',
              style: TextStyle(
                fontSize: 11.5,
                color: AppColors.stockRed,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _cameraCircleIcon() {
    return Container(
      width: 68,
      height: 68,
      decoration: const BoxDecoration(
        color: AppColors.blueSoftBg,
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.camera_alt_outlined,
        size: 30,
        color: AppColors.navyDark,
      ),
    );
  }

  Widget _buildLabel(String text, {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: RichText(
        text: TextSpan(
          text: text,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.navyDark,
          ),
          children: required
              ? const [
                  TextSpan(
                    text: ' *',
                    style: TextStyle(color: AppColors.stockRed),
                  ),
                ]
              : const [],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 12.5, color: AppColors.inputHintText),
      prefixIcon: Icon(prefixIcon, size: 18, color: AppColors.textSlate),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.borderSubtle, width: 1.2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.borderSubtle, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.blueLight, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.stockRed, width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.stockRed, width: 1.4),
      ),
    );
  }

  Widget _buildPanField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('PAN Number', required: true),
        TextFormField(
          controller: _panCtrl,
          textCapitalization: TextCapitalization.characters,
          inputFormatters: [LengthLimitingTextInputFormatter(10)],
          decoration: _inputDecoration(
            hint: 'e.g. ABCDE1234F',
            prefixIcon: Icons.badge_outlined,
          ),
          validator: (v) {
            final s = (v ?? '').trim().toUpperCase();
            if (s.isEmpty) return 'Please enter PAN number';
            if (s.length != 10) return 'PAN must be 10 characters';
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildAadhaarField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Aadhaar Number', required: true),
        TextFormField(
          controller: _aadhaarCtrl,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(12),
          ],
          decoration: _inputDecoration(
            hint: 'Enter 12-digit Aadhaar number',
            prefixIcon: Icons.fingerprint_rounded,
          ),
          validator: (v) {
            final s = (v ?? '').trim();
            if (s.isEmpty) return 'Please enter Aadhaar number';
            if (s.length != 12) return 'Aadhaar must be 12 digits';
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildPanNameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Full Name (as per PAN)', required: true),
        TextFormField(
          controller: _panNameCtrl,
          textCapitalization: TextCapitalization.words,
          decoration: _inputDecoration(
            hint: 'Enter full name as per PAN',
            prefixIcon: Icons.person_outline_rounded,
          ),
          validator: (v) =>
              (v ?? '').trim().isEmpty ? 'Please enter full name as per PAN' : null,
        ),
      ],
    );
  }

  Widget _buildDobField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Date of Birth', required: true),
        TextFormField(
          controller: _dobCtrl,
          keyboardType: TextInputType.datetime,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9/]')),
            LengthLimitingTextInputFormatter(10),
          ],
          decoration: _inputDecoration(
            hint: 'DD/MM/YYYY',
            prefixIcon: Icons.calendar_today_outlined,
            suffixIcon: IconButton(
              icon: const Icon(Icons.calendar_today_outlined, size: 17, color: AppColors.navyDark),
              onPressed: _pickDob,
            ),
          ),
          validator: _validateDob,
        ),
      ],
    );
  }

  Widget _buildBankNameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Bank Name', required: true),
        TextFormField(
          controller: _bankNameCtrl,
          textCapitalization: TextCapitalization.words,
          decoration: _inputDecoration(
            hint: 'Enter Bank Name',
            prefixIcon: Icons.account_balance_outlined,
          ),
          validator: (v) =>
              (v ?? '').trim().isEmpty ? 'Please enter bank name' : null,
        ),
      ],
    );
  }

  Widget _buildAccountHolderField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Account Holder Name', required: true),
        TextFormField(
          controller: _accountHolderCtrl,
          textCapitalization: TextCapitalization.words,
          decoration: _inputDecoration(
            hint: 'Enter Name as per Bank',
            prefixIcon: Icons.person_outline_rounded,
          ),
          validator: (v) =>
              (v ?? '').trim().isEmpty ? 'Please enter account holder name' : null,
        ),
      ],
    );
  }

  Widget _buildAccountNumberField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Account Number', required: true),
        TextFormField(
          controller: _accountNoCtrl,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(18),
          ],
          decoration: _inputDecoration(
            hint: 'Enter 9-18 digit Account Number',
            prefixIcon: Icons.credit_card_outlined,
          ),
          validator: (v) {
            final s = (v ?? '').trim();
            if (s.isEmpty) return 'Please enter account number';
            if (s.length < 9 || s.length > 18) {
              return 'Enter 9-18 digit account number';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildReAccountNumberField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Re-enter Account Number', required: true),
        TextFormField(
          controller: _reAccountNoCtrl,
          obscureText: _obscureReAccount,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(18),
          ],
          decoration: _inputDecoration(
            hint: 'Re-enter Account Number',
            prefixIcon: Icons.credit_card_outlined,
            suffixIcon: IconButton(
              icon: Icon(
                _obscureReAccount
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: 18,
                color: AppColors.textSlate,
              ),
              onPressed: () => setState(() => _obscureReAccount = !_obscureReAccount),
            ),
          ),
          validator: (v) {
            final s = (v ?? '').trim();
            if (s.isEmpty) return 'Please re-enter account number';
            if (s != _accountNoCtrl.text.trim()) {
              return 'Account numbers do not match';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildIfscField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('IFSC Code', required: true),
        TextFormField(
          controller: _ifscCtrl,
          textCapitalization: TextCapitalization.characters,
          inputFormatters: [LengthLimitingTextInputFormatter(11)],
          decoration: _inputDecoration(
            hint: 'Enter IFSC Code (e.g. HDFC0001234)',
            prefixIcon: Icons.tag_rounded,
          ),
          validator: (v) {
            final s = (v ?? '').trim().toUpperCase();
            if (s.isEmpty) return 'Please enter IFSC code';
            if (s.length != 11) return 'IFSC must be 11 characters';
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildBranchField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Branch Name', required: true),
        TextFormField(
          controller: _branchCtrl,
          textCapitalization: TextCapitalization.words,
          decoration: _inputDecoration(
            hint: 'Enter Branch Name',
            prefixIcon: Icons.location_city_outlined,
          ),
          validator: (v) =>
              (v ?? '').trim().isEmpty ? 'Please enter branch name' : null,
        ),
      ],
    );
  }

  Widget _buildDocumentCard({
    required String title,
    required bool requiredField,
    required String subtitle,
    required String? uploadedName,
    required VoidCallback onUpload,
  }) {
    final bool uploaded = uploadedName != null && uploadedName.isNotEmpty;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.offWhiteSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: uploaded ? AppColors.stockGreenBorder : AppColors.slateBorder,
          width: 1.1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: uploaded ? AppColors.stockGreenBg : AppColors.grayLightBg,
              shape: BoxShape.circle,
            ),
            child: Icon(
              uploaded ? Icons.check_rounded : Icons.description_outlined,
              size: 19,
              color: uploaded ? AppColors.stockGreen : AppColors.textSlate,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    text: title,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navyDark,
                    ),
                    children: requiredField
                        ? const [
                            TextSpan(
                              text: ' *',
                              style: TextStyle(color: AppColors.stockRed),
                            ),
                          ]
                        : const [],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  uploaded ? uploadedName : subtitle,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: uploaded ? AppColors.stockGreen : AppColors.textSecondary,
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: onUpload,
            icon: Icon(
              uploaded ? Icons.refresh_rounded : Icons.upload_outlined,
              size: 15,
            ),
            label: Text(
              uploaded ? 'Change' : 'Upload File',
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primaryBlue,
              side: const BorderSide(color: AppColors.blueLight, width: 1.1),
              backgroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
