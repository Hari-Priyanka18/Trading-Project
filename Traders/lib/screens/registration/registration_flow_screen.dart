import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/app_colors.dart';
import '../../core/auth_service.dart';
import '../../models/mobile_auth_models.dart';
import '../../models/registration_data.dart';
import '../../services/mobile_auth_api_service.dart';
import '../../widgets/brand_logo.dart';
import '../../widgets/step_progress_indicator.dart';
import '../biometric_setup_screen.dart';
import '../request_status_screen.dart';
import '../sign_in_screen.dart';
import 'steps/reg_step1_basic_details.dart';
import 'steps/reg_step2_verification.dart';
import 'steps/reg_step3_kyc.dart';
import 'steps/reg_step3_preview.dart';
import 'steps/reg_step4_complete.dart';
import 'steps/step0_welcome.dart';

class RegistrationFlowScreen extends StatefulWidget {
  final int initialStep;

  const RegistrationFlowScreen({
    super.key,
    this.initialStep = 0,
  });

  @override
  State<RegistrationFlowScreen> createState() => _RegistrationFlowScreenState();
}

class _RegistrationFlowScreenState extends State<RegistrationFlowScreen> {
  static const int _lastPageIndex = 5;

  late final PageController _pageController;
  late int _currentStep;
  final RegistrationData _data = RegistrationData();

