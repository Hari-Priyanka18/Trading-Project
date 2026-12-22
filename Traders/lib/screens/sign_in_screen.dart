import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/app_colors.dart';
import '../core/auth_service.dart';
import '../widgets/brand_logo.dart';
import '../widgets/custom_button.dart';
import '../widgets/footer_text.dart';
import 'otp_screen.dart';
import 'main_navigation_shell.dart';
import 'registration/registration_flow_screen.dart';
import 'forgot_password_screen.dart';
import '../services/biometric_service.dart';

class SignInScreen extends StatefulWidget {
  final String? initialIdentifier;
  final int? initialTab;

  const SignInScreen({
    super.key,
    this.initialIdentifier,
    this.initialTab,
  });

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  int _selectedTab = 0; // 0 = Mobile Number, 1 = Email
  bool _obscurePassword = true;
  bool _rememberMe = false;
  bool _isLoading = false;
  bool _isBiometricAvailable = false;
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String? _phoneError;
  String? _emailError;
  String? _passwordError;

  bool get _hasMinLength => _passwordController.text.length >= 8;
  bool get _hasUpperAndLower =>
      _passwordController.text.contains(RegExp(r'[A-Z]')) &&
      _passwordController.text.contains(RegExp(r'[a-z]'));
  bool get _hasNumber => _passwordController.text.contains(RegExp(r'[0-9]'));
  bool get _hasSpecial =>
      _passwordController.text.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
  bool get _isPasswordValid =>
      _hasMinLength && _hasUpperAndLower && _hasNumber && _hasSpecial;

  @override
  void initState() {
    super.initState();
    _phoneController.addListener(_onPhoneChanged);
    _emailController.addListener(_onEmailChanged);
    _passwordController.addListener(_onPasswordChanged);

    if (widget.initialIdentifier != null && widget.initialIdentifier!.isNotEmpty) {
      final isEmail = widget.initialTab == 1 || widget.initialIdentifier!.contains('@');
      _selectedTab = isEmail ? 1 : 0;
      if (isEmail) {
        _emailController.text = widget.initialIdentifier!;
      } else {
        _phoneController.text = widget.initialIdentifier!.replaceAll(' ', '');
      }
    }

    // Check biometric availability and auto-prompt if already enabled
    _checkBiometricStatus();
    _loadRememberedCredentials();
  }

