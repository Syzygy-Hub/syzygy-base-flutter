import 'package:flutter_test/flutter_test.dart';
import 'package:syzygy_base/config/app_config.dart';

void main() {
  test('trims spaces and trailing slashes from the base URL', () {
    expect(
      AppConfig(apiBaseUrl: ' https://api.example.com// ').apiBaseUrl,
      'https://api.example.com',
    );
  });

  test('accepts https, and http to this device in debug builds', () {
    bool usable(String url, {bool debug = true}) =>
        AppConfig(apiBaseUrl: url, debugBuild: debug).hasUsableBaseUrl;

    expect(usable('https://api.example.com', debug: false), isTrue);
    expect(usable('http://localhost:8080'), isTrue);
    expect(usable('http://127.0.0.1:8080'), isTrue);
    expect(usable('http://localhost:8080', debug: false), isFalse);
    expect(usable('http://127.0.0.1:8080', debug: false), isFalse);
    expect(usable(''), isFalse);
    expect(usable('api.example.com'), isFalse);
  });

  test('only an https URL is secure', () {
    bool secure(String url) => AppConfig(apiBaseUrl: url).hasSecureBaseUrl;

    expect(secure('https://api.example.com'), isTrue);
    expect(secure('HTTPS://api.example.com'), isTrue);
    expect(secure('http://localhost:8080'), isFalse);
    expect(secure(''), isFalse);
  });

  test('refuses http to any other address', () {
    for (final url in [
      'http://api.example.com',
      'http://192.168.1.5:8080',
      'http://10.0.2.2:8080',
      'http://localhost.example.com',
      'http://localhost@example.com',
      'http://127.0.0.1.example.com',
    ]) {
      expect(AppConfig(apiBaseUrl: url).hasUsableBaseUrl, isFalse, reason: url);
    }
  });
}
