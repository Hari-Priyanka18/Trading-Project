import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

enum BiometricStatus {
  available,
  notSupported,
  notEnrolled,
  error,
}

class BiometricAuthResult {
  final bool success;
  final String? message;
  final BiometricStatus status;

  const BiometricAuthResult({
    required this.success,
    this.message,
    this.status = BiometricStatus.available,
  });
}

class BiometricService {
  static final BiometricService instance = BiometricService._internal();
  final LocalAuthentication _localAuth = LocalAuthentication();

  BiometricService._internal();

  /// Checks if device has biometric hardware AND active enrolled fingerprints/face
  Future<bool> canCheckBiometrics() async {
    try {
      final isSupported = await _localAuth.isDeviceSupported();
      if (!isSupported) return false;
      final canCheck = await _localAuth.canCheckBiometrics;
      if (!canCheck) return false;
      final available = await _localAuth.getAvailableBiometrics();
      return available.isNotEmpty;
    } catch (e) {
      debugPrint('[BiometricService canCheckBiometrics Error] $e');
      return false;
    }
  }

  /// Triggers the real native device biometric prompt (Android BiometricPrompt / iOS Face ID)
  Future<BiometricAuthResult> authenticate({
    String reason = 'Verify your identity to sign in to your Trading account',
  }) async {
    try {
      final isSupported = await _localAuth.isDeviceSupported();
      if (!isSupported) {
        return const BiometricAuthResult(
          success: false,
          status: BiometricStatus.notSupported,
          message: 'Biometric security is not supported on this device.',
        );
      }

      final canCheck = await _localAuth.canCheckBiometrics;
      final available = await _localAuth.getAvailableBiometrics();

      if (!canCheck || available.isEmpty) {
        return const BiometricAuthResult(
          success: false,
          status: BiometricStatus.notEnrolled,
          message: 'No fingerprint or Face ID enrolled on this device. Please set up screen lock / biometric in phone Settings first.',
        );
      }

      final didAuthenticate = await _localAuth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
          useErrorDialogs: true,
        ),
      );

      if (didAuthenticate) {
        return const BiometricAuthResult(success: true);
      } else {
        return const BiometricAuthResult(
          success: false,
          message: 'Biometric verification cancelled or not recognized.',
        );
      }
    } on MissingPluginException catch (e) {
      debugPrint('[BiometricService MissingPluginException] $e');
      return const BiometricAuthResult(
        success: false,
        status: BiometricStatus.error,
        message: 'Please restart the app (flutter run) to compile native biometric support.',
      );
    } on PlatformException catch (e) {
      debugPrint('[BiometricService PlatformException] ${e.code}: ${e.message}');
      if (e.code == 'NotAvailable' || e.code == 'PasscodeNotSet') {
        return const BiometricAuthResult(
          success: false,
          status: BiometricStatus.notEnrolled,
          message: 'Screen lock or biometric is not enabled on this mobile. Please set up a lock in your phone Settings.',
        );
      }
      if (e.code == 'NotEnrolled') {
        return const BiometricAuthResult(
          success: false,
          status: BiometricStatus.notEnrolled,
          message: 'No fingerprint / Face ID registered on this device.',
        );
      }
      return BiometricAuthResult(
        success: false,
        status: BiometricStatus.error,
        message: e.message ?? 'Biometric authentication failed.',
      );
    } catch (e) {
      debugPrint('[BiometricService Auth Error] $e');
      if (e.toString().contains('MissingPluginException') || e.toString().contains('channel')) {
        return const BiometricAuthResult(
          success: false,
          status: BiometricStatus.error,
          message: 'Please stop and restart the app (flutter run) to finish installing biometric hardware drivers.',
        );
      }
      return BiometricAuthResult(
        success: false,
        status: BiometricStatus.error,
        message: 'Authentication error: $e',
      );
    }
  }
}
