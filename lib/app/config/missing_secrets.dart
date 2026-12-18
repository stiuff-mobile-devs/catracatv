import 'package:catracatv/app/config/secrets.dart';

/// Nomes dos valores vazios em `secrets.dart`. Só os nomes: podem aparecer no
/// terminal.
List<String> get missingSecrets => [
  for (final MapEntry(:key, :value) in const {
    'uffMobilePlusApiKey': Secrets.uffMobilePlusApiKey,
    'uffMobilePlusAppId': Secrets.uffMobilePlusAppId,
    'uffMobilePlusSenderId': Secrets.uffMobilePlusSenderId,
    'uffMobilePlusProjectId': Secrets.uffMobilePlusProjectId,
    'catracaApiKey': Secrets.catracaApiKey,
    'catracaAppId': Secrets.catracaAppId,
    'catracaSenderId': Secrets.catracaSenderId,
    'catracaProjectId': Secrets.catracaProjectId,
    'tvClientId': Secrets.tvClientId,
    'tvClientSecret': Secrets.tvClientSecret,
    'googleServerClientId': Secrets.googleServerClientId,
    'gdiGroupsGoogleHost': Secrets.gdiGroupsGoogleHost,
    'gdiGroupsGooglePath': Secrets.gdiGroupsGooglePath,
    'catracaOperatorsGroupEmail': Secrets.catracaOperatorsGroupEmail,
    'sctmAreasHost': Secrets.sctmAreasHost,
    'sctmAreasPath': Secrets.sctmAreasPath,
    'sctmStatusHost': Secrets.sctmStatusHost,
    'sctmStatusPath': Secrets.sctmStatusPath,
  }.entries)
    if (value.isEmpty) key,
];

/// Nomes dos valores vazios do cardápio. Não impedem o login: sem eles, a TV
/// só não mostra o cardápio.
List<String> get missingMenuSecrets => [
  for (final MapEntry(:key, :value) in const {
    'cardapioApiKey': Secrets.cardapioApiKey,
    'cardapioAppId': Secrets.cardapioAppId,
    'cardapioSenderId': Secrets.cardapioSenderId,
    'cardapioProjectId': Secrets.cardapioProjectId,
  }.entries)
    if (value.isEmpty) key,
];
