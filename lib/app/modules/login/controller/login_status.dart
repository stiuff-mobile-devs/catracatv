/// Situação do login mostrada na tela.
enum LoginStatus {
  generatingCode,
  waitingApproval,
  codeExpired,
  offline,
  notAllowed;

  /// Se a pessoa precisa agir para tentar de novo.
  bool get canRetry => switch (this) {
    codeExpired || offline || notAllowed => true,
    generatingCode || waitingApproval => false,
  };
}
