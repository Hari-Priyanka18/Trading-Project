import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/app_colors.dart';
import '../../../core/auth_service.dart';
import '../../../models/registration_data.dart';
import '../../../widgets/registration_inputs.dart';

class Step7Otp extends StatefulWidget {
  final RegistrationData data;
  final VoidCallback onVerifySuccess;
  final VoidCallback onBack;

  const Step7Otp({
    super.key,
    required this.data,
    required this.onVerifySuccess,
    required this.onBack,
  });

  @override
  State<Step7Otp> createState() => _Step7OtpState();
}

class _Step7OtpState extends State<Step7Otp> {
  final int _otpLength = 6;
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;
  late final List<FocusNode> _keyboardFocusNodes;
  Timer? _timer;
  int _countdownSeconds = 28;
  bool _canResend = false;
  bool _isVerifying = false;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(_otpLength, (_) => TextEditingController());
    _focusNodes = List.generate(_otpLength, (_) => FocusNode());
    _keyboardFocusNodes = List.generate(_otpLength, (_) => FocusNode());
    _startTimer();
    _generateOtp();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() {
      _countdownSeconds = 28;
      _canResend = false;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdownSeconds > 0) {
        setState(() => _countdownSeconds--);
      } else {
        setState(() => _canResend = true);
        timer.cancel();
      }
    });
  }

  Future<void> _generateOtp() async {
    _startTimer();
    final destination = widget.data.verificationMethod == 'mobile'
        ? widget.data.mobileNumber
        : widget.data.emailAddress;
    final channel = widget.data.verificationMethod == 'mobile' ? 'SMS' : 'EMAIL';

    await AuthService.instance.sendOtp(
      target: destination,
      channel: channel,
      purpose: 'REGISTRATION',
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (var c in _controllers) {
      c.dispose();
    }
    for (var f in _focusNodes) {
      f.dispose();
    }
    for (var f in _keyboardFocusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _otpCode => _controllers.map((c) => c.text).join();
  bool get _isOtpComplete => _otpCode.length == _otpLength;

  void _onDigitChanged(int index, String value) {
    if (value.isNotEmpty) {
      if (index < _otpLength - 1) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
      }
    } else {
      if (index > 0) {
        _focusNodes[index - 1].requestFocus();
      }
    }
    setState(() {});
  }

  Future<void> _handleVerify() async {
    if (!_isOtpComplete) return;

    setState(() => _isVerifying = true);
    final destination = widget.data.verificationMethod == 'mobile'
        ? widget.data.mobileNumber
        : widget.data.emailAddress;

    final verifyResp = await AuthService.instance.verifyOtp(
      target: destination,
      otpCode: _otpCode,
      purpose: 'REGISTRATION',
    );

    if (!mounted) return;
    setState(() => _isVerifying = false);

    if (verifyResp.success) {
      widget.data.otpCode = _otpCode;
      widget.onVerifySuccess();
    } else {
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
    final destination = widget.data.verificationMethod == 'mobile'
        ? widget.data.formattedMobile
        : widget.data.emailAddress;

    final timerString =
        '00:${_countdownSeconds.toString().padLeft(2, '0')}';

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 14),
          const Text(
            'Enter OTP',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.navyText,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Enter the 6-digit OTP sent to\n$destination',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 32),

          // 6-digit OTP input boxes
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(_otpLength, (index) {
              final isFocused = _focusNodes[index].hasFocus;
              final hasValue = _controllers[index].text.isNotEmpty;

              return Container(
                width: 44,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isFocused
                        ? AppColors.primaryBlue
                        : (hasValue
                            ? AppColors.pinBorder
                            : AppColors.otpBoxBorder),
                    width: isFocused ? 1.8 : 1.2,
                  ),
                  boxShadow: isFocused
                      ? [
                          BoxShadow(
                            color: AppColors.primaryBlue.withValues(alpha: 0.12),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                alignment: Alignment.center,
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
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    maxLength: 1,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navyText,
                    ),
                    decoration: const InputDecoration(
                      counterText: '',
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (val) => _onDigitChanged(index, val),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 24),

          // Resend Timer Row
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
                  onTap: _canResend ? () => _generateOtp() : null,
                  child: Text(
                    _canResend ? 'Resend OTP' : 'Resend OTP ($timerString)',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: _canResend
                          ? AppColors.primaryBlue
                          : AppColors.blueAccent,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // Nav Row: Back & Verify
          RegistrationNavRow(
            onBack: widget.onBack,
            onNext: _handleVerify,
            nextText: 'Verify',
            isNextEnabled: _isOtpComplete,
            isNextLoading: _isVerifying,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
