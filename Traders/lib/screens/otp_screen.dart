import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/app_colors.dart';
import '../core/auth_service.dart';
import '../widgets/brand_logo.dart';
import '../widgets/custom_button.dart';
import '../widgets/footer_text.dart';
import 'verification_screen.dart';

class OtpScreen extends StatefulWidget {
  final String contactInfo;

  const OtpScreen({
    super.key,
    this.contactInfo = '+91 98765 43210',
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  final List<FocusNode> _keyboardFocusNodes =
      List.generate(6, (_) => FocusNode());

  int _remainingSeconds = 28;
  Timer? _timer;
  bool _isVerifying = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
    _generateAndSendOtp();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _remainingSeconds = 28);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> _generateAndSendOtp() async {
    _startTimer();

    final channel = widget.contactInfo.contains('@') ? 'EMAIL' : 'SMS';
    await AuthService.instance.sendOtp(
      target: widget.contactInfo,
      channel: channel,
      purpose: 'LOGIN',
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    for (var node in _keyboardFocusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _onVerify() async {
    final enteredOtp = _controllers.map((c) => c.text).join();
    if (enteredOtp.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter complete 6-digit OTP code.'),
          backgroundColor: AppColors.stockRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isVerifying = true);

    final verifyResp = await AuthService.instance.verifyOtp(
      target: widget.contactInfo,
      otpCode: enteredOtp,
    );

    if (!mounted) return;
    setState(() => _isVerifying = false);

    if (verifyResp.success) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => VerificationScreen(contactInfo: widget.contactInfo),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            verifyResp.errorMessage.isNotEmpty
                ? verifyResp.errorMessage
                : 'Invalid OTP code. Please enter the correct OTP.',
          ),
          backgroundColor: AppColors.stockRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final formattedTime =
        '00:${_remainingSeconds.toString().padLeft(2, '0')}';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Back Button
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(
                    Icons.arrow_back,
                    color: AppColors.textPrimary,
                    size: 24,
                  ),
                  padding: EdgeInsets.zero,
                  alignment: Alignment.centerLeft,
                ),
              ),
              const SizedBox(height: 12),
              // Brand Logo
              const BrandLogo(height: 105),
              const SizedBox(height: 24),
              // Title
              const Text(
                'Verify Your OTP',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navyText,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 8),
              // Subtitle with phone number
              Text(
                'We have sent a 6-digit verification code to',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.contactInfo,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navyText,
                ),
              ),
              const SizedBox(height: 32),
              // 6 OTP Digit Input Boxes
              Row(
                children: List.generate(6, (index) {
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3.5),
                      child: SizedBox(
                        height: 56,
                        child: KeyboardListener(
                      focusNode: _keyboardFocusNodes[index],
                      onKeyEvent: (event) {
                        if (event is KeyDownEvent &&
                            event.logicalKey == LogicalKeyboardKey.backspace &&
                            _controllers[index].text.isEmpty &&
                            index > 0) {
                          _focusNodes[index - 1].requestFocus();
                        }
                      },
                      child: TextField(
                        controller: _controllers[index],
                        focusNode: _focusNodes[index],
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        maxLength: 1,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navyText,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: InputDecoration(
                          counterText: '',
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: EdgeInsets.zero,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.border,
                              width: 1.4,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.primaryBlue,
                              width: 2.0,
                            ),
                          ),
                        ),
                        onChanged: (value) {
                          if (value.isNotEmpty && index < 5) {
                            _focusNodes[index + 1].requestFocus();
                          } else if (value.isEmpty && index > 0) {
                            _focusNodes[index - 1].requestFocus();
                          }
                        },
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
              const SizedBox(height: 24),
              // Resend prompt & timer
              Center(
                child: Column(
                  children: [
                    const Text(
                      "Didn't receive the code?",
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: _remainingSeconds == 0
                          ? () => _generateAndSendOtp()
                          : null,
                      child: RichText(
                        text: TextSpan(
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontFamily: 'Inter',
                          ),
                          children: [
                            TextSpan(
                              text: 'Resend OTP ',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: _remainingSeconds == 0
                                    ? AppColors.primaryBlue
                                    : AppColors.primaryBlue,
                              ),
                            ),
                            TextSpan(
                              text: '($formattedTime)',
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              // Security card banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.bannerBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.bannerBorder, width: 1.2),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.verified_user_outlined,
                        color: AppColors.primaryBlue,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Your security is important',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navyText,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Never share this OTP with anyone. Atirath Group will never ask for your OTP.',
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
                  ],
                ),
              ),
              const SizedBox(height: 28),
              // Verify & Proceed Button
              PrimaryPillButton(
                text: 'Verify & Proceed',
                isLoading: _isVerifying,
                onPressed: _onVerify,
              ),
              const SizedBox(height: 26),
              // Change Mobile Number
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 1,
                      color: AppColors.borderLight,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: const Text(
                        'Change Mobile Number',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      height: 1,
                      color: AppColors.borderLight,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Footer
              const FooterText(),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
