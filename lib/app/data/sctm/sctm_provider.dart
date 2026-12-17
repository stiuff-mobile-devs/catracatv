import 'dart:convert';
import 'dart:io';

import 'package:catracatv/app/config/secrets.dart';
import 'package:catracatv/app/data/network/network_guard.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// O SCTM respondeu com erro ou num formato inesperado.
class SctmException implements Exception {
  const SctmException();
}

class SctmStatus {
  const SctmStatus({required this.available, this.serverTime});

  final bool available;
  final DateTime? serverTime;
}

/// Chamadas ao SCTM, as mesmas do UFF Mobile Plus. O token vai no endereço:
/// nunca registre em log a URL, a resposta ou o erro original.
class SctmProvider {
  SctmProvider(
    this._client, {
    this.areasHost = Secrets.sctmAreasHost,
    this.areasPath = Secrets.sctmAreasPath,
    this.statusHost = Secrets.sctmStatusHost,
    this.statusPath = Secrets.sctmStatusPath,
  });

  static const _timeout = Duration(seconds: 5);

  final http.Client _client;
  final String areasHost;
  final String areasPath;
  final String statusHost;
  final String statusPath;

  Future<List<Object?>> fetchAreas({required String googleToken}) async {
    final response = await _get(areasHost, areasPath, {
      // O SCTM identifica o operador só pelo token do Google.
      'iduff_operador': '',
      'token': '',
      'token_google': googleToken,
    });
    if (response.statusCode != 200) {
      debugPrint('SCTM respondeu ${response.statusCode} às áreas.');
      throw const SctmException();
    }
    Object? body;
    try {
      body = json.decode(response.body);
    } catch (_) {
      // Continua nulo: o erro original pode trazer trechos da resposta.
    }
    if (body case {'content': {'areas': final List areas}}) return areas;
    _logRefusal(body);
    throw const SctmException();
  }

  Future<SctmStatus> fetchStatus() async {
    final response = await _get(statusHost, statusPath);
    return SctmStatus(
      available: response.statusCode == 200,
      serverTime: _dateOf(response),
    );
  }

  /// Hora do servidor, que vem em toda resposta HTTP.
  static DateTime? _dateOf(http.Response response) {
    try {
      return HttpDate.parse(response.headers['date']!);
    } catch (_) {
      return null;
    }
  }

  Future<http.Response> _get(
    String host,
    String path, [
    Map<String, String>? parameters,
  ]) {
    if (host.isEmpty || path.isEmpty) {
      debugPrint('Endereços do SCTM não configurados.');
      throw const SctmException();
    }
    return guardNetwork(
      () => _client.get(Uri.https(host, path, parameters)),
      timeout: _timeout,
    );
  }

  /// O SCTM recusa com HTTP 200 e o motivo em `content.descricao`.
  static void _logRefusal(Object? body) {
    if (!kDebugMode) return;
    final (status, reason) = switch (body) {
      {'content': {'descricao': final Object reason}} => (
        (body as Map)['status'],
        reason,
      ),
      {'status': final Object status} => (status, 'sem descrição'),
      Map() => ('ausente', 'campos: ${body.keys.join(', ')}'),
      _ => ('ausente', 'resposta não é um objeto JSON'),
    };
    debugPrint(
      'SCTM não enviou as áreas. status: ${hidePersonalData('$status')}, '
      'motivo: ${hidePersonalData('$reason')}',
    );
  }

  /// Tira e-mails, tokens e números longos, como CPF e matrícula.
  @visibleForTesting
  static String hidePersonalData(String text) => text
      .replaceAll(RegExp(r'\S+@\S+'), '[e-mail]')
      .replaceAll(RegExp(r'[\w-]{25,}(\.[\w-]+)*'), '[token]')
      .replaceAll(RegExp(r'\d[\d.\-]{4,}\d'), '[número]');
}