  @override
  void initState() {
    super.initState();
    _currentStep = widget.initialStep.clamp(0, _lastPageIndex);
    _pageController = PageController(initialPage: _currentStep);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToStep(int step) {
    if (step < 0 || step > _lastPageIndex) return;
    setState(() => _currentStep = step);
    _pageController.animateToPage(
      step,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _nextStep() {
    if (_currentStep < _lastPageIndex) {
      _goToStep(_currentStep + 1);
    }
  }

  void _previousStep() {
    if (_currentStep > widget.initialStep) {
      _goToStep(_currentStep - 1);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  Future<void> _submitApplication() async {
    try {
      final apiResp = _data.accountType == 'CORPORATE'
          ? await AuthService.instance.registerCorporateWithApi(
              companyName: _data.companyName.isNotEmpty ? _data.companyName : _data.fullName,
              registrationId: _data.registrationNumber.isNotEmpty
                  ? _data.registrationNumber
                  : _data.panNumber,
              contactPersonName: _data.fullName,
              email: _data.emailAddress,
              mobileNumber: _data.mobileNumber,
              password: _data.password,
              referralCode: _data.referralCode.isNotEmpty ? _data.referralCode : null,
            )
          : await AuthService.instance.registerIndividualWithApi(
              fullName: _data.fullName,
              email: _data.emailAddress,
              mobileNumber: _data.mobileNumber,
              password: _data.password,
              referralCode: _data.referralCode.isNotEmpty ? _data.referralCode : null,
            );

      if (!apiResp.success) {
        if (AuthService.instance.isRealBackendResponse(apiResp)) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  apiResp.errorMessage.isNotEmpty
                      ? apiResp.errorMessage
                      : 'Email or mobile number is already registered.',
                ),
                backgroundColor: AppColors.stockRed,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
          return;
        }
        AuthService.instance.registerUser(_data);
      } else if (_data.profilePhotoPath != null && _data.profilePhotoPath!.isNotEmpty) {
        final current = AuthService.instance.currentUser;
        AuthService.instance.setCurrentUser(
          current.copyWith(
            profilePhotoPath: _data.profilePhotoPath,
            panNumber: _data.panNumber,
            dateOfBirth: _data.dateOfBirth,
            country: _data.country,
            bankName: _data.bankName,
          ),
        );
      }

      if (AuthService.instance.isAuthenticated) {
        try {
          await MobileAuthApiService.instance.submitKyc(
            KycSubmitRequest(
              fullName: _data.panFullName.isNotEmpty ? _data.panFullName : _data.fullName,
              gender: _data.gender,
              dateOfBirth: _data.dateOfBirth,
              panNumber: _data.panNumber,
              aadhaarNumber: _data.aadhaarNumber,
              addressLine1: _data.branchName,
              city: _data.branchName,
              state: '',
              pincode: '',
              occupation: _data.companyName.isNotEmpty ? _data.companyName : 'Investor',
              incomeRange: '',
            ),
          );
        } catch (_) {}

        try {
          await MobileAuthApiService.instance.submitBankDetails(
            BankDetailsRequest(
              bankName: _data.bankName,
              accountNumber: _data.accountNumber,
              ifscCode: _data.ifscCode,
              accountHolderName: _data.accountHolderName,
            ),
          );
        } catch (_) {}
      }
    } catch (_) {
      AuthService.instance.registerUser(_data);
    }

    _data.isAccountCreated = true;
    if (mounted) {
      _goToStep(5);
    }
  }

  Future<void> _handleGoToDashboard() async {
    AuthService.instance.registerUser(_data);
    final prefs = await SharedPreferences.getInstance();
    final alreadyPrompted =
        prefs.getBool('auth_biometric_first_time_prompted') ?? false;
    final isBioEnabled = AuthService.instance.isBiometricEnabled ||
        (prefs.getBool('auth_biometric_enabled') ?? false);
    if (!isBioEnabled && !alreadyPrompted) {
      await prefs.setBool('auth_biometric_first_time_prompted', true);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const BiometricSetupScreen(isFromSettings: false),
        ),
        (route) => false,
      );
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      '/dashboard',
      (route) => false,
    );
  }

  void _handleSignIn() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => const SignInScreen(),
      ),
    );
  }

  void _handleViewApplicationStatus() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RequestStatusScreen(
          organization: _data.companyName.isNotEmpty
              ? _data.companyName
              : (_data.fullName.isNotEmpty ? _data.fullName : 'Atirath Group'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isWelcomeStep = _currentStep == 0;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isWelcomeStep ? 430 : 600),
            child: Column(
              children: [
                if (isWelcomeStep)
                  Padding(
                    padding: const EdgeInsets.only(top: 24, left: 16, right: 16, bottom: 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          'assets/images/onboarding_logo.png',
                          height: 80,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.high,
                          errorBuilder: (context, error, stackTrace) {
                            return const BrandLogo(
                              height: 80,
                              showUnderline: false,
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        const StepProgressIndicator(
                          currentStep: 0,
                          totalSteps: 4,
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: PageView(
                      controller: _pageController,
                      physics: const NeverScrollableScrollPhysics(),
                      onPageChanged: (page) {
                        setState(() => _currentStep = page);
                      },
                      children: [
                        // Page 0: Welcome ("Let's create your account")
                        Step0Welcome(
                          onGetStarted: _nextStep,
                          onSignIn: _handleSignIn,
                        ),
                        // Page 1: Basic Details (Step 1 of 4)
                        RegStep1BasicDetails(
                          data: _data,
                          onContinue: _nextStep,
                        ),
                        // Page 2: Verification (Step 2 of 4)
                        RegStep2Verification(
                          data: _data,
                          onPrevious: _previousStep,
                          onEditBasicDetails: () => _goToStep(1),
                          onContinueToKyc: _nextStep,
                        ),
                        // Page 3: KYC Verification (Step 3 of 4)
                        RegStep3Kyc(
                          data: _data,
                          onPrevious: _previousStep,
                          onSubmit: () async => _goToStep(4),
                        ),
                        // Page 4: Application Preview (Step 3 of 4)
                        RegStep3Preview(
                          data: _data,
                          onPrevious: () => _goToStep(3),
                          onEditBasicDetails: () => _goToStep(1),
                          onEditKycDetails: () => _goToStep(3),
                          onSubmitApplication: _submitApplication,
                        ),
                        // Page 5: Complete (Step 4 of 4)
                        RegStep4Complete(
                          data: _data,
                          onGoToDashboard: _handleGoToDashboard,
                          onViewApplicationStatus: _handleViewApplicationStatus,
                          onSignIn: _handleSignIn,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
