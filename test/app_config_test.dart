import 'package:flutter_test/flutter_test.dart';
import 'package:syzygy_base/config/app_config.dart';

void main() {
  test('trims spaces and trailing slashes from the base URL', () {
    expect(
      AppConfig(apiBaseUrl: ' https://api.example.com// ').apiBaseUrl,
      'https://api.example.com',
    );
  });

  test('accepts https, and http only in debug builds', () {
    bool usable(String url, {bool debug = true}) =>
        AppConfig(apiBaseUrl: url, debugBuild: debug).hasUsableBaseUrl;

    expect(usable('https://api.example.com', debug: false), isTrue);
    expect(usable('http://localhost:8080'), isTrue);
    expect(usable('http://localhost:8080', debug: false), isFalse);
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
}
