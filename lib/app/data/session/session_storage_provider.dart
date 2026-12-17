import 'package:catracatv/app/data/hive/hive_vault.dart';
import 'package:hive_ce/hive.dart';

/// Guarda a sessão do operador no Hive cifrado.
class SessionStorageProvider {
  SessionStorageProvider(this._vault);

  static const _boxName = 'session';
  static const _sessionKey = 'operator';

  final HiveVault _vault;

  // Descartável: se não der para ler, basta entrar de novo.
  Future<Box<String>> _box() =>
      _vault.openBox<String>(_boxName, disposable: true);

  Future<String?> read() async => (await _box()).get(_sessionKey);

  Future<void> write(String value) async =>
      (await _box()).put(_sessionKey, value);

  Future<void> clear() async => (await _box()).delete(_sessionKey);
}
