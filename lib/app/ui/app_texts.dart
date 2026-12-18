/// Textos das telas, reunidos para facilitar uma tradução futura.
abstract final class AppTexts {
  // Geral
  static const appName = 'CatracaTV';
  static const universityRestaurant = 'Restaurante Universitário';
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
  static const settings = 'Configurações';
  static const signOut = 'Sair';
  static const signOutQuestion =
      'Para entrar de novo, a TV precisa de internet.';
  static const confirmSignOut = 'Sair mesmo assim';
  static const sessionNeedsNewLogin =
      'Sua conta foi desconectada. Entre de novo em Configurações.';
  static const sessionOk = 'Tudo certo com a sua conta';
  static const renewingSession = 'Renovando seu acesso…';
  static const renewalPending =
      'Seu acesso será renovado quando a internet voltar.';
  static const signInAgainMessage =
      'Sua conta foi desconectada. Entre de novo para continuar.';
  static const signInAgain = 'Entrar de novo';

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

  // Configurações
  static const screenOrientation = 'Orientação da tela';
  static const portrait = 'Vertical';
  static const portraitReversed = 'Vertical invertida';
  static const landscape = 'Horizontal';
  static const deviceStatus = 'Situação do aparelho';
  static const checkingInternet = 'Conferindo a internet…';
  static const internetConnected = 'Internet conectada';
  static const noInternet = 'Sem internet';
  static const sctmNotResponding = 'Contingência: o SCTM não respondeu';
  static const sctmWithoutRestaurants =
      'Contingência: SCTM no ar, mas sem os restaurantes';
  static const clockOk = 'hora certa';
  static const clockUnknown = 'não foi possível conferir a hora';
  static const clockWrongTime =
      'A hora da TV está errada. Ajuste na própria TV.';
  static const clockWrongTimeZone =
      'O fuso horário está errado. Ajuste na própria TV.';
  static const behavior = 'Funcionamento';
  static const checkNow = 'Conferir agora';
  static const operator = 'Operador';
  static const tvBaseRight = 'Base à direita';
  static const tvBaseLeft = 'Base à esquerda';
  static const tvBaseBottom = 'Base embaixo';

  static String opensDirectly(bool value) =>
      'Ligar direto na catraca: ${value ? 'sim' : 'não'}';

  static String keepsAwake(bool value) =>
      'Tela sempre ligada: ${value ? 'sim' : 'não'}';

  static String version(String version) => 'Versão $version';

  // Catraca
  static const refreshMenu = 'Atualizar cardápio';
  static const refreshingMenu = 'Atualizando…';

  // Cardápio (os mesmos rótulos do UFF Mobile Plus)
  static const loadingMenu = 'Buscando o cardápio…';
  static const menuUnavailable = 'Cardápio indisponível';
  static const mainDish = 'Prato Principal';
  static const garnish = 'Guarnição';
  static const sideDish = 'Acompanhamento';
  static const salad1 = 'Salada 1';
  static const salad2 = 'Salada 2';
  static const dessert = 'Sobremesa';
  static const notes = 'Observações';
  static const menuSubjectToChange = 'Cardápio sujeito a alterações.';
  static const today = 'Hoje';
  static const tomorrow = 'Amanhã';
  static const latestPublishedMenu = 'Último cardápio publicado';
  static const weekdays = [
    'Segunda-feira',
    'Terça-feira',
    'Quarta-feira',
    'Quinta-feira',
    'Sexta-feira',
    'Sábado',
    'Domingo',
  ];

  static String menuTitle({required bool lunch}) =>
      'Cardápio do ${lunch ? 'almoço' : 'jantar'}';
}
