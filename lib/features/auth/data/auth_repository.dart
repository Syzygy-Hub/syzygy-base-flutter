import 'dart:convert';
import 'dart:typed_data';

import 'package:syzygy_foundation_flutter/syzygy_foundation_flutter.dart';
import 'package:syzygy_services_flutter/syzygy_services_flutter.dart';

import '../../../config/app_config.dart';
import '../domain/auth_repository.dart';

/// [AuthRepository] over the app's REST API; tokens are kept by
/// [TokenAuthProvider].
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AppConfig config,
    required String baseUrl,
    required NetworkClientProtocol client,
    required TokenAuthProvider authProvider,
  }) : _config = config,
       _baseUrl = baseUrl,
       _client = client,
       _authProvider = authProvider;

  final AppConfig _config;
  final String _baseUrl;
  final NetworkClientProtocol _client;
  final TokenAuthProvider _authProvider;

  bool get _configured => _config.isDemo || _config.hasUsableBaseUrl;

  @override
  Future<void> login({required String email, required String password}) async {
    if (!_configured) {
      throw const AuthFailure(AuthFailureReason.notConfigured);
    }
    final AuthToken token;
    try {
      final response = await _client.execute(
        _post('/auth/login', {'email': email, 'password': password}),
      );
      token = _parseToken(response.data);
    } on HttpNetworkError catch (e) {
      throw AuthFailure(switch (e.statusCode) {
        400 || 401 || 403 => AuthFailureReason.wrongCredentials,
        null
            when e.code == SyzygyErrorCode.networkUnavailable ||
                e.code == SyzygyErrorCode.timeout =>
          AuthFailureReason.offline,
        _ => AuthFailureReason.server,
      });
    } catch (_) {
      // Unreadable response or malformed URL.
      throw const AuthFailure(AuthFailureReason.server);
    }
    _authProvider.authenticate(token);
    await _authProvider.flush();
  }

  @override
  Future<void> logout() async {
    final token = _authProvider.state.token;
    _authProvider.signOut();
    await _authProvider.flush();
    if (token == null || !_configured) return;
    try {
      await _client.execute(
        _post('/auth/logout', {
          'refresh_token': ?token.refreshToken,
        }, accessToken: token.accessToken),
      );
    } catch (_) {
      // The local session is already gone; the server call is best effort.
    }
  }

  NetworkRequest _post(
    String path,
    Map<String, String> body, {
    String? accessToken,
  }) => NetworkRequest(
    url: '$_baseUrl$path',
    method: NetworkMethod.post,
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (accessToken != null) 'Authorization': 'Bearer $accessToken',
    },
    body: Uint8List.fromList(utf8.encode(jsonEncode(body))),
    timeoutSeconds: 15,
  );

  static AuthToken _parseToken(List<int> data) {
    final json = jsonDecode(utf8.decode(data)) as Map<String, dynamic>;
    final access = json['access_token'] as String;
    if (access.isEmpty) throw const FormatException('Empty access_token');
    final expiresIn = json['expires_in'] as num?;
    return AuthToken(
      accessToken: access,
      refreshToken: json['refresh_token'] as String?,
      expiresAt: expiresIn == null
          ? null
          : SyzygyTimestamp(
              DateTime.now().millisecondsSinceEpoch +
                  (expiresIn * 1000).round(),
            ),
    );
  }
}
