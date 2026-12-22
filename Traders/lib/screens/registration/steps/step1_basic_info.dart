import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/app_colors.dart';
import '../../../models/registration_data.dart';
import '../../../widgets/registration_inputs.dart';

class Step1BasicInfo extends StatefulWidget {
  final RegistrationData data;
  final VoidCallback onNext;
  final VoidCallback onBack;

  const Step1BasicInfo({
    super.key,
    required this.data,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<Step1BasicInfo> createState() => _Step1BasicInfoState();
}

class _Step1BasicInfoState extends State<Step1BasicInfo> {
  late final TextEditingController _nameController;
  late final TextEditingController _dobController;
  late final TextEditingController _panController;
  String? _selectedCountry;
  String? _nameError;
  String? _dobError;
  String? _countryError;
  String? _panError;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.data.fullName);
    _dobController = TextEditingController(text: widget.data.dateOfBirth);
    _panController = TextEditingController(text: widget.data.panNumber);
    _selectedCountry =
        widget.data.country.isNotEmpty ? widget.data.country : null;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dobController.dispose();
    _panController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000, 3, 12),
      firstDate: DateTime(1940),
      lastDate: DateTime(now.year - 15, now.month, now.day),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryBlue,
              onPrimary: Colors.white,
              onSurface: AppColors.navyText,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      final formatted = '${picked.day} ${months[picked.month - 1]} ${picked.year}';
      setState(() {
        _dobController.text = formatted;
        widget.data.dateOfBirth = formatted;
        _dobError = null;
      });
    }
  }

  bool _validate() {
    bool valid = true;
    final name = _nameController.text.trim();
    final dob = _dobController.text.trim();
    final pan = _panController.text.trim().toUpperCase();

    if (name.isEmpty) {
      _nameError = 'Please enter your full name';
      valid = false;
    } else if (name.length < 3) {
      _nameError = 'Full name must be at least 3 characters';
      valid = false;
    } else {
      _nameError = null;
    }

    if (dob.isEmpty) {
      _dobError = 'Please select your date of birth';
      valid = false;
    } else {
      _dobError = null;
    }

    if (_selectedCountry == null || _selectedCountry!.isEmpty) {
      _countryError = 'Please select your country';
      valid = false;
    } else {
      _countryError = null;
    }

    if (pan.isEmpty) {
      _panError = 'Please enter your PAN number';
      valid = false;
    } else if (pan.length != 10) {
      _panError = 'PAN number must be exactly 10 characters';
      valid = false;
    } else if (!RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$').hasMatch(pan)) {
      _panError = 'Please enter a valid PAN (e.g. ABCDE1234F)';
      valid = false;
    } else {
      _panError = null;
    }

    setState(() {});
    return valid;
  }

  void _handleNext() {
    if (!_validate()) return;
    widget.data.fullName = _nameController.text.trim();
    widget.data.dateOfBirth = _dobController.text.trim();
    widget.data.country = _selectedCountry ?? 'India';
    widget.data.panNumber = _panController.text.trim().toUpperCase();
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
            'Basic Information',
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
            'Tell us about yourself',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),

          // Full Name Field
          RegistrationInputField(
            label: 'Full Name',
            hintText: 'Enter your full name',
            prefixIcon: Icons.person_outline,
            controller: _nameController,
            inputFormatters: [
              LengthLimitingTextInputFormatter(50),
              FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s.]')),
            ],
            errorText: _nameError,
            onChanged: (val) {
              if (_nameError != null) setState(() => _nameError = null);
              widget.data.fullName = val;
            },
          ),
          const SizedBox(height: 16),

          // Date of Birth Field
          RegistrationInputField(
            label: 'Date of Birth',
            hintText: 'Select date of birth',
            prefixIcon: Icons.calendar_today_outlined,
            controller: _dobController,
            readOnly: true,
            errorText: _dobError,
            onTap: _pickDate,
          ),
          const SizedBox(height: 16),

          // Country Field
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Country',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.navyText,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _countryError != null
                        ? AppColors.primaryRed
                        : AppColors.borderInput,
                    width: 1.2,
                  ),
                ),
                child: Row(
                  children: [
                    if (_selectedCountry != null) ...[
                      const Text('🇮🇳', style: TextStyle(fontSize: 20)),
                      const SizedBox(width: 10),
                    ] else ...[
                      const Icon(
                        Icons.public_outlined,
                        color: AppColors.inputHintText,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedCountry,
                          hint: const Text(
                            'Select country',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.hintGrayText,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          isExpanded: true,
                          icon: const Icon(
                            Icons.keyboard_arrow_down,
                            color: AppColors.textSecondary,
                          ),
                          items: const ['India']
                              .map((c) => DropdownMenuItem(
                                    value: c,
                                    child: Text(
                                      c,
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.navyText,
                                      ),
                                    ),
                                  ))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _selectedCountry = val;
                                widget.data.country = val;
                                _countryError = null;
                              });
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (_countryError != null) ...[
                const SizedBox(height: 4),
                Text(
                  _countryError!,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.primaryRed,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),

          // PAN Number Field
          RegistrationInputField(
            label: 'PAN Number',
            hintText: 'Enter PAN number',
            prefixIcon: Icons.badge_outlined,
            controller: _panController,
            inputFormatters: [
              LengthLimitingTextInputFormatter(10),
              FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
            ],
            errorText: _panError,
            onChanged: (val) {
              if (_panError != null) setState(() => _panError = null);
              widget.data.panNumber = val.toUpperCase();
            },
          ),

          const SizedBox(height: 32),

          // Next Button (Full width matching screen 2)
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: _handleNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                elevation: 0,
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Next',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 6),
                  Icon(Icons.arrow_forward, size: 16),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
