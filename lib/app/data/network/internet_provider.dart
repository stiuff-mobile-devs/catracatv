import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

/// Testa se há internet de verdade, e não só uma rede conectada. É o mesmo
/// teste do UFF Mobile Plus: chama sites públicos, sem enviar dados do app.
class InternetProvider {
  Future<bool> hasAccess() => InternetConnection().hasInternetAccess;
}
