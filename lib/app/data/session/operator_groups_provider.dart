import 'dart:convert';

import 'package:catracatv/app/config/env_config.dart';
import 'package:catracatv/app/data/network/network_guard.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// O serviço de grupos respondeu com erro ou num formato inesperado.
class GroupsUnavailableException implements Exception {
  const GroupsUnavailableException();
}

/// Consulta os grupos da pessoa, no mesmo serviço do UFF Mobile Plus.
class OperatorGroupsProvider {
  OperatorGroupsProvider(
    this._client, {
    this.host = Secrets.gdiGroupsGoogleHost,
    this.path = Secrets.gdiGroupsGooglePath,
  });

  final http.Client _client;
  final String host;
  final String path;

  Future<List<Map<String, dynamic>>> fetchGroups({
    required String firebaseToken,
    required String email,
  }) async {
    final response = await guardNetwork(
      () => _client.get(
        Uri.https(host, path, {'email': email}),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $firebaseToken',
        },
      ),
    );
    if (response.statusCode != 200) {
      debugPrint('Serviço de grupos respondeu ${response.statusCode}.');
      throw const GroupsUnavailableException();
    }
    try {
      final body = json.decode(response.body) as Map<String, dynamic>;
      return (body['groups'] as List).cast<Map<String, dynamic>>().toList();
    } catch (_) {
      // O erro original pode trazer trechos da resposta.
      debugPrint('Serviço de grupos respondeu num formato inesperado.');
      throw const GroupsUnavailableException();
    }
  }
}
