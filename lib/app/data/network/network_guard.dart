import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;

/// Sem internet ou sem resposta a tempo. Não guarda o erro original, que pode
/// trazer o endereço completo da chamada.
class NetworkException implements Exception {
  const NetworkException();
}

/// Executa [call] com tempo limite e troca as falhas de rede por
/// [NetworkException].
Future<T> guardNetwork<T>(
  Future<T> Function() call, {
  Duration timeout = const Duration(seconds: 10),
}) async {
  try {
    return await call().timeout(timeout);
  } on TimeoutException {
    throw const NetworkException();
  } on IOException {
    throw const NetworkException();
  } on http.ClientException {
    throw const NetworkException();
  }
}
