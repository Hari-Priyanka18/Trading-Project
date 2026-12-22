import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/app_colors.dart';
import '../../../core/auth_service.dart';
import '../../../models/registration_data.dart';
import '../widgets/registration_stepper.dart';

class RegStep1BasicDetails extends StatefulWidget {
  final RegistrationData data;
  final VoidCallback onContinue;

  const RegStep1BasicDetails({
    super.key,
    required this.data,
    required this.onContinue,
  });

  @override
  State<RegStep1BasicDetails> createState() => _RegStep1BasicDetailsState();
}

class _RegStep1BasicDetailsState extends State<RegStep1BasicDetails> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _fullNameCtrl;
  late final TextEditingController _companyNameCtrl;
  late final TextEditingController _industryCtrl;
  late final TextEditingController _registrationNoCtrl;
  late final TextEditingController _incorporationDateCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _mobileCtrl;
  late final TextEditingController _passwordCtrl;
  late final TextEditingController _confirmPasswordCtrl;
  late final TextEditingController _referralCtrl;

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _termsError = false;

  static const List<String> _genders = ['Male', 'Female', 'Other'];
  static const List<String> _countryCodes = ['+91', '+1', '+44', '+971', '+65'];

  bool get _isCorporate => widget.data.accountType == 'CORPORATE';

  @override
  void initState() {
    super.initState();
    _fullNameCtrl = TextEditingController(text: widget.data.fullName);
    _companyNameCtrl = TextEditingController(text: widget.data.companyName);
    _industryCtrl = TextEditingController(text: widget.data.industry);
    _registrationNoCtrl =
        TextEditingController(text: widget.data.registrationNumber);
    _incorporationDateCtrl =
        TextEditingController(text: widget.data.incorporationDate);
    _addressCtrl = TextEditingController(text: widget.data.address);
    _emailCtrl = TextEditingController(text: widget.data.emailAddress);
    _mobileCtrl = TextEditingController(text: widget.data.mobileNumber);
    _passwordCtrl = TextEditingController(text: widget.data.password);
    _confirmPasswordCtrl =
        TextEditingController(text: widget.data.confirmPassword);
    _referralCtrl = TextEditingController(text: widget.data.referralCode);
    if (widget.data.gender.isNotEmpty &&
        !_genders.contains(widget.data.gender)) {
      widget.data.gender = '';
    }
    if (!_countryCodes.contains(widget.data.countryCode)) {
      widget.data.countryCode = '+91';
    }
  }

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _companyNameCtrl.dispose();
    _industryCtrl.dispose();
    _registrationNoCtrl.dispose();
    _incorporationDateCtrl.dispose();
    _addressCtrl.dispose();
    _emailCtrl.dispose();
    _mobileCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    _referralCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickIncorporationDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 5, 1, 1),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked == null || !mounted) return;
    final dd = picked.day.toString().padLeft(2, '0');
    final mm = picked.month.toString().padLeft(2, '0');
    final yyyy = picked.year.toString();
    setState(() {
      _incorporationDateCtrl.text = '$dd-$mm-$yyyy';
      widget.data.incorporationDate = _incorporationDateCtrl.text;
    });
  }

  void _handleContinue() {
    final formValid = _formKey.currentState?.validate() ?? false;
    final termsValid = widget.data.agreedToTerms;
    setState(() => _termsError = !termsValid);

    if (!formValid || !termsValid) return;

    widget.data.companyName = _companyNameCtrl.text.trim();
    widget.data.emailAddress = _emailCtrl.text.trim();
    widget.data.mobileNumber = _mobileCtrl.text.replaceAll(' ', '').trim();
    widget.data.password = _passwordCtrl.text;

    if (_isCorporate) {
      widget.data.industry = _industryCtrl.text.trim();
      widget.data.registrationNumber =
          _registrationNoCtrl.text.trim().toUpperCase();
      widget.data.incorporationDate = _incorporationDateCtrl.text.trim();
      widget.data.address = _addressCtrl.text.trim();
      widget.data.confirmPassword = _confirmPasswordCtrl.text;
      if (widget.data.fullName.isEmpty) {
        widget.data.fullName = widget.data.companyName;
      }
    } else {
      widget.data.fullName = _fullNameCtrl.text.trim();
      widget.data.address = _addressCtrl.text.trim();
      widget.data.confirmPassword = _confirmPasswordCtrl.text;
      widget.data.referralCode = _referralCtrl.text.trim();
    }

    widget.onContinue();
  }

  String _flagForCode(String code) {
    switch (code) {
      case '+1':
        return '🇺🇸';
      case '+44':
        return '🇬🇧';
      case '+971':
        return '🇦🇪';
      case '+65':
        return '🇸🇬';
      default:
        return '🇮🇳';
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
                const SizedBox(height: 8),
                const Text(
                  'Create Your Account',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navyDark,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Fill in your details to get started',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 18),
                const RegistrationStepper(activeStep: 1),
                const SizedBox(height: 22),

                // Account Type Selector (Individual / Corporate)
                Row(
                  children: [
                    Expanded(
                      child: _buildAccountTypeCard(
                        type: 'INDIVIDUAL',
                        title: 'Individual',
                        subtitle: 'Shareholder / Investor',
                        icon: Icons.person_outline_rounded,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildAccountTypeCard(
                        type: 'CORPORATE',
                        title: 'Corporate',
                        subtitle: 'Company / Institution',
                        icon: Icons.business_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                if (_isCorporate) ...[
                  // Corporate Row 1: Company Name & Industry
                  if (twoCol)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildCompanyNameField(
                            hint: 'Enter company name',
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(child: _buildIndustryField()),
                      ],
                    )
                  else ...[
                    _buildCompanyNameField(hint: 'Enter company name'),
                    const SizedBox(height: 14),
                    _buildIndustryField(),
                  ],
                  const SizedBox(height: 14),

                  // Corporate Row 2: Registration Number / CIN & Incorporation Date
                  if (twoCol)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildRegistrationNumberField()),
                        const SizedBox(width: 14),
                        Expanded(child: _buildIncorporationDateField()),
                      ],
                    )
                  else ...[
                    _buildRegistrationNumberField(),
                    const SizedBox(height: 14),
                    _buildIncorporationDateField(),
                  ],
                  const SizedBox(height: 14),

                  // Corporate Row 3: Email Address & Mobile Number
                  if (twoCol)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildEmailField()),
                        const SizedBox(width: 14),
                        Expanded(child: _buildMobileField()),
                      ],
                    )
                  else ...[
                    _buildEmailField(),
                    const SizedBox(height: 14),
                    _buildMobileField(),
                  ],
                  const SizedBox(height: 14),

                  // Corporate Row 4: Address (Full width)
                  _buildAddressField(),
                  const SizedBox(height: 14),

                  // Corporate Row 5: Create Password & Confirm Password
                  if (twoCol)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildPasswordField()),
                        const SizedBox(width: 14),
                        Expanded(child: _buildConfirmPasswordField()),
                      ],
                    )
                  else ...[
                    _buildPasswordField(),
                    const SizedBox(height: 14),
                    _buildConfirmPasswordField(),
                  ],
                  const SizedBox(height: 14),
                ] else ...[
                  // Full Name & Company Name
                  if (twoCol)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildFullNameField()),
                        const SizedBox(width: 14),
                        Expanded(child: _buildCompanyNameField()),
                      ],
                    )
                  else ...[
                    _buildFullNameField(),
                    const SizedBox(height: 14),
                    _buildCompanyNameField(),
                  ],
                  const SizedBox(height: 14),

                  // Gender
                  _buildGenderField(),
                  const SizedBox(height: 14),

                  // Email Address & Mobile Number
                  if (twoCol)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildEmailField()),
                        const SizedBox(width: 14),
                        Expanded(child: _buildMobileField()),
                      ],
                    )
                  else ...[
                    _buildEmailField(),
                    const SizedBox(height: 14),
                    _buildMobileField(),
                  ],
                  const SizedBox(height: 14),

                  // Address (Full width)
                  _buildAddressField(),
                  const SizedBox(height: 14),

                  // Password & Confirm Password
                  if (twoCol)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildPasswordField(label: 'Password')),
                        const SizedBox(width: 14),
                        Expanded(child: _buildConfirmPasswordField()),
                      ],
                    )
                  else ...[
                    _buildPasswordField(label: 'Password'),
                    const SizedBox(height: 14),
                    _buildConfirmPasswordField(),
                  ],
                  const SizedBox(height: 14),

                  // Referral Code (Optional)
                  _buildReferralField(),
                  const SizedBox(height: 14),
                ],

                // Terms & Conditions checkbox
                InkWell(
                  onTap: () {
                    setState(() {
                      widget.data.agreedToTerms = !widget.data.agreedToTerms;
                      if (widget.data.agreedToTerms) _termsError = false;
                    });
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 22,
                          height: 22,
                          child: Checkbox(
                            value: widget.data.agreedToTerms,
                            activeColor: AppColors.blueLight,
                            side: BorderSide(
                              color: _termsError
                                  ? AppColors.stockRed
                                  : AppColors.checkboxBorder,
                              width: 1.4,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                            onChanged: (val) {
                              setState(() {
                                widget.data.agreedToTerms = val ?? false;
                                if (widget.data.agreedToTerms) _termsError = false;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: RichText(
                            text: const TextSpan(
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.navyText,
                              ),
                              children: [
                                TextSpan(text: 'I agree to the '),
                                TextSpan(
                                  text: 'Terms & Conditions',
                                  style: TextStyle(
                                    color: AppColors.blueLight,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                TextSpan(text: ' and '),
                                TextSpan(
                                  text: 'Privacy Policy',
                                  style: TextStyle(
                                    color: AppColors.blueLight,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_termsError)
                  const Padding(
                    padding: EdgeInsets.only(left: 32, top: 2),
                    child: Text(
                      'Please agree to the Terms & Conditions and Privacy Policy',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.stockRed,
                      ),
                    ),
                  ),
                const SizedBox(height: 18),

                // Continue Button
                SizedBox(
                  height: 48,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _handleContinue,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Continue',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward_rounded, size: 18),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            );
          },
        ),
      ),
    );
  }

  void _switchAccountType(String type) {
    if (widget.data.accountType == type) return;
    setState(() {
      widget.data.accountType = type;
      _fullNameCtrl.clear();
      _companyNameCtrl.clear();
      _industryCtrl.clear();
      _registrationNoCtrl.clear();
      _incorporationDateCtrl.clear();
      _addressCtrl.clear();
      _emailCtrl.clear();
      _mobileCtrl.clear();
      _passwordCtrl.clear();
      _confirmPasswordCtrl.clear();
      _referralCtrl.clear();
      widget.data.gender = '';
      widget.data.countryCode = '+91';
      widget.data.agreedToTerms = false;
      widget.data.fullName = '';
      widget.data.companyName = '';
      widget.data.industry = '';
      widget.data.registrationNumber = '';
      widget.data.incorporationDate = '';
      widget.data.address = '';
      widget.data.emailAddress = '';
      widget.data.mobileNumber = '';
      widget.data.password = '';
      widget.data.confirmPassword = '';
      widget.data.referralCode = '';
      _termsError = false;
    });
    _formKey.currentState?.reset();
  }

  Widget _buildAccountTypeCard({
    required String type,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final bool selected = widget.data.accountType == type;
    return GestureDetector(
      onTap: () => _switchAccountType(type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.profileBlueTint : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.blueLight : AppColors.borderSubtle,
            width: selected ? 1.5 : 1.2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? AppColors.blueLight : Colors.white,
                border: Border.all(
                  color: selected ? AppColors.blueLight : AppColors.checkboxBorder,
                  width: 1.5,
                ),
              ),
              child: selected
                  ? const Icon(Icons.check, size: 12, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 8),
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: selected ? AppColors.blueIceBg : AppColors.grayLightBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                size: 19,
                color: selected ? AppColors.blueLight : AppColors.textSlateDark,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navyText,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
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
            fontSize: 12.5,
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
      hintStyle: const TextStyle(fontSize: 13, color: AppColors.inputHintText),
      prefixIcon: Icon(prefixIcon, size: 19, color: AppColors.textSlate),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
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

  Widget _buildFullNameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Full Name', required: true),
        TextFormField(
          controller: _fullNameCtrl,
          textCapitalization: TextCapitalization.words,
          decoration: _inputDecoration(
            hint: 'Enter your full name',
            prefixIcon: Icons.person_outline_rounded,
          ),
          validator: (v) {
            final s = (v ?? '').trim();
            if (s.isEmpty) return 'Please enter your full name';
            if (s.length < 3) return 'Enter at least 3 characters';
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildCompanyNameField({String hint = 'Enter your company name'}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Company Name', required: true),
        TextFormField(
          controller: _companyNameCtrl,
          textCapitalization: TextCapitalization.words,
          decoration: _inputDecoration(
            hint: hint,
            prefixIcon: Icons.business_outlined,
          ),
          validator: (v) {
            final s = (v ?? '').trim();
            if (s.isEmpty) return 'Please enter your company name';
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildIndustryField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Industry'),
        TextFormField(
          controller: _industryCtrl,
          textCapitalization: TextCapitalization.words,
          decoration: _inputDecoration(
            hint: 'Enter industry',
            prefixIcon: Icons.bar_chart_rounded,
          ),
        ),
      ],
    );
  }

  Widget _buildRegistrationNumberField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Registration Number / CIN', required: true),
        TextFormField(
          controller: _registrationNoCtrl,
          textCapitalization: TextCapitalization.characters,
          inputFormatters: [LengthLimitingTextInputFormatter(21)],
          decoration: _inputDecoration(
            hint: 'Enter 21-character CIN',
            prefixIcon: Icons.shield_outlined,
          ),
          validator: (v) {
            final s = (v ?? '').trim().toUpperCase();
            if (s.isEmpty) return 'Please enter registration number / CIN';
            if (s.length != 21) return 'CIN must be 21 characters';
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildIncorporationDateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Incorporation Date'),
        TextFormField(
          controller: _incorporationDateCtrl,
          readOnly: true,
          onTap: _pickIncorporationDate,
          decoration: _inputDecoration(
            hint: 'dd-mm-yyyy',
            prefixIcon: Icons.calendar_today_outlined,
            suffixIcon: IconButton(
              icon: const Icon(
                Icons.calendar_today_outlined,
                size: 17,
                color: AppColors.navyDark,
              ),
              onPressed: _pickIncorporationDate,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAddressField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Address', required: true),
        TextFormField(
          controller: _addressCtrl,
          textCapitalization: TextCapitalization.sentences,
          decoration: _inputDecoration(
            hint: 'Enter your full address',
            prefixIcon: Icons.location_on_outlined,
          ),
          validator: (v) {
            final s = (v ?? '').trim();
            if (s.isEmpty) return 'Please enter your full address';
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildConfirmPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Confirm Password', required: true),
        TextFormField(
          controller: _confirmPasswordCtrl,
          obscureText: _obscureConfirmPassword,
          decoration: _inputDecoration(
            hint: 'Retype your password',
            prefixIcon: Icons.lock_outline_rounded,
            suffixIcon: IconButton(
              icon: Icon(
                _obscureConfirmPassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 19,
                color: AppColors.textSlate,
              ),
              onPressed: () => setState(
                () => _obscureConfirmPassword = !_obscureConfirmPassword,
              ),
            ),
          ),
          validator: (v) {
            final s = v ?? '';
            if (s.isEmpty) return 'Please retype your password';
            if (s != _passwordCtrl.text) return 'Passwords do not match';
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildGenderField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Gender', required: true),
        DropdownButtonFormField<String>(
          initialValue:
              widget.data.gender.isNotEmpty ? widget.data.gender : null,
          isExpanded: true,
          hint: const Text(
            'Select Gender',
            style: TextStyle(fontSize: 13, color: AppColors.navyText),
          ),
          decoration: _inputDecoration(
            hint: 'Select Gender',
            prefixIcon: Icons.people_outline_rounded,
          ),
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.navyDark),
          items: _genders
              .map((g) => DropdownMenuItem<String>(
                    value: g,
                    child: Text(
                      g,
                      style: const TextStyle(fontSize: 13, color: AppColors.navyText),
                    ),
                  ))
              .toList(),
          onChanged: (val) {
            if (val != null) {
              setState(() => widget.data.gender = val);
            }
          },
          validator: (v) => (v == null || v.isEmpty) ? 'Please select gender' : null,
        ),
      ],
    );
  }

  Widget _buildEmailField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Email Address', required: true),
        TextFormField(
          controller: _emailCtrl,
          keyboardType: TextInputType.emailAddress,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          decoration: _inputDecoration(
            hint: 'Enter your email address',
            prefixIcon: Icons.mail_outline_rounded,
          ).copyWith(
            helperText: _isCorporate
                ? 'Accepted: .com, .co, .in'
                : 'Accepted: .com',
            helperStyle: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          validator: (v) {
            final s = (v ?? '').trim();
            if (s.isEmpty) return 'Please enter your email address';
            final regex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
            if (!regex.hasMatch(s)) return 'Enter a valid email address';
            final lower = s.toLowerCase();
            if (!_isCorporate && !lower.endsWith('.com')) {
              return 'Individual email must end with .com';
            }
            if (_isCorporate &&
                !lower.endsWith('.com') &&
                !lower.endsWith('.co') &&
                !lower.endsWith('.in')) {
              return 'Corporate email must end with .com, .co, or .in';
            }
            if (AuthService.instance.findUser(s, isMobile: false) != null) {
              return 'This email address is already registered';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildMobileField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Mobile Number', required: true),
        TextFormField(
          controller: _mobileCtrl,
          keyboardType: TextInputType.phone,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
          decoration: InputDecoration(
            hintText: 'Enter 10-digit mobile number',
            hintStyle: const TextStyle(fontSize: 13, color: AppColors.inputHintText),
            prefixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(width: 10),
                const Icon(Icons.phone_outlined, size: 18, color: AppColors.textSlate),
                const SizedBox(width: 6),
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: widget.data.countryCode,
                    isDense: true,
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 16,
                      color: AppColors.navyDark,
                    ),
                    items: _countryCodes
                        .map((code) => DropdownMenuItem<String>(
                              value: code,
                              child: Text(
                                '${_flagForCode(code)} $code',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.navyText,
                                ),
                              ),
                            ))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => widget.data.countryCode = val);
                      }
                    },
                  ),
                ),
                Container(
                  width: 1,
                  height: 22,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  color: AppColors.borderSubtle,
                ),
              ],
            ),
            filled: true,
            fillColor: Colors.white,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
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
          ),
          validator: (v) {
            final s = (v ?? '').trim();
            if (s.isEmpty) return 'Please enter your mobile number';
            if (s.length != 10) return 'Enter a valid 10-digit mobile number';
            if (AuthService.instance.findUser(s, isMobile: true) != null) {
              return 'This mobile number is already registered';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildPasswordField({String label = 'Password'}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label, required: true),
        TextFormField(
          controller: _passwordCtrl,
          obscureText: _obscurePassword,
          decoration: _inputDecoration(
            hint: 'Create a strong password',
            prefixIcon: Icons.lock_outline_rounded,
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 19,
                color: AppColors.textSlate,
              ),
              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
            ),
          ),
          validator: (v) {
            final s = v ?? '';
            if (s.isEmpty) return 'Please create a password';
            if (s.length < 8) return 'Password must be at least 8 characters';
            if (!RegExp(r'[A-Z]').hasMatch(s)) {
              return 'Password must include at least one uppercase letter';
            }
            if (!RegExp(r'[0-9]').hasMatch(s)) {
              return 'Password must include at least one number';
            }
            if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(s)) {
              return 'Password must include at least one special character';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildReferralField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Referral Code (Optional)'),
        TextFormField(
          controller: _referralCtrl,
          textCapitalization: TextCapitalization.characters,
          decoration: _inputDecoration(
            hint: 'Enter referral code (optional)',
            prefixIcon: Icons.local_offer_outlined,
          ),
        ),
      ],
    );
  }
}
