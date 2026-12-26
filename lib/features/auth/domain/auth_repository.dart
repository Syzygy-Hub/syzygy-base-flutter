/// Why a login did not succeed.
enum AuthFailureReason { wrongCredentials, offline, server, notConfigured }

class AuthFailure implements Exception {
  const AuthFailure(this.reason);

  final AuthFailureReason reason;

  /// Text shown to the user.
  String get message => switch (reason) {
    AuthFailureReason.wrongCredentials => 'Wrong email or password.',
    AuthFailureReason.offline =>
      'You appear to be offline. Check your connection and try again.',
    AuthFailureReason.server => 'The server had a problem. Try again later.',
    AuthFailureReason.notConfigured => 'API base URL not configured',
  };

  @override
  String toString() => 'AuthFailure(${reason.name})';
}

abstract interface class AuthRepository {
  /// Signs in and stores the session. Throws [AuthFailure].
  Future<void> login({required String email, required String password});

  /// Signs out locally, then tells the server (best effort). Never throws.
  Future<void> logout();
}
