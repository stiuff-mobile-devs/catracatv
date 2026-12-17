enum LoginFailure {
  /// Trocada por outra tentativa ou encerrada com a tela.
  cancelled,
  codeExpired,
  deniedOnPhone,
  offline,
  rejected,
  notAllowed,
  verificationUnavailable,
  manualUnavailable,
  misconfigured,
}

class LoginException implements Exception {
  const LoginException(this.failure);

  final LoginFailure failure;
}