  Future<void> _loadRememberedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final rememberMe = prefs.getBool('auth_remember_me') ?? false;
    if (rememberMe) {
      final savedId = prefs.getString('auth_remembered_identifier') ?? '';
      final savedTab = prefs.getInt('auth_remembered_tab') ?? (savedId.contains('@') ? 1 : 0);
      final savedPassword = prefs.getString('auth_remembered_password') ?? '';

      setState(() {
        _rememberMe = true;
        if (widget.initialIdentifier == null || widget.initialIdentifier!.isEmpty) {
          _selectedTab = savedTab;
          if (savedTab == 1 || savedId.contains('@')) {
            _emailController.text = savedId;
          } else {
            _phoneController.text = savedId;
          }
          if (savedPassword.isNotEmpty) {
            _passwordController.text = savedPassword;
          }
        }
      });
    }
  }

  void _toggleRememberMe(bool val) async {
    setState(() {
      _rememberMe = val;
    });
    final prefs = await SharedPreferences.getInstance();
    if (val) {
      final identifier = _selectedTab == 0
          ? _phoneController.text.replaceAll(' ', '').trim()
          : _emailController.text.trim();
      final password = _passwordController.text;
      await prefs.setBool('auth_remember_me', true);
      if (identifier.isNotEmpty) {
        await prefs.setString('auth_remembered_identifier', identifier);
        await prefs.setInt('auth_remembered_tab', _selectedTab);
      }
      if (password.isNotEmpty) {
        await prefs.setString('auth_remembered_password', password);
      }
    } else {
      await prefs.remove('auth_remember_me');
      await prefs.remove('auth_remembered_identifier');
      await prefs.remove('auth_remembered_tab');
      await prefs.remove('auth_remembered_password');
    }
  }

  Future<void> _checkBiometricStatus() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final isSavedEnabled = prefs.getBool('auth_biometric_enabled') ?? false;
    final isBioEnabled = AuthService.instance.isBiometricEnabled || isSavedEnabled;
    setState(() {
      _isBiometricAvailable = isBioEnabled;
    });

    if (isBioEnabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _handleBiometricSignIn(isAutoPrompt: true);
        }
      });
    }
  }

  void _onPhoneChanged() {
    if (_phoneError != null) {
      setState(() => _phoneError = null);
    }
    if (_rememberMe && _selectedTab == 0) {
      SharedPreferences.getInstance().then((prefs) {
        prefs.setString('auth_remembered_identifier', _phoneController.text.replaceAll(' ', '').trim());
      });
    }
  }

  void _onEmailChanged() {
    if (_emailError != null) {
      setState(() => _emailError = null);
    }
    if (_rememberMe && _selectedTab == 1) {
      SharedPreferences.getInstance().then((prefs) {
        prefs.setString('auth_remembered_identifier', _emailController.text.trim());
      });
    }
  }

  void _onPasswordChanged() {
    setState(() {
      if (_passwordError != null) _passwordError = null;
    });
    if (_rememberMe) {
      SharedPreferences.getInstance().then((prefs) {
        prefs.setString('auth_remembered_password', _passwordController.text);
      });
    }
  }

  void _switchTab(int tab) {
    if (_selectedTab != tab) {
      FocusManager.instance.primaryFocus?.unfocus();
      setState(() {
        _selectedTab = tab;
        _phoneError = null;
        _emailError = null;
      });
      if (_rememberMe) {
        SharedPreferences.getInstance().then((prefs) {
          prefs.setInt('auth_remembered_tab', tab);
          final id = tab == 0
              ? _phoneController.text.replaceAll(' ', '').trim()
              : _emailController.text.trim();
          if (id.isNotEmpty) {
            prefs.setString('auth_remembered_identifier', id);
          }
        });
      }
    }
  }

  bool _validateInputs() {
    bool isValid = true;
    String? phoneErr;
    String? emailErr;
    String? passwordErr;

    if (_selectedTab == 0) {
      final phone = _phoneController.text.replaceAll(' ', '').trim();
      if (phone.isEmpty) {
        phoneErr = 'Please enter your mobile number';
        isValid = false;
      } else if (phone.length != 10 || !RegExp(r'^[6-9]\d{9}$').hasMatch(phone)) {
        phoneErr = 'Please enter a valid 10-digit mobile number';
        isValid = false;
      }
    } else {
      final email = _emailController.text.trim();
      final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
      if (email.isEmpty) {
        emailErr = 'Please enter your corporate email';
        isValid = false;
      } else if (!emailRegex.hasMatch(email)) {
        emailErr = 'Please enter a valid email address';
        isValid = false;
      }
    }

    if (_passwordController.text.isEmpty) {
      passwordErr = 'Please enter your password';
      isValid = false;
    } else if (!_isPasswordValid) {
      passwordErr = 'Password does not meet the required criteria';
      isValid = false;
    }

    setState(() {
      _phoneError = phoneErr;
      _emailError = emailErr;
      _passwordError = passwordErr;
    });

    return isValid;
  }

  Future<void> _onSignIn() async {
    if (!_validateInputs()) {
      return;
    }

    final identifier = _selectedTab == 0
        ? _phoneController.text.replaceAll(' ', '').trim()
        : _emailController.text.trim();
    final password = _passwordController.text;

    // Persist or clear Remember Me credentials
    final prefs = await SharedPreferences.getInstance();
    if (_rememberMe) {
      await prefs.setBool('auth_remember_me', true);
      await prefs.setString('auth_remembered_identifier', identifier);
      await prefs.setInt('auth_remembered_tab', _selectedTab);
      await prefs.setString('auth_remembered_password', password);
    } else {
      await prefs.remove('auth_remember_me');
      await prefs.remove('auth_remembered_identifier');
      await prefs.remove('auth_remembered_tab');
      await prefs.remove('auth_remembered_password');
    }

    setState(() => _isLoading = true);

    final apiResp = await AuthService.instance.loginWithApi(
      identifier: identifier,
      password: password,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (apiResp.success) {
      final destinationNumber = _selectedTab == 0
          ? '+91 $identifier'
          : identifier;

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => OtpScreen(contactInfo: destinationNumber),
        ),
      );
    } else {
      setState(() {
        final msg = apiResp.errorMessage;
        if (msg.toLowerCase().contains('password') || msg.toLowerCase().contains('credential')) {
          _passwordError = msg;
        } else if (_selectedTab == 0) {
          _phoneError = msg;
        } else {
          _emailError = msg;
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(apiResp.errorMessage),
          backgroundColor: AppColors.stockRed,
        ),
      );
    }
  }

  Future<void> _handleBiometricSignIn({bool isAutoPrompt = false}) async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final isSavedEnabled = prefs.getBool('auth_biometric_enabled') ?? false;
    final isBioEnabled = AuthService.instance.isBiometricEnabled || isSavedEnabled;

    if (!isBioEnabled) {
      if (!isAutoPrompt) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Biometric login is not enabled. Please sign in with your credentials first.'),
            backgroundColor: AppColors.stockRed,
          ),
        );
      }
      return;
    }

    final bioResult = await BiometricService.instance.authenticate(
      reason: 'Touch fingerprint sensor or look at screen to sign in',
    );

    if (!mounted) return;

    if (!bioResult.success) {
      if (!isAutoPrompt) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(bioResult.message ?? 'Biometric authentication was cancelled or not recognized.'),
            backgroundColor: AppColors.stockRed,
            duration: const Duration(seconds: 3),
          ),
        );
      }
      return;
    }

    final response = await AuthService.instance.loginWithBiometric();
    if (!mounted) return;

    if (response.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Welcome back, ${AuthService.instance.currentUser.fullName}!'),
          backgroundColor: AppColors.forestGreen,
          duration: const Duration(seconds: 2),
        ),
      );
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainNavigationShell()),
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response.errorMessage.isNotEmpty
              ? response.errorMessage
              : 'Biometric verification failed. Please sign in with password.'),
          backgroundColor: AppColors.stockRed,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _showForgotPasswordSheet() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ForgotPasswordScreen(
          initialMethod: _selectedTab == 1 ? 'email' : 'mobile',
          initialIdentifier: _selectedTab == 1
              ? _emailController.text.trim()
              : _phoneController.text.trim(),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _phoneController.removeListener(_onPhoneChanged);
    _emailController.removeListener(_onEmailChanged);
    _passwordController.removeListener(_onPasswordChanged);
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final availableHeight = constraints.maxHeight;
                final logoHeight = (availableHeight * 0.12).clamp(84.0, 106.0);

                return SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: availableHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Spacer(flex: 1),

                            // Centered Company Logo matching Onboarding
                            Center(
                              child: Image.asset(
                                'assets/images/onboarding_logo.png',
                                height: logoHeight,
                                fit: BoxFit.contain,
                                filterQuality: FilterQuality.high,
                                errorBuilder: (context, error, stackTrace) {
                                  return BrandLogo(
                                    height: logoHeight + 20,
                                    showUnderline: true,
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Heading: Welcome Back
                            const Text(
                              'Welcome Back',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: AppColors.navyText,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 4),

                            // Subtitle: Sign in to your account
                            const Text(
                              'Sign in to your account',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textSecondary,
                              ),
                            ),

                            const Spacer(flex: 2),
                            const SizedBox(height: 6),

                            // Segmented Switcher: Mobile Number vs Email
                            Container(
                              height: 42,
                              padding: const EdgeInsets.all(3.5),
                              decoration: BoxDecoration(
                                color: AppColors.inputFieldBg,
                                borderRadius: BorderRadius.circular(21),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () => _switchTab(0),
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 200),
                                        decoration: BoxDecoration(
                                          color: _selectedTab == 0
                                              ? AppColors.primaryBlue
                                              : Colors.transparent,
                                          borderRadius: BorderRadius.circular(18),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          'Mobile Number',
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w600,
                                            color: _selectedTab == 0
                                                ? Colors.white
                                                : AppColors.textSecondary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () => _switchTab(1),
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 200),
                                        decoration: BoxDecoration(
                                          color: _selectedTab == 1
                                              ? AppColors.primaryBlue
                                              : Colors.transparent,
                                          borderRadius: BorderRadius.circular(18),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          'Email',
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w600,
                                            color: _selectedTab == 1
                                                ? Colors.white
                                                : AppColors.textSecondary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Label for input
                            Text(
                              _selectedTab == 0 ? 'Mobile Number' : 'Email',
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),

                            // Input Box: Mobile or Email
                            if (_selectedTab == 0)
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: _phoneError != null
                                        ? AppColors.stockRed
                                        : AppColors.borderSubtitle,
                                    width: 1.2,
                                  ),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      height: 48,
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          // Country Code
                                          const Padding(
                                            padding: EdgeInsets.symmetric(horizontal: 14.0),
                                            child: Text(
                                              '+91',
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                          ),
                                          // Divider line
                                          Container(
                                            width: 1.2,
                                            height: 24,
                                            color: AppColors.borderSubtle,
                                          ),
                                          // Phone input field
                                          Expanded(
                                            child: TextField(
                                              key: const ValueKey('phone_input_field'),
                                              controller: _phoneController,
                                              keyboardType: TextInputType.phone,
                                              inputFormatters: [
                                                FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]')),
                                                LengthLimitingTextInputFormatter(11),
                                              ],
                                              textAlignVertical: TextAlignVertical.center,
                                              style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w500,
                                                color: AppColors.textPrimary,
                                              ),
                                              decoration: const InputDecoration(
                                                isDense: true,
                                                border: InputBorder.none,
                                                enabledBorder: InputBorder.none,
                                                focusedBorder: InputBorder.none,
                                                contentPadding: EdgeInsets.symmetric(
                                                  horizontal: 14,
                                                  vertical: 11,
                                                ),
                                                hintText: '98765 43210',
                                                hintStyle: TextStyle(
                                                  color: AppColors.textHint,
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                                filled: false,
                                              ),
                                            ),
                                          ),
                                          if (_phoneError != null)
                                            const Padding(
                                              padding: EdgeInsets.only(right: 12.0),
                                              child: Icon(Icons.error_outline_rounded, size: 18, color: AppColors.stockRed),
                                            ),
                                        ],
                                      ),
                                    ),
                                    if (_phoneError != null)
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.only(left: 14, right: 14, bottom: 8),
                                        child: Text(
                                          _phoneError!,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: AppColors.stockRed,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              )
                            else
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: _emailError != null
                                        ? AppColors.stockRed
                                        : AppColors.borderSubtitle,
                                    width: 1.2,
                                  ),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      height: 48,
                                      child: Row(
                                        children: [
                                          const Padding(
                                            padding: EdgeInsets.symmetric(horizontal: 14.0),
                                            child: Icon(
                                              Icons.email_outlined,
                                              color: AppColors.textHint,
                                              size: 20,
                                            ),
                                          ),
                                          Expanded(
                                            child: TextField(
                                              key: const ValueKey('email_input_field'),
                                              controller: _emailController,
                                              keyboardType: TextInputType.emailAddress,
                                              inputFormatters: [
                                                LengthLimitingTextInputFormatter(50),
                                                FilteringTextInputFormatter.deny(RegExp(r'\s')),
                                              ],
                                              textAlignVertical: TextAlignVertical.center,
                                              style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w500,
                                                color: AppColors.textPrimary,
                                              ),
                                              decoration: const InputDecoration(
                                                isDense: true,
                                                border: InputBorder.none,
                                                enabledBorder: InputBorder.none,
                                                focusedBorder: InputBorder.none,
                                                contentPadding: EdgeInsets.symmetric(vertical: 11),
                                                hintText: 'Enter your corporate email',
                                                hintStyle: TextStyle(
                                                  color: AppColors.textHint,
                                                  fontSize: 14,
                                                ),
                                                filled: false,
                                              ),
                                            ),
                                          ),
                                          if (_emailError != null)
                                            const Padding(
                                              padding: EdgeInsets.only(right: 12.0),
                                              child: Icon(Icons.error_outline_rounded, size: 18, color: AppColors.stockRed),
                                            ),
                                        ],
                                      ),
                                    ),
                                    if (_emailError != null)
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.only(left: 14, right: 14, bottom: 8),
                                        child: Text(
                                          _emailError!,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: AppColors.stockRed,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            const SizedBox(height: 12),

                            // Label: Password
                            const Text(
                              'Password',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),

                            // Input Box: Password
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _passwordError != null
                                      ? AppColors.stockRed
                                      : AppColors.borderSubtitle,
                                  width: 1.2,
                                ),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    height: 48,
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.center,
                                      children: [
                                        const Padding(
                                          padding: EdgeInsets.symmetric(horizontal: 14.0),
                                          child: Icon(
                                            Icons.lock_outline_rounded,
                                            color: AppColors.textHint,
                                            size: 20,
                                          ),
                                        ),
                                        Expanded(
                                          child: TextField(
                                            controller: _passwordController,
                                            obscureText: _obscurePassword,
                                            textAlignVertical: TextAlignVertical.center,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.textPrimary,
                                            ),
                                            decoration: const InputDecoration(
                                              isDense: true,
                                              border: InputBorder.none,
                                              enabledBorder: InputBorder.none,
                                              focusedBorder: InputBorder.none,
                                              contentPadding: EdgeInsets.symmetric(vertical: 11),
                                              hintText: 'Enter your password',
                                              hintStyle: TextStyle(
                                                color: AppColors.textHint,
                                                fontSize: 14,
                                              ),
                                              filled: false,
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          icon: Icon(
                                            _obscurePassword
                                                ? Icons.visibility_off_outlined
                                                : Icons.visibility_outlined,
                                            color: AppColors.textHint,
                                            size: 20,
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              _obscurePassword = !_obscurePassword;
                                            });
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (_passwordError != null)
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.only(left: 14, right: 14, bottom: 8),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.error_outline_rounded, size: 13, color: AppColors.stockRed),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              _passwordError!,
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: AppColors.stockRed,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Remember Me & Forgot Password Row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                // Remember Me Checkbox
                                Flexible(
                                  child: GestureDetector(
                                    onTap: () => _toggleRememberMe(!_rememberMe),
                                    behavior: HitTestBehavior.opaque,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: Checkbox(
                                            value: _rememberMe,
                                            activeColor: AppColors.primaryBlue,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            side: const BorderSide(
                                              color: AppColors.checkboxBorder,
                                              width: 1.5,
                                            ),
                                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                            visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
                                            onChanged: (val) => _toggleRememberMe(val ?? false),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        const Flexible(
                                          child: Text(
                                            'Remember Me',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.primaryBlue,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),

                                // Forgot Password Link
                                GestureDetector(
                                  onTap: _showForgotPasswordSheet,
                                  child: const Text(
                                    'Forgot Password?',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primaryBlue,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const Spacer(flex: 2),
                            const SizedBox(height: 8),

                            // Primary Sign In Button with Arrow
                            PrimaryPillButton(
                              text: 'Sign In',
                              height: 52.0,
                              isLoading: _isLoading,
                              onPressed: _onSignIn,
                            ),

                            if (_isBiometricAvailable) ...[
                              const SizedBox(height: 12),

                              // OR Divider
                              Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      height: 1,
                                      color: AppColors.borderCard,
                                    ),
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 14.0),
                                    child: Text(
                                      'OR',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textMuted,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Container(
                                      height: 1,
                                      color: AppColors.borderCard,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),

                              // Sign in with Biometrics Button with Balanced Alignment
                              SizedBox(
                                height: 52,
                                child: OutlinedButton(
                                  onPressed: _handleBiometricSignIn,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.navyText,
                                    side: const BorderSide(color: AppColors.borderSubtitle, width: 1.2),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(26),
                                    ),
                                    backgroundColor: Colors.white,
                                    padding: EdgeInsets.zero,
                                    elevation: 0,
                                  ),
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: const [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.fingerprint,
                                            color: AppColors.blueVibrant,
                                            size: 22,
                                          ),
                                          SizedBox(width: 10),
                                          Text(
                                            'Sign in with Biometrics',
                                            style: TextStyle(
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.navyText,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Positioned(
                                        right: 18,
                                        child: Icon(
                                          Icons.chevron_right,
                                          color: AppColors.textSecondary,
                                          size: 20,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],

                            const Spacer(flex: 1),
                            const SizedBox(height: 8),

                            // Don't have an account? Create an account / Contact administrator
                            Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                const Text(
                                  "Don't have an account? ",
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => const RegistrationFlowScreen(),
                                      ),
                                    );
                                  },
                                  child: const Text(
                                    'Create Account',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primaryBlue,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // Footer Text
                            const FooterText(padding: EdgeInsets.symmetric(vertical: 2.0)),
                            const SizedBox(height: 4),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
