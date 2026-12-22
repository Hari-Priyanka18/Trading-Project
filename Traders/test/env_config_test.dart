import 'package:flutter_test/flutter_test.dart';
import 'package:traders/core/api_config.dart';
import 'package:traders/core/env_config.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('EnvConfig Tests', () {
    test('parses comments, quotes, export prefix, and key-value pairs cleanly', () {
      const sample = '''
# Comment line
   
API_BASE_URL="http://192.168.1.50:8080/"
export API_TIMEOUT_SECONDS='30'
DEFAULT_TEST_OTP=654321
''';

      final parsed = EnvConfig.parse(sample);
      expect(parsed['API_BASE_URL'], equals('http://192.168.1.50:8080/'));
      expect(parsed['API_TIMEOUT_SECONDS'], equals('30'));
      expect(parsed['DEFAULT_TEST_OTP'], equals('654321'));
    });

    test('normalizes trailing slashes and optional /api/v1 suffix', () {
      expect(
        EnvConfig.normalizeBaseUrl('https://example.com/api/v1/'),
        equals('https://example.com'),
      );
      expect(
        EnvConfig.normalizeBaseUrl('http://192.168.29.106:8080/'),
        equals('http://192.168.29.106:8080'),
      );
    });

    test('loads bundled .env asset and wires ApiConfig', () async {
      await EnvConfig.init();
      expect(EnvConfig.isInitialized, isTrue);
      expect(EnvConfig.apiBaseUrl, isNotEmpty);
      expect(EnvConfig.apiTimeoutSeconds, equals(15));
      expect(EnvConfig.defaultTestOtp, equals('123456'));
      expect(ApiConfig.defaultBaseUrl, equals(EnvConfig.apiBaseUrl));
    });
  });
}

