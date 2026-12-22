import 'package:flutter/material.dart';
import '../../../core/app_colors.dart';
import '../../../models/registration_data.dart';
import '../../../widgets/registration_inputs.dart';

class Step3Password extends StatefulWidget {
  final RegistrationData data;
  final VoidCallback onNext;
  final VoidCallback onBack;

  const Step3Password({
    super.key,
    required this.data,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<Step3Password> createState() => _Step3PasswordState();
}

class _Step3PasswordState extends State<Step3Password> {
  late final TextEditingController _passwordController;
  late final TextEditingController _confirmPasswordController;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _passwordController = TextEditingController(text: widget.data.password);
    _confirmPasswordController =
        TextEditingController(text: widget.data.confirmPassword);
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleNext() {
    if (_passwordController.text.isEmpty) {
      setState(() => _errorMessage = 'Please enter a password');
      return;
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      setState(() => _errorMessage = 'Passwords do not match');
      return;
    }
    setState(() => _errorMessage = null);
    widget.data.password = _passwordController.text;
    widget.data.confirmPassword = _confirmPasswordController.text;
    widget.onNext();
  }

  @override
  Widget build(BuildContext context) {
    final pwd = _passwordController.text;
    final hasMinLength = pwd.length >= 8;
    final hasUpperAndLower =
        pwd.contains(RegExp(r'[A-Z]')) && pwd.contains(RegExp(r'[a-z]'));
    final hasNumber = pwd.contains(RegExp(r'[0-9]'));
    final hasSpecial = pwd.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 14),
          const Text(
            'Set Password',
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
            'Create a strong password to keep\nyour account secure',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 22),

          // Password Field
          RegistrationInputField(
            label: 'Password',
            hintText: 'Create a password',
            prefixIcon: Icons.lock_outline,
            controller: _passwordController,
            obscureText: _obscurePassword,
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                size: 20,
                color: AppColors.inputHintText,
              ),
              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
            ),
            onChanged: (val) {
              setState(() {
                widget.data.password = val;
              });
            },
          ),
          const SizedBox(height: 14),

          // Password Checklist
          _buildCheckItem('At least 8 characters', hasMinLength),
          const SizedBox(height: 6),
          _buildCheckItem('Include uppercase and lowercase letters', hasUpperAndLower),
          const SizedBox(height: 6),
          _buildCheckItem('Include a number', hasNumber),
          const SizedBox(height: 6),
          _buildCheckItem('Include a special character (e.g. !@#)', hasSpecial),
          const SizedBox(height: 18),

          // Confirm Password Field
          RegistrationInputField(
            label: 'Confirm Password',
            hintText: 'Confirm your password',
            prefixIcon: Icons.lock_outline,
            controller: _confirmPasswordController,
            obscureText: _obscureConfirmPassword,
            suffixIcon: IconButton(
              icon: Icon(
                _obscureConfirmPassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 20,
                color: AppColors.inputHintText,
              ),
              onPressed: () =>
                  setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
            ),
            onChanged: (val) {
              setState(() {
                widget.data.confirmPassword = val;
              });
            },
          ),

          if (_errorMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.primaryRed,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],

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

  Widget _buildCheckItem(String text, bool isChecked) {
    return Row(
      children: [
        Icon(
          isChecked ? Icons.check_circle : Icons.check_circle_outline,
          size: 17,
          color: isChecked ? AppColors.stockGreen : AppColors.slateGrayMuted,
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: isChecked ? FontWeight.w500 : FontWeight.w400,
            color: isChecked ? AppColors.navyText : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
