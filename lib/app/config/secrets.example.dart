/// Modelo de `lib/app/config/secrets.dart`, que fica fora do git. Copie este
/// arquivo para lá e preencha a cópia. Nunca escreva um valor aqui.
abstract final class Secrets {
  // Firebase do login e do SCTM
  static const uffMobilePlusApiKey = '';
  static const uffMobilePlusAppId = '';
  static const uffMobilePlusSenderId = '';
  static const uffMobilePlusProjectId = '';

  // Firebase do registro das refeições
  static const catracaApiKey = '';
  static const catracaAppId = '';
  static const catracaSenderId = '';
  static const catracaProjectId = '';

  // Login por QR code (cliente OAuth do tipo TV)
  static const tvClientId = '';
  static const tvClientSecret = '';

  // Login pela conta da TV
  static const googleServerClientId = '';

  // Consulta dos grupos, para saber quem é operador
  static const gdiGroupsGoogleHost = '';
  static const gdiGroupsGooglePath = '';
  static const catracaOperatorsGroupEmail = '';

  // SCTM
  static const sctmAreasHost = '';
  static const sctmAreasPath = '';
  static const sctmStatusHost = '';
  static const sctmStatusPath = '';

  // Firebase do cardápio (o mesmo do UFF Mobile Plus). Sem ele, a TV
  // funciona sem mostrar o cardápio.
  static const cardapioApiKey = '';
  static const cardapioAppId = '';
  static const cardapioSenderId = '';
  static const cardapioProjectId = '';
}
