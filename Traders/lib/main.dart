import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/sign_in_screen.dart';
import 'screens/otp_screen.dart';
import 'screens/registration/registration_flow_screen.dart';
import 'screens/verification_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/main_navigation_shell.dart';
import 'screens/kyc_screen.dart';
import 'screens/kyc_flow_screen.dart';

import 'core/api_config.dart';
import 'core/auth_service.dart';
import 'core/env_config.dart';
import 'services/api_client.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load .env variables, API configuration, network client tokens, and auth session
  await EnvConfig.init();
  await ApiConfig.init();
  await ApiClient.instance.init();
  await AuthService.instance.init();
  
  // Set status bar styling
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  runApp(const AtirathApp());
}

class AtirathApp extends StatelessWidget {
  const AtirathApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Atirath Group - Internal Share Trading Platform',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      builder: (context, child) {
        if (child == null) return const SizedBox.shrink();
        final mediaQuery = MediaQuery.of(context);
        final bottomInset = mediaQuery.padding.bottom;
        final bottomGap = bottomInset > 0 ? bottomInset + 8.0 : 0.0;
        if (bottomGap == 0.0) return child;
        return ColoredBox(
          color: Colors.white,
          child: Padding(
            padding: EdgeInsets.only(bottom: bottomGap),
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: true,
              child: child,
            ),
          ),
        );
      },
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/welcome': (context) => const OnboardingScreen(),
        '/onboarding': (context) => const OnboardingScreen(),
        '/signin': (context) => const SignInScreen(),
        '/login': (context) => const SignInScreen(),
        '/forgot-password': (context) => const ForgotPasswordScreen(),
        '/reset-password': (context) => const ForgotPasswordScreen(initialStep: 3),
        '/register': (context) => const RegistrationFlowScreen(),
        '/otp': (context) => const OtpScreen(),
        '/verification': (context) => const VerificationScreen(),
        '/dashboard': (context) => const MainNavigationShell(initialIndex: 0),
        '/market': (context) => const MainNavigationShell(initialIndex: 1),
        '/trade': (context) => const MainNavigationShell(initialIndex: 2),
        '/portfolio': (context) => const MainNavigationShell(initialIndex: 3),
        '/profile': (context) => const MainNavigationShell(initialIndex: 4),
        '/kyc': (context) => const KycFlowScreen(),
        '/kyc_status': (context) => const KycScreen(),
        '/kyc_flow': (context) => const KycFlowScreen(),
      },
    );
  }
}
