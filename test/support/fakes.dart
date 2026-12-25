import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:syzygy_foundation_flutter/syzygy_foundation_flutter.dart';
import 'package:syzygy_services_flutter/syzygy_services_flutter.dart';

class FakeSecureStore implements SecureStoreAdapter {
  final values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

/// A server that accepts `user@example.com` / `secret`.
class FakeServer implements HttpTransport {
  final requests = <NetworkRequest>[];
  bool offline = false;
  int? failWith;
  int refreshStatus = 200;
  int expiresIn = 3600;

  String get paths => requests.map((r) => Uri.parse(r.url).path).join(' ');

  @override
  Future<NetworkResponse> send(
    NetworkRequest request,
    Future<void> abort,
  ) async {
    requests.add(request);
    if (offline) throw const SocketException('offline');
    final failure = failWith;
    if (failure != null) return _json(failure, {});
    final path = Uri.parse(request.url).path;
    final body = utf8.decode(request.body ?? Uint8List(0));
    if (path == '/auth/login') {
      final json = jsonDecode(body) as Map<String, dynamic>;
      return json['email'] == 'user@example.com' && json['password'] == 'secret'
          ? _tokens()
          : _json(401, {});
    }
    if (path == '/auth/refresh') {
      return refreshStatus == 200 ? _tokens() : _json(refreshStatus, {});
    }
    return _json(200, {});
  }

  NetworkResponse _tokens() => _json(200, {
    'access_token': 'access',
    'refresh_token': 'refresh',
    'expires_in': expiresIn,
  });

  static NetworkResponse _json(int status, Map<String, Object> body) =>
      NetworkResponse(
        statusCode: status,
        data: Uint8List.fromList(utf8.encode(jsonEncode(body))),
        headers: const {},
      );

  @override
  void close() {}
}
