import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:syzygy_foundation_flutter/syzygy_foundation_flutter.dart';
import 'package:syzygy_services_flutter/syzygy_services_flutter.dart';

/// A fake server for the debug demo login, so it runs through the same session
/// and storage code as a real one. Refuses to work outside debug builds.
class DemoTransport implements HttpTransport {
  static const baseUrl = 'https://demo.invalid';
  static const email = 'demo@syzygy.dev';
  static const password = 'demo1234';

  @override
  Future<NetworkResponse> send(
    NetworkRequest request,
    Future<void> abort,
  ) async {
    if (!kDebugMode) throw StateError('Demo login is for debug builds only.');
    final path = Uri.parse(request.url).path;
    if (path == '/auth/logout') return _json(200, const {});
    final body = utf8.decode(request.body ?? Uint8List(0));
    if (path == '/auth/login') {
      final json = jsonDecode(body) as Map<String, dynamic>;
      return json['email'] == email && json['password'] == password
          ? _tokens()
          : _json(401, const {});
    }
    if (path == '/auth/refresh') {
      return Uri.splitQueryString(body)['refresh_token'] == 'demo-refresh'
          ? _tokens()
          : _json(401, const {});
    }
    return _json(404, const {});
  }

  static NetworkResponse _tokens() => _json(200, const {
    'access_token': 'demo-access',
    'refresh_token': 'demo-refresh',
    'expires_in': 3600,
  });

  static NetworkResponse _json(int status, Map<String, Object> body) =>
      NetworkResponse(
        statusCode: status,
        data: Uint8List.fromList(utf8.encode(jsonEncode(body))),
        headers: const {'content-type': 'application/json'},
      );

  @override
  void close() {}
}
