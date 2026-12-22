import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

/// Loads environment variables from the bundled `.env` asset and allows
/// optional compile-time overrides via `--dart-define`.
class EnvConfig {
  EnvConfig._();

  static const String _dartDefineBaseUrl =
      String.fromEnvironment('API_BASE_URL');
  static const int _dartDefineTimeoutSeconds =
      int.fromEnvironment('API_TIMEOUT_SECONDS', defaultValue: 0);
  static const String _dartDefineDefaultTestOtp =
      String.fromEnvironment('DEFAULT_TEST_OTP');

  static final Map<String, String> _values = {};
  static bool _initialized = false;

  static bool get isInitialized => _initialized;

  /// Loads variables from `.env` asset once at app startup.
  static Future<void> init({String assetPath = '.env'}) async {
    try {
      final raw = await rootBundle.loadString(assetPath);
      _values
        ..clear()
        ..addAll(parse(raw));
    } catch (e) {
      debugPrint('[EnvConfig] Could not load $assetPath, using defaults: $e');
    } finally {
      _initialized = true;
    }
  }

  /// Parses `.env` file contents into key-value pairs.
  @visibleForTesting
  static Map<String, String> parse(String content) {
    final result = <String, String>{};
    for (final rawLine in content.split(RegExp(r'\r?\n'))) {
      var line = rawLine.trim();
      if (line.isEmpty || line.startsWith('#')) continue;
      if (line.startsWith('export ')) {
        line = line.substring(7).trim();
      }
      final sepIdx = line.indexOf('=');
      if (sepIdx <= 0) continue;

      final key = line.substring(0, sepIdx).trim();
      var value = line.substring(sepIdx + 1).trim();

      if ((value.startsWith('"') && value.endsWith('"') && value.length >= 2) ||
          (value.startsWith("'") && value.endsWith("'") && value.length >= 2)) {
        value = value.substring(1, value.length - 1);
      }

      if (key.isNotEmpty) {
        result[key] = value;
      }
    }
    return result;
  }

  /// Returns a variable from `.env`, or [defaultValue] if missing/blank.
  static String get(String key, {String defaultValue = ''}) {
    final val = _values[key]?.trim();
    if (val != null && val.isNotEmpty) return val;
    return defaultValue;
  }

  /// Platform fallback base URL when neither `.env` nor `--dart-define` sets one.
  static String get _platformFallbackBaseUrl {
    if (kIsWeb) {
      return 'http://localhost:8080';
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'http://192.168.0.121:8080';
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        return 'http://localhost:8080';
      default:
        return 'http://localhost:8080';
    }
  }

  /// Normalized API host URL without trailing `/` or `/api/v1`.
  static String get apiBaseUrl {
    final raw = _dartDefineBaseUrl.trim().isNotEmpty
        ? _dartDefineBaseUrl.trim()
        : get('API_BASE_URL', defaultValue: _platformFallbackBaseUrl);
    return normalizeBaseUrl(raw);
  }

  @visibleForTesting
  static String normalizeBaseUrl(String rawUrl) {
    var clean = rawUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (clean.endsWith('/api/v1')) {
      clean = clean.substring(0, clean.length - '/api/v1'.length);
    }
    return clean;
  }

  static int get apiTimeoutSeconds {
    if (_dartDefineTimeoutSeconds > 0) return _dartDefineTimeoutSeconds;
    final parsed = int.tryParse(get('API_TIMEOUT_SECONDS'));
    return (parsed != null && parsed > 0) ? parsed : 15;
  }

  static Duration get apiTimeout => Duration(seconds: apiTimeoutSeconds);

  static String get defaultTestOtp => _dartDefineDefaultTestOtp.trim().isNotEmpty
      ? _dartDefineDefaultTestOtp.trim()
      : get('DEFAULT_TEST_OTP', defaultValue: '123456');
}

