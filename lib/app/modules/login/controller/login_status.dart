/// Situação do login mostrada na tela.
enum LoginStatus {
  generatingCode,
  waitingApproval,
  checkingAccess,
  codeExpired,
  deniedOnPhone,
  offline,
  rejected,
  notAllowed,
  verificationUnavailable,
  manualUnavailable,
  misconfigured;

  /// O app está trabalhando; não há nada para a pessoa fazer.
  bool get isBusy => this == generatingCode || this == checkingAccess;

  /// Se a pessoa precisa agir para tentar de novo.
  bool get canRetry =>
      !isBusy && this != waitingApproval && this != misconfigured;
}
