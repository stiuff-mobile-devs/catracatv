import 'dart:convert';

import 'package:catracatv/app/config/env_config.dart';
import 'package:catracatv/app/data/network/network_guard.dart';
import 'package:http/http.dart' as http;

/// Login do Google para TVs: a pessoa aprova no celular.
/// https://developers.google.com/identity/protocols/oauth2/limited-input-device
class DeviceLoginProvider {
  DeviceLoginProvider(this._client);

  static final _codeUri = Uri.https('oauth2.googleapis.com', '/device/code');
  static final _tokenUri = Uri.https('oauth2.googleapis.com', '/token');

  final http.Client _client;

  Future<Map<String, dynamic>> requestCode() => _post(_codeUri, {
    'client_id': Secrets.tvClientId,
    'scope': 'email profile',
  });

  Future<Map<String, dynamic>> requestToken(String deviceCode) =>
      _post(_tokenUri, {
        'client_id': Secrets.tvClientId,
        'client_secret': Secrets.tvClientSecret,
        'device_code': deviceCode,
        'grant_type': 'urn:ietf:params:oauth:grant-type:device_code',
      });

  /// O Google responde em JSON também nos erros, com o motivo em `error`.
  Future<Map<String, dynamic>> _post(Uri uri, Map<String, String> body) async {
    final response = await guardNetwork(() => _client.post(uri, body: body));
    try {
      return json.decode(response.body) as Map<String, dynamic>;
    } catch (_) {
      // Resposta que não é do Google, como a de uma rede com página de acesso.
      throw const NetworkException();
    }
  }
}
