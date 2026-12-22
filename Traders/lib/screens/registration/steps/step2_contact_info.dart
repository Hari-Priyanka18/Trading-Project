import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/app_colors.dart';
import '../../../models/registration_data.dart';
import '../../../widgets/registration_inputs.dart';

class Step2ContactInfo extends StatefulWidget {
  final RegistrationData data;
  final VoidCallback onNext;
  final VoidCallback onBack;

  const Step2ContactInfo({
    super.key,
    required this.data,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<Step2ContactInfo> createState() => _Step2ContactInfoState();
}

class _Step2ContactInfoState extends State<Step2ContactInfo> {
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  String _selectedCode = '+91';
  String? _phoneError;
  String? _emailError;

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController(text: widget.data.mobileNumber);
    _emailController = TextEditingController(text: widget.data.emailAddress);
    _selectedCode = widget.data.countryCode;
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  bool _validate() {
    bool valid = true;
    final phone = _phoneController.text.trim();
    final email = _emailController.text.trim();
    final emailRegex =
        RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');

    if (phone.isEmpty) {
      _phoneError = 'Please enter your mobile number';
      valid = false;
    } else if (phone.length != 10 || !RegExp(r'^[6-9]\d{9}$').hasMatch(phone)) {
      _phoneError = 'Please enter a valid 10-digit mobile number';
      valid = false;
    } else {
      _phoneError = null;
    }

    if (email.isEmpty) {
      _emailError = 'Please enter your email address';
      valid = false;
    } else if (!emailRegex.hasMatch(email)) {
      _emailError = 'Please enter a valid email address';
      valid = false;
    } else {
      _emailError = null;
    }

    setState(() {});
    return valid;
  }

  void _handleNext() {
    if (!_validate()) return;
    widget.data.mobileNumber = _phoneController.text.trim();
    widget.data.emailAddress = _emailController.text.trim();
    widget.data.countryCode = _selectedCode;
    widget.onNext();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 14),
          const Text(
            'Contact Information',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.navyText,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            "We'll use this to keep you updated",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),

          // Mobile Number Field
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Mobile Number',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.navyText,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _phoneError != null
                        ? AppColors.primaryRed
                        : AppColors.borderInput,
                    width: 1.2,
                  ),
                ),
                child: Row(
                  children: [
                    // Country Code (India +91 only)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 14.0),
                      child: Text(
                        '+91',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.navyText,
                        ),
                      ),
                    ),
                    Container(
                      width: 1.2,
                      height: 28,
                      color: AppColors.grayBorderSubtle,
                    ),
                    // Phone Input
                    Expanded(
                      child: TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: AppColors.navyText,
                          letterSpacing: 0.5,
                        ),
                        decoration: const InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                          border: InputBorder.none,
                          hintText: '98765 43210',
                          hintStyle: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textHint,
                          ),
                        ),
                        onChanged: (val) {
                          if (_phoneError != null) setState(() => _phoneError = null);
                          widget.data.mobileNumber = val;
                        },
                      ),
                    ),
                  ],
                ),
              ),
              if (_phoneError != null) ...[
                const SizedBox(height: 4),
                Text(
                  _phoneError!,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.primaryRed,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 18),

          // Email Address Field
          RegistrationInputField(
            label: 'Email Address',
            hintText: 'Enter your email address',
            prefixIcon: Icons.mail_outline,
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            inputFormatters: [
              LengthLimitingTextInputFormatter(50),
              FilteringTextInputFormatter.deny(RegExp(r'\s')),
            ],
            errorText: _emailError,
            onChanged: (val) {
              if (_emailError != null) setState(() => _emailError = null);
              widget.data.emailAddress = val;
            },
          ),
          const SizedBox(height: 20),

          // Info Banner Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.inputBlueBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.bannerBorder, width: 1.2),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline,
                  color: AppColors.blueVibrant,
                  size: 20,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'We will send a verification code to your mobile number and email address.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppColors.navyLink,
                      height: 1.35,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // Nav Row: Back & Next
          RegistrationNavRow(
            onBack: widget.onBack,
            onNext: _handleNext,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
