import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/app_colors.dart';
import '../../../core/auth_service.dart';
import '../../../models/registration_data.dart';
import '../widgets/registration_stepper.dart';

class RegStep2Verification extends StatefulWidget {
  final RegistrationData data;
  final VoidCallback onPrevious;
  final VoidCallback onEditBasicDetails;
  final VoidCallback onContinueToKyc;

  const RegStep2Verification({
    super.key,
    required this.data,
    required this.onPrevious,
    required this.onEditBasicDetails,
    required this.onContinueToKyc,
  });

  @override
  State<RegStep2Verification> createState() => _RegStep2VerificationState();
}

class _RegStep2VerificationState extends State<RegStep2Verification> {
  final List<TextEditingController> _mobileOtpCtrls =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _mobileFocusNodes = List.generate(6, (_) => FocusNode());

  final List<TextEditingController> _emailOtpCtrls =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _emailFocusNodes = List.generate(6, (_) => FocusNode());

  Timer? _mobileTimer;
  Timer? _emailTimer;
  int _mobileSeconds = 30;
  int _emailSeconds = 30;

  bool _isVerifyingMobile = false;
  bool _isVerifyingEmail = false;
  String? _mobileError;
  String? _emailError;

  @override
  void initState() {
    super.initState();
    _startMobileCountdown();
    _startEmailCountdown();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _sendMobileOtp(showToast: false);
      _sendEmailOtp(showToast: false);
    });
  }

  @override
  void dispose() {
    _mobileTimer?.cancel();
    _emailTimer?.cancel();
    for (final c in _mobileOtpCtrls) {
      c.dispose();
    }
    for (final f in _mobileFocusNodes) {
      f.dispose();
    }
    for (final c in _emailOtpCtrls) {
      c.dispose();
    }
    for (final f in _emailFocusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _startMobileCountdown() {
    _mobileTimer?.cancel();
    setState(() => _mobileSeconds = 30);
    _mobileTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_mobileSeconds <= 1) {
        timer.cancel();
        setState(() => _mobileSeconds = 0);
      } else {
        setState(() => _mobileSeconds--);
      }
    });
  }

  void _startEmailCountdown() {
    _emailTimer?.cancel();
    setState(() => _emailSeconds = 30);
    _emailTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_emailSeconds <= 1) {
        timer.cancel();
        setState(() => _emailSeconds = 0);
      } else {
        setState(() => _emailSeconds--);
      }
    });
  }

  Future<void> _sendMobileOtp({bool showToast = true}) async {
    if (widget.data.mobileNumber.isEmpty) return;
    await AuthService.instance.sendOtp(
      target: widget.data.mobileNumber,
      channel: 'SMS',
      purpose: 'REGISTRATION',
    );
    if (showToast && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('OTP sent to ${widget.data.formattedMobile}'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _sendEmailOtp({bool showToast = true}) async {
    if (widget.data.emailAddress.isEmpty) return;
    await AuthService.instance.sendOtp(
      target: widget.data.emailAddress,
      channel: 'EMAIL',
      purpose: 'REGISTRATION',
    );
    if (showToast && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Verification code sent to ${widget.data.emailAddress}'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  String _collectOtp(List<TextEditingController> ctrls) {
    return ctrls.map((c) => c.text.trim()).join();
  }

  Future<void> _verifyMobile() async {
    if (widget.data.isMobileVerified) return;
    final code = _collectOtp(_mobileOtpCtrls);
    if (code.length < 6) {
      setState(() => _mobileError = 'Enter the 6-digit OTP');
      return;
    }

    setState(() {
      _isVerifyingMobile = true;
      _mobileError = null;
    });

    final resp = await AuthService.instance.verifyOtp(
      target: widget.data.mobileNumber,
      otpCode: code,
      purpose: 'REGISTRATION',
    );

    if (!mounted) return;
    setState(() {
      _isVerifyingMobile = false;
      if (resp.success && resp.data != false) {
        widget.data.isMobileVerified = true;
        widget.data.otpCode = code;
        _mobileTimer?.cancel();
      } else {
        _mobileError = resp.errorMessage.isNotEmpty
            ? resp.errorMessage
            : 'Invalid OTP code';
      }
    });
  }

  Future<void> _verifyEmail() async {
    if (widget.data.isEmailVerified) return;
    final code = _collectOtp(_emailOtpCtrls);
    if (code.length < 6) {
      setState(() => _emailError = 'Enter the 6-digit OTP');
      return;
    }

    setState(() {
      _isVerifyingEmail = true;
      _emailError = null;
    });

    final resp = await AuthService.instance.verifyOtp(
      target: widget.data.emailAddress,
      otpCode: code,
      purpose: 'REGISTRATION',
    );

    if (!mounted) return;
    setState(() {
      _isVerifyingEmail = false;
      if (resp.success && resp.data != false) {
        widget.data.isEmailVerified = true;
        widget.data.emailOtpCode = code;
        _emailTimer?.cancel();
      } else {
        _emailError = resp.errorMessage.isNotEmpty
            ? resp.errorMessage
            : 'Invalid OTP code';
      }
    });
  }

  void _handleContinue() {
    if (!widget.data.isMobileVerified || !widget.data.isEmailVerified) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please verify both mobile number and email address to proceed.'),
          backgroundColor: AppColors.stockRed,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }
    widget.onContinueToKyc();
  }

  String _formatCountdown(int seconds) {
    final s = seconds.toString().padLeft(2, '0');
    return '00:$s';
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
    final bothVerified = widget.data.isMobileVerified && widget.data.isEmailVerified;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: const [
              Expanded(
                child: Text(
                  'Create Your Account',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navyDark,
                    letterSpacing: -0.4,
                  ),
                ),
              ),
              Text(
                'Step 2 of 4',
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const RegistrationStepper(activeStep: 2),
          const SizedBox(height: 22),

          const Text(
            'Verification',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: AppColors.navyDark,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Verify your mobile number and email address to proceed.',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),

          // Mobile Number Card
          _buildVerificationCard(
            icon: Icons.phone_outlined,
            title: 'Mobile Number',
            subtitle: 'We will send a 6-digit OTP to your mobile number.',
            valueWidget: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _flagForCode(widget.data.countryCode),
                  style: const TextStyle(fontSize: 15),
                ),
                const SizedBox(width: 6),
                Text(
                  widget.data.formattedMobile.trim().isNotEmpty
                      ? widget.data.formattedMobile
                      : '+91 —',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.navyText,
                  ),
                ),
              ],
            ),
            isVerified: widget.data.isMobileVerified,
            isVerifying: _isVerifyingMobile,
            errorText: _mobileError,
            ctrls: _mobileOtpCtrls,
            focusNodes: _mobileFocusNodes,
            secondsLeft: _mobileSeconds,
            onVerify: _verifyMobile,
            onEdit: widget.onEditBasicDetails,
            onResend: () {
              _startMobileCountdown();
              _sendMobileOtp();
            },
            onOtpChanged: () {
              if (_mobileError != null) setState(() => _mobileError = null);
            },
          ),
          const SizedBox(height: 14),

          // Email Address Card
          _buildVerificationCard(
            icon: Icons.mail_outline_rounded,
            title: 'Email Address',
            subtitle: 'We will send a verification code to your email address.',
            valueWidget: Text(
              widget.data.emailAddress.isNotEmpty ? widget.data.emailAddress : '—',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.navyText,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            isVerified: widget.data.isEmailVerified,
            isVerifying: _isVerifyingEmail,
            errorText: _emailError,
            ctrls: _emailOtpCtrls,
            focusNodes: _emailFocusNodes,
            secondsLeft: _emailSeconds,
            onVerify: _verifyEmail,
            onEdit: widget.onEditBasicDetails,
            onResend: () {
              _startEmailCountdown();
              _sendEmailOtp();
            },
            onOtpChanged: () {
              if (_emailError != null) setState(() => _emailError = null);
            },
          ),
          const SizedBox(height: 16),

          // Verification Progress Banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.greenLightTint,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.stockGreenBorder, width: 1.2),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(
                    color: AppColors.stockGreenBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.shield_outlined,
                    size: 18,
                    color: bothVerified ? AppColors.stockGreen : AppColors.textSlate,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Verification Progress',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navyDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        bothVerified
                            ? 'Both mobile number and email address are verified.'
                            : 'Please complete verification for both mobile and email to proceed.',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        children: [
                          _buildMiniStatus(
                            label: widget.data.isMobileVerified
                                ? 'Mobile Verified'
                                : 'Mobile Pending',
                            verified: widget.data.isMobileVerified,
                          ),
                          _buildMiniStatus(
                            label: widget.data.isEmailVerified
                                ? 'Email Verified'
                                : 'Email Pending',
                            verified: widget.data.isEmailVerified,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Status',
                        style: TextStyle(
                          fontSize: 10.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        bothVerified ? 'Verified' : 'Pending',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: bothVerified
                              ? AppColors.stockGreen
                              : AppColors.navyText,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Previous / Continue to KYC buttons
          Row(
            children: [
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    onPressed: widget.onPrevious,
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
                    onPressed: _handleContinue,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      elevation: 0,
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
                          Text(
                            'Continue to KYC',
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
      ),
    );
  }

  Widget _buildMiniStatus({required String label, required bool verified}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.check_circle_rounded,
          size: 14,
          color: verified ? AppColors.stockGreen : AppColors.slateGray400,
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: verified ? AppColors.stockGreen : AppColors.greenDark,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVerificationCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget valueWidget,
    required bool isVerified,
    required bool isVerifying,
    required String? errorText,
    required List<TextEditingController> ctrls,
    required List<FocusNode> focusNodes,
    required int secondsLeft,
    required VoidCallback onVerify,
    required VoidCallback onEdit,
    required VoidCallback onResend,
    required VoidCallback onOtpChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isVerified ? AppColors.stockGreenBorder : AppColors.borderSubtle,
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: isVerified ? AppColors.stockGreenBg : AppColors.blueSoftBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isVerified ? Icons.check_rounded : icon,
                  size: 19,
                  color: isVerified ? AppColors.stockGreen : AppColors.blueLight,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.navyDark,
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
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: AppColors.scaffoldAlt,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.borderSubtle, width: 1),
                      ),
                      child: valueWidget,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (isVerified)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.stockGreenBg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle_rounded, size: 14, color: AppColors.stockGreen),
                      SizedBox(width: 4),
                      Text(
                        'Verified',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.stockGreen,
                        ),
                      ),
                    ],
                  ),
                )
              else
                SizedBox(
                  height: 32,
                  child: ElevatedButton(
                    onPressed: isVerifying ? null : onVerify,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: isVerifying
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Verify',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                          ),
                  ),
                ),
              const SizedBox(width: 10),
              TextButton(
                onPressed: onEdit,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Edit',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.blueLight,
                  ),
                ),
              ),
            ],
          ),
          if (!isVerified) ...[
            const SizedBox(height: 10),
            const Text(
              'Enter OTP',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.navyDark,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (int i = 0; i < 6; i++) ...[
                  Expanded(
                    child: SizedBox(
                      height: 42,
                      child: TextField(
                        controller: ctrls[i],
                        focusNode: focusNodes[i],
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(1),
                        ],
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navyText,
                        ),
                        decoration: InputDecoration(
                          contentPadding: EdgeInsets.zero,
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: AppColors.borderSubtle, width: 1.2),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: AppColors.borderSubtle, width: 1.2),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: AppColors.blueLight, width: 1.5),
                          ),
                        ),
                        onChanged: (val) {
                          onOtpChanged();
                          if (val.isNotEmpty && i < 5) {
                            focusNodes[i + 1].requestFocus();
                          } else if (val.isEmpty && i > 0) {
                            focusNodes[i - 1].requestFocus();
                          }
                        },
                      ),
                    ),
                  ),
                  if (i < 5) const SizedBox(width: 6),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (errorText != null)
                  Expanded(
                    child: Text(
                      errorText,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.stockRed,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  )
                else
                  const Spacer(),
                GestureDetector(
                  onTap: secondsLeft == 0 ? onResend : null,
                  child: Text(
                    secondsLeft > 0
                        ? 'Resend OTP (${_formatCountdown(secondsLeft)})'
                        : 'Resend OTP',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: secondsLeft == 0
                          ? AppColors.blueLight
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
