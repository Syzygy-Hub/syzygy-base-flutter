import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:syzygy_foundation_flutter/syzygy_foundation_flutter.dart';
import 'package:syzygy_services_flutter/syzygy_services_flutter.dart';

/// The one auth state that drives navigation. Notifies when [isSignedIn]
/// changes, whether from login, logout or a rejected token refresh.
class AuthSession extends ChangeNotifier {
  AuthSession(this._provider) {
    _signedIn = _provider.state is! Unauthenticated;
    _subscription = _provider.stateStream.listen(_onState);
  }

  final TokenAuthProvider _provider;
  late final StreamSubscription<AuthState> _subscription;
  late bool _signedIn;

  bool get isSignedIn => _signedIn;

  /// Restores the saved session. An expired token is refreshed without
  /// delaying startup; a rejected refresh signs out.
  Future<void> restore() async {
    await _provider.restore();
    final state = _provider.state;
    if (state is AuthExpired) {
      if (state.token.refreshToken == null) {
        _provider.signOut();
      } else {
        // Offline or a server error keeps the session for a later attempt.
        unawaited(_provider.refreshToken());
      }
    }
    _onState(_provider.state);
  }

  void _onState(AuthState state) {
    final signedIn = state is! Unauthenticated;
    if (signedIn == _signedIn) return;
    _signedIn = signedIn;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
