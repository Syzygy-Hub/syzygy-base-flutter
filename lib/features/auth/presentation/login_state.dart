/// States emitted by `LoginCubit`. Success needs no state: the session change
/// moves the app to the home screen.
sealed class LoginState {
  const LoginState();
}

final class LoginIdle extends LoginState {
  const LoginIdle();
}

final class LoginLoading extends LoginState {
  const LoginLoading();
}

final class LoginFailure extends LoginState {
  const LoginFailure(this.message);

  final String message;
}
