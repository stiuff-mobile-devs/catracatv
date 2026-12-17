/// Chaves e endereços do app. Os valores vêm de `dart_defines.json`, que fica
/// fora do git, por `--dart-define-from-file`. Nunca escreva um valor aqui.
abstract final class Secrets {
  // Firebase do login e do SCTM
  static const uffMobilePlusApiKey = String.fromEnvironment(
    'UFFMOBILEPLUS_API_KEY',
  );
  static const uffMobilePlusAppId = String.fromEnvironment(
    'UFFMOBILEPLUS_APP_ID',
  );
  static const uffMobilePlusSenderId = String.fromEnvironment(
    'UFFMOBILEPLUS_SENDER_ID',
  );
  static const uffMobilePlusProjectId = String.fromEnvironment(
    'UFFMOBILEPLUS_PROJECT_ID',
  );

  // Firebase do registro das refeições
  static const catracaApiKey = String.fromEnvironment('CATRACA_API_KEY');
  static const catracaAppId = String.fromEnvironment('CATRACA_APP_ID');
  static const catracaSenderId = String.fromEnvironment('CATRACA_SENDER_ID');
  static const catracaProjectId = String.fromEnvironment('CATRACA_PROJECT_ID');

  // Login por QR code (cliente OAuth do tipo TV)
  static const tvClientId = String.fromEnvironment('TV_CLIENT_ID');
  static const tvClientSecret = String.fromEnvironment('TV_CLIENT_SECRET');

  // Login pela conta da TV
  static const googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );

  // Consulta dos grupos, para saber quem é operador
  static const gdiGroupsGoogleHost = String.fromEnvironment(
    'GDI_GROUPS_GOOGLE_HOST',
  );
  static const gdiGroupsGooglePath = String.fromEnvironment(
    'GDI_GROUPS_GOOGLE_PATH',
  );
  static const catracaOperatorsGroupEmail = String.fromEnvironment(
    'CATRACA_OPERATORS_GROUP_EMAIL',
  );

  /// Nomes dos valores que faltam. Só os nomes: podem aparecer no terminal.
  static List<String> get missing => [
    for (final MapEntry(:key, :value) in const {
      'UFFMOBILEPLUS_API_KEY': uffMobilePlusApiKey,
      'UFFMOBILEPLUS_APP_ID': uffMobilePlusAppId,
      'UFFMOBILEPLUS_SENDER_ID': uffMobilePlusSenderId,
      'UFFMOBILEPLUS_PROJECT_ID': uffMobilePlusProjectId,
      'CATRACA_API_KEY': catracaApiKey,
      'CATRACA_APP_ID': catracaAppId,
      'CATRACA_SENDER_ID': catracaSenderId,
      'CATRACA_PROJECT_ID': catracaProjectId,
      'TV_CLIENT_ID': tvClientId,
      'TV_CLIENT_SECRET': tvClientSecret,
      'GOOGLE_SERVER_CLIENT_ID': googleServerClientId,
      'GDI_GROUPS_GOOGLE_HOST': gdiGroupsGoogleHost,
      'GDI_GROUPS_GOOGLE_PATH': gdiGroupsGooglePath,
      'CATRACA_OPERATORS_GROUP_EMAIL': catracaOperatorsGroupEmail,
    }.entries)
      if (value.isEmpty) key,
  ];
}
