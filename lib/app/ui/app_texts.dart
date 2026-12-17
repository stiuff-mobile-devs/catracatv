/// Textos das telas, reunidos para facilitar uma tradução futura.
abstract final class AppTexts {
  // Geral
  static const appName = 'CatracaTV';
  static const universityRestaurant = 'Restaurante Universitário';
  static const rotateScreen = 'Girar tela';
  static const tryAgain = 'Tentar de novo';
  static const cancel = 'Cancelar';
  static const back = 'Voltar';

  // Login
  static const loginTitle = 'Entrar na CatracaTV';
  static const loginStepScan = '1. Aponte a câmera do celular para o QR code';
  static const loginStepCode = '2. Digite este código:';
  static const loginStepAccount = '3. Entre com sua conta @id.uff.br';
  static const loginNoCode = '----';
  static const loginQrLabel = 'QR code para entrar pelo celular';
  static const loginGeneratingCode = 'Gerando código…';
  static const loginWaitingApproval = 'Aguardando aprovação no celular…';
  static const loginCheckingAccess = 'Conferindo acesso…';
  static const loginCodeExpired = 'O código venceu';
  static const loginOffline = 'Sem conexão com a internet';
  static const loginNotAllowed = 'Esta conta não tem acesso à catraca';
  static const loginDeniedOnPhone = 'O login foi recusado no celular';
  static const loginRejected = 'Não foi possível entrar';
  static const loginVerificationUnavailable =
      'Não foi possível conferir o acesso';
  static const loginManualUnavailable =
      'Login manual não concluído. Use o QR code';
  static const loginMisconfigured = 'Configuração incompleta neste aparelho';
  static const backToQrCode = 'Voltar ao QR code';
  static const generateNewCode = 'Gerar novo código';
  static const signInManually = 'Entrar manualmente';

  static String loginOrOpen(String url) => 'ou abra $url';

  // Home
  static const chooseRestaurant = 'Escolha o restaurante';
  static const refresh = 'Atualizar';
  static const refreshing = 'Atualizando…';
  static const checkingSctm = 'Conferindo o SCTM…';
  static const sctmActive = 'SCTM ativo';
  static const contingency = 'Contingência';
  static const usingSavedRestaurants =
      'O SCTM não enviou os restaurantes. Mostrando os salvos no aparelho.';
  static const countingPendingMeals = 'Contando as refeições pendentes…';
  static const allMealsRegistered = 'Todas as refeições estão registradas';
  static const pendingMealsUnavailable =
      'Não foi possível contar as refeições pendentes';
  static const signOut = 'Sair';
  static const signOutQuestion =
      'Para entrar de novo, a TV precisa de internet.';
  static const confirmSignOut = 'Sair mesmo assim';
  static const sessionNeedsNewLogin =
      'A conta Google foi desconectada. Com internet, saia e entre de novo.';

  static String greeting(String name) => 'Olá, $name';

  static String pendingMeals(int count) => count == 1
      ? '1 refeição pendente de registro'
      : '$count refeições pendentes de registro';

  static String signOutKeepsPending(int count) => count == 1
      ? 'A refeição pendente continua guardada neste aparelho.'
      : 'As $count refeições pendentes continuam guardadas neste aparelho.';

  static String sessionExpiring(int days) => switch (days) {
    <= 0 => 'Conecte a TV à internet hoje, ou será preciso entrar de novo.',
    1 => 'Conecte a TV à internet em até 1 dia.',
    _ => 'Conecte a TV à internet em até $days dias.',
  };

  // Catraca
  static const turnstileUnderConstruction = 'Catraca em construção';
}
