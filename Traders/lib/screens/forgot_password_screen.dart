import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/app_colors.dart';
import '../core/auth_service.dart';
import '../widgets/brand_logo.dart';
import '../widgets/custom_button.dart';
import '../widgets/footer_text.dart';
import 'sign_in_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  final int initialStep; // 1 = Forgot Password, 2 = Verify OTP, 3 = Reset Password
  final String initialMethod; // 'email' | 'mobile'
  final String? initialIdentifier;
  final String? initialToken;

  const ForgotPasswordScreen({
    super.key,
    this.initialStep = 1,
    this.initialMethod = 'email',
    this.initialIdentifier,
    this.initialToken,
  });

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  late int _currentStep;
  late String _resetMethod;
  late final TextEditingController _emailController;
  late final TextEditingController _mobileController;
  late final TextEditingController _passwordController;
  late final TextEditingController _confirmPasswordController;
  final List<TextEditingController> _otpControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _otpFocusNodes = List.generate(6, (_) => FocusNode());
  final List<FocusNode> _otpKeyboardFocusNodes =
      List.generate(6, (_) => FocusNode());

  Timer? _otpTimer;
  int _otpRemainingSeconds = 28;
  String _verifiedOtp = '';

  bool _showPassword = false;
  bool _showConfirmPassword = false;
  bool _loading = false;
  String _error = '';
  String _successMsg = '';

  @override
  void initState() {
    super.initState();
    _currentStep = widget.initialStep;
    _resetMethod = widget.initialMethod;

    _emailController = TextEditingController(
      text: widget.initialMethod == 'email' ? (widget.initialIdentifier ?? '') : '',
    );
    _mobileController = TextEditingController(
      text: widget.initialMethod == 'mobile' ? (widget.initialIdentifier ?? '') : '',
    );
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();

    _passwordController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _otpTimer?.cancel();
    _emailController.dispose();
    _mobileController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    for (final c in _otpControllers) {
      c.dispose();
    }
    for (final f in _otpFocusNodes) {
      f.dispose();
    }
    for (final f in _otpKeyboardFocusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  // Password rules validation matching web
  bool get _ruleLength => _passwordController.text.length >= 8;
  bool get _ruleUppercase => _passwordController.text.contains(RegExp(r'[A-Z]'));
  bool get _ruleLowercase => _passwordController.text.contains(RegExp(r'[a-z]'));
  bool get _ruleNumber => _passwordController.text.contains(RegExp(r'[0-9]'));
  bool get _ruleSpecial =>
      _passwordController.text.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
  bool get _isPasswordValid =>
      _ruleLength && _ruleUppercase && _ruleLowercase && _ruleNumber && _ruleSpecial;

  String get _currentIdentifier {
    if (_resetMethod == 'email') {
      return _emailController.text.trim().toLowerCase();
    }
    final cleanMobile =
        _mobileController.text.replaceAll(RegExp(r'[\s\-+]'), '').trim();
    return (cleanMobile.startsWith('91') && cleanMobile.length == 12)
        ? cleanMobile.substring(2)
        : cleanMobile;
  }

  String get _otpCode => _otpControllers.map((c) => c.text).join();

  void _clearOtpInputs() {
    for (final c in _otpControllers) {
      c.clear();
    }
  }

  void _startOtpTimer() {
    _otpTimer?.cancel();
    setState(() => _otpRemainingSeconds = 28);
    _otpTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_otpRemainingSeconds > 0) {
        setState(() => _otpRemainingSeconds--);
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> _handleSend() async {
    setState(() {
      _error = '';
      _successMsg = '';
    });

    final isMobile = _resetMethod == 'mobile';
    final target = _currentIdentifier;

    if (!isMobile) {
      if (target.isEmpty || !target.contains('@') || !target.contains('.')) {
        setState(() => _error = 'Please enter a valid email address');
        return;
      }
      if (!AuthService.instance.isIdentifierRegistered(target, isMobile: false)) {
        setState(() => _error = 'This email address is not registered. Please enter a registered email.');
        return;
      }
    } else {
      if (!RegExp(r'^[0-9]{10}$').hasMatch(target)) {
        setState(() => _error = 'Please enter a valid 10-digit mobile number');
        return;
      }
      if (!AuthService.instance.isIdentifierRegistered(target, isMobile: true)) {
        setState(() => _error = 'This mobile number is not registered. Please enter a registered mobile number.');
        return;
      }
    }

    setState(() => _loading = true);

    final otpRes = await AuthService.instance.sendOtp(
      target: target,
      channel: isMobile ? 'SMS' : 'EMAIL',
      purpose: 'PASSWORD_RESET',
    );

    if (!mounted) return;
    if (!otpRes.success) {
      setState(() {
        _loading = false;
        _error = otpRes.errorMessage.isNotEmpty
            ? otpRes.errorMessage
            : 'Failed to send OTP. Please try again.';
      });
      return;
    }

    _clearOtpInputs();
    _startOtpTimer();
    setState(() {
      _loading = false;
      _verifiedOtp = '';
      _currentStep = 2;
      _error = '';
      _successMsg = 'OTP sent to ${isMobile ? '+91 $target' : target}';
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _otpFocusNodes.first.requestFocus();
    });
  }

  Future<void> _handleResendOtp() async {
    if (_loading || _otpRemainingSeconds > 0) return;

    setState(() {
      _loading = true;
      _error = '';
      _successMsg = '';
    });

    final isMobile = _resetMethod == 'mobile';
    final target = _currentIdentifier;

    final otpRes = await AuthService.instance.sendOtp(
      target: target,
      channel: isMobile ? 'SMS' : 'EMAIL',
      purpose: 'PASSWORD_RESET',
    );

    if (!mounted) return;
    if (!otpRes.success) {
      setState(() {
        _loading = false;
        _error = otpRes.errorMessage.isNotEmpty
            ? otpRes.errorMessage
            : 'Failed to resend OTP. Please try again.';
      });
      return;
    }

    _clearOtpInputs();
    _startOtpTimer();
    setState(() {
      _loading = false;
      _successMsg = 'A new OTP has been sent to ${isMobile ? '+91 $target' : target}';
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _otpFocusNodes.first.requestFocus();
    });
  }

  void _onOtpDigitChanged(int index, String value) {
    if (_error.isNotEmpty || _successMsg.isNotEmpty) {
      setState(() {
        _error = '';
        _successMsg = '';
      });
    }

    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length >= 6) {
      for (int i = 0; i < 6; i++) {
        _otpControllers[i].text = digits[i];
      }
      _otpFocusNodes[5].unfocus();
    } else if (digits.isNotEmpty) {
      final char = digits[digits.length - 1];
      if (_otpControllers[index].text != char) {
        _otpControllers[index].text = char;
        _otpControllers[index].selection =
            const TextSelection.collapsed(offset: 1);
      }
      if (index < 5) {
        _otpFocusNodes[index + 1].requestFocus();
      } else {
        _otpFocusNodes[index].unfocus();
      }
    } else if (index > 0) {
      _otpFocusNodes[index - 1].requestFocus();
    }

    if (_otpCode.length == 6 && (digits.length >= 6 || index == 5)) {
      _handleVerifyOtp();
    }
  }

  Future<void> _handleVerifyOtp() async {
    if (_loading) return;

    final enteredOtp = _otpCode;
    if (enteredOtp.length < 6) {
      setState(() => _error = 'Please enter the complete 6-digit OTP.');
      return;
    }

    setState(() {
      _loading = true;
      _error = '';
      _successMsg = '';
    });

    final verifyRes = await AuthService.instance.verifyOtp(
      target: _currentIdentifier,
      otpCode: enteredOtp,
      purpose: 'PASSWORD_RESET',
    );

    if (!mounted) return;
    if (!verifyRes.success) {
      setState(() {
        _loading = false;
        _error = verifyRes.errorMessage.isNotEmpty
            ? verifyRes.errorMessage
            : 'Invalid OTP code. Please enter the correct OTP.';
      });
      return;
    }

    _otpTimer?.cancel();
    setState(() {
      _loading = false;
      _verifiedOtp = enteredOtp;
      _currentStep = 3;
      _error = '';
      _successMsg = '';
    });
  }

  Future<void> _handleReset() async {
    setState(() {
      _error = '';
      _successMsg = '';
    });

    if (!_isPasswordValid) {
      setState(() => _error = 'Password does not meet all security criteria.');
      return;
    }

    if (_passwordController.text.length > 50) {
      setState(() => _error = 'Password cannot exceed 50 characters.');
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      setState(() => _error = 'Passwords do not match.');
      return;
    }

    setState(() => _loading = true);

    try {
      final isMobile = _resetMethod == 'mobile';
      final target = _currentIdentifier;
      final resetRes = await AuthService.instance.resetPassword(
        mobileNumber: isMobile ? target : null,
        email: isMobile ? null : target,
        newPassword: _passwordController.text,
        confirmPassword: _confirmPasswordController.text,
        otpToken: _verifiedOtp,
      );

      if (!resetRes.success) {
        throw Exception(resetRes.errorMessage.isNotEmpty
            ? resetRes.errorMessage
            : 'Failed to reset password.');
      }

      setState(() {
        _successMsg = 'Password reset successfully! Redirecting to login...';
        _loading = false;
      });

      await Future.delayed(const Duration(milliseconds: 1400));
      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => SignInScreen(
            initialIdentifier: target,
            initialTab: isMobile ? 0 : 1,
          ),
        ),
        (route) => false,
      );
    } catch (e) {
      setState(() {
        _loading = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8),

                  // Brand Logo
                  const Center(
                    child: BrandLogo(height: 100, showUnderline: true),
                  ),
                  const SizedBox(height: 20),

                  // Card Container matching web forgot-card
                  Container(
                    padding: const EdgeInsets.all(22.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.borderSubtitle, width: 1.2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: _currentStep == 1
                        ? _buildStep1Forgot()
                        : (_currentStep == 2 ? _buildStep2Otp() : _buildStep3Reset()),
                  ),

                  const SizedBox(height: 24),
                  const FooterText(),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================================
  // STEP 1: FORGOT PASSWORD (Mirroring ForgotPassword.tsx)
  // =========================================================================
  Widget _buildStep1Forgot() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Back to Login Link
        Align(
          alignment: Alignment.centerLeft,
          child: GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.arrow_back, size: 16, color: AppColors.primaryBlue),
                SizedBox(width: 6),
                Text(
                  'Back to Login',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Title: Forgot Password?
        const Text(
          'Forgot Password?',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: AppColors.navyText,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 6),

        // Subtitle
        const Text(
          'No worries! Enter your registered email address or mobile number and we\'ll send you an OTP to reset your password.',
          style: TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 18),

        // Toggle Group: Email vs Mobile Number (matching web toggle-group)
        Container(
          height: 44,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F6FA),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _resetMethod = 'email';
                      _error = '';
                      _successMsg = '';
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: _resetMethod == 'email'
                          ? AppColors.primaryBlue
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.mail_outline_rounded,
                            size: 16,
                            color: _resetMethod == 'email'
                                ? Colors.white
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Email',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _resetMethod == 'email'
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _resetMethod = 'mobile';
                      _error = '';
                      _successMsg = '';
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: _resetMethod == 'mobile'
                          ? AppColors.primaryBlue
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.phone_iphone_rounded,
                            size: 16,
                            color: _resetMethod == 'mobile'
                                ? Colors.white
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Mobile Number',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _resetMethod == 'mobile'
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Input Field: Email or Mobile
        if (_resetMethod == 'email') ...[
          _buildInputLabel('Email Address'),
          const SizedBox(height: 6),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              hintText: 'Enter your registered email address',
              hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 13.5),
              prefixIcon: const Icon(Icons.mail_outline, color: AppColors.primaryBlue, size: 20),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border, width: 1.2),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.primaryBlue, width: 2.0),
              ),
            ),
            onChanged: (_) {
              if (_error.isNotEmpty) setState(() => _error = '');
            },
          ),
        ] else ...[
          _buildInputLabel('Mobile Number'),
          const SizedBox(height: 6),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border, width: 1.2),
              color: Colors.white,
            ),
            child: Row(
              children: [
                // Country Code Selector with Flag
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.horizontal(left: Radius.circular(11)),
                  ),
                  child: const Row(
                    children: [
                      Text('🇮🇳', style: TextStyle(fontSize: 18)),
                      SizedBox(width: 6),
                      Text(
                        '+91',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.navyText,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.keyboard_arrow_down, size: 16, color: AppColors.textSecondary),
                    ],
                  ),
                ),
                Container(width: 1, height: 32, color: AppColors.borderLight),
                Expanded(
                  child: TextField(
                    controller: _mobileController,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    decoration: const InputDecoration(
                      hintText: 'Enter your registered mobile number',
                      hintStyle: TextStyle(color: AppColors.textHint, fontSize: 13.5),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    ),
                    onChanged: (_) {
                      if (_error.isNotEmpty) setState(() => _error = '');
                    },
                  ),
                ),
              ],
            ),
          ),
        ],

        // Error message box
        if (_error.isNotEmpty) ...[
          const SizedBox(height: 12),
          _buildMessageBox(_error, isError: true),
        ],

        // Success message box
        if (_successMsg.isNotEmpty) ...[
          const SizedBox(height: 12),
          _buildMessageBox(_successMsg, isError: false),
        ],

        const SizedBox(height: 22),

        // Action Button: Proceed
        PrimaryPillButton(
          text: 'Proceed',
          isLoading: _loading,
          onPressed: _handleSend,
        ),

        // OR Divider & Use Email Instead (if mobile)
        if (_resetMethod == 'mobile') ...[
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: Container(height: 1, color: AppColors.borderLight)),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'OR',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted),
                ),
              ),
              Expanded(child: Container(height: 1, color: AppColors.borderLight)),
            ],
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () {
              setState(() {
                _resetMethod = 'email';
                _error = '';
                _successMsg = '';
              });
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.navyText,
              side: const BorderSide(color: AppColors.border, width: 1.2),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              padding: const EdgeInsets.symmetric(vertical: 13),
            ),
            child: const Text('Use Email Instead', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],

        const SizedBox(height: 18),

        // Info Alert Box matching web forgot-alert
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: AppColors.primaryBlue,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.info_outline, size: 14, color: Colors.white),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _resetMethod == 'email'
                      ? 'Enter your registered email address to receive an OTP to reset your password.'
                      : 'Enter your registered mobile number to receive an OTP to reset your password.',
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.35),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =========================================================================
  // STEP 2: VERIFY OTP
  // =========================================================================
  Widget _buildStep2Otp() {
    final isMobile = _resetMethod == 'mobile';
    final displayTarget = isMobile ? '+91 $_currentIdentifier' : _currentIdentifier;
    final formattedTime = '00:${_otpRemainingSeconds.toString().padLeft(2, '0')}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: GestureDetector(
            onTap: () {
              _otpTimer?.cancel();
              _clearOtpInputs();
              setState(() {
                _currentStep = 1;
                _verifiedOtp = '';
                _error = '';
                _successMsg = '';
              });
            },
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.arrow_back, size: 16, color: AppColors.primaryBlue),
                SizedBox(width: 6),
                Text(
                  'Back',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        Center(
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primaryBlue.withValues(alpha: 0.1),
              border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.2)),
            ),
            child: Icon(
              isMobile ? Icons.sms_outlined : Icons.mark_email_read_outlined,
              color: AppColors.primaryBlue,
              size: 28,
            ),
          ),
        ),
        const SizedBox(height: 14),

        const Text(
          'Verify OTP',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.navyText,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 4),

        Text(
          'We have sent a 6-digit verification code to\n$displayTarget',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 22),

        Row(
          children: List.generate(6, (index) {
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3.5),
                child: SizedBox(
                  height: 52,
                  child: KeyboardListener(
                    focusNode: _otpKeyboardFocusNodes[index],
                    onKeyEvent: (event) {
                      if (event is KeyDownEvent &&
                          event.logicalKey == LogicalKeyboardKey.backspace &&
                          _otpControllers[index].text.isEmpty &&
                          index > 0) {
                        _otpFocusNodes[index - 1].requestFocus();
                      }
                    },
                    child: TextField(
                      key: ValueKey('forgot_otp_digit_$index'),
                      controller: _otpControllers[index],
                      focusNode: _otpFocusNodes[index],
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navyText,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                      decoration: InputDecoration(
                        counterText: '',
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: EdgeInsets.zero,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.border, width: 1.3),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.primaryBlue, width: 2.0),
                        ),
                      ),
                      onChanged: (value) => _onOtpDigitChanged(index, value),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 16),

        Center(
          child: GestureDetector(
            onTap: _otpRemainingSeconds == 0 ? _handleResendOtp : null,
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 13, fontFamily: 'Inter'),
                children: [
                  const TextSpan(
                    text: "Didn't receive the code? ",
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  TextSpan(
                    text: _otpRemainingSeconds == 0
                        ? 'Resend OTP'
                        : 'Resend OTP ($formattedTime)',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: _otpRemainingSeconds == 0
                          ? AppColors.primaryBlue
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        if (_error.isNotEmpty) ...[
          const SizedBox(height: 14),
          _buildMessageBox(_error, isError: true),
        ],

        if (_successMsg.isNotEmpty) ...[
          const SizedBox(height: 14),
          _buildMessageBox(_successMsg, isError: false),
        ],

        const SizedBox(height: 22),

        PrimaryPillButton(
          text: 'Verify OTP',
          isLoading: _loading,
          onPressed: _handleVerifyOtp,
        ),
      ],
    );
  }

  // =========================================================================
  // STEP 3: RESET PASSWORD (Mirroring ResetPassword.tsx)
  // =========================================================================
  Widget _buildStep3Reset() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Back Button
        Align(
          alignment: Alignment.centerLeft,
          child: GestureDetector(
            onTap: () {
              setState(() {
                _currentStep = 1;
                _verifiedOtp = '';
                _error = '';
                _successMsg = '';
              });
            },
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.arrow_back, size: 16, color: AppColors.primaryBlue),
                SizedBox(width: 6),
                Text(
                  'Back',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Lock Icon Wrapper
        Center(
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primaryBlue.withValues(alpha: 0.1),
              border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.2)),
            ),
            child: const Icon(Icons.lock_outline_rounded, color: AppColors.primaryBlue, size: 28),
          ),
        ),
        const SizedBox(height: 14),

        // Title: Create New Password
        const Text(
          'Create New Password',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.navyText,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 4),

        // Subtitle
        Text(
          _currentIdentifier.isNotEmpty
              ? 'Setting new password for $_currentIdentifier'
              : 'Please set a new password for your account.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 20),

        // New Password Field
        _buildInputLabel('New Password'),
        const SizedBox(height: 6),
        TextField(
          controller: _passwordController,
          obscureText: !_showPassword,
          decoration: InputDecoration(
            hintText: 'Enter your new password',
            hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 13.5),
            prefixIcon: const Icon(Icons.lock_outline, color: AppColors.primaryBlue, size: 20),
            suffixIcon: IconButton(
              icon: Icon(
                _showPassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                color: _showPassword ? AppColors.primaryBlue : const Color(0xFF94A3B8),
                size: 20,
              ),
              onPressed: () => setState(() => _showPassword = !_showPassword),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border, width: 1.2),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primaryBlue, width: 2.0),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Password rules checklist matching web password-rules
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            children: [
              _buildRuleItem('Minimum 8 characters', _ruleLength),
              const SizedBox(height: 6),
              _buildRuleItem('At least one uppercase letter', _ruleUppercase),
              const SizedBox(height: 6),
              _buildRuleItem('At least one lowercase letter', _ruleLowercase),
              const SizedBox(height: 6),
              _buildRuleItem('At least one number', _ruleNumber),
              const SizedBox(height: 6),
              _buildRuleItem('At least one special character (e.g. ! @ # \$ %)', _ruleSpecial),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Confirm New Password Field
        _buildInputLabel('Confirm New Password'),
        const SizedBox(height: 6),
        TextField(
          controller: _confirmPasswordController,
          obscureText: !_showConfirmPassword,
          decoration: InputDecoration(
            hintText: 'Re-enter your new password',
            hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 13.5),
            prefixIcon: const Icon(Icons.lock_outline, color: AppColors.primaryBlue, size: 20),
            suffixIcon: IconButton(
              icon: Icon(
                _showConfirmPassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                color: _showConfirmPassword ? AppColors.primaryBlue : const Color(0xFF94A3B8),
                size: 20,
              ),
              onPressed: () => setState(() => _showConfirmPassword = !_showConfirmPassword),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border, width: 1.2),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primaryBlue, width: 2.0),
            ),
          ),
        ),

        // Error message box
        if (_error.isNotEmpty) ...[
          const SizedBox(height: 14),
          _buildMessageBox(_error, isError: true),
        ],

        // Success message box
        if (_successMsg.isNotEmpty) ...[
          const SizedBox(height: 14),
          _buildMessageBox(_successMsg, isError: false),
        ],

        const SizedBox(height: 22),

        // Action Button: Reset Password
        PrimaryPillButton(
          text: 'Reset Password',
          isLoading: _loading,
          onPressed: _handleReset,
        ),
      ],
    );
  }

  Widget _buildInputLabel(String label) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.navyText,
          fontFamily: 'Inter',
        ),
        children: [
          TextSpan(text: label),
          const TextSpan(
            text: ' *',
            style: TextStyle(color: AppColors.stockRed, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _buildRuleItem(String text, bool isChecked) {
    return Row(
      children: [
        Icon(
          isChecked ? Icons.check_circle : Icons.check_circle_outline,
          size: 16,
          color: isChecked ? AppColors.stockGreen : const Color(0xFFCBD5E1),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isChecked ? FontWeight.w600 : FontWeight.w400,
              color: isChecked ? AppColors.navyText : AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMessageBox(String message, {required bool isError}) {
    final bgColor = isError ? const Color(0xFFFEF2F2) : const Color(0xFFF0FDF4);
    final borderColor = isError ? const Color(0xFFFECACA) : const Color(0xFFBBF7D0);
    final textColor = isError ? const Color(0xFFEF4444) : const Color(0xFF16A34A);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: textColor,
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
