import 'package:catracatv/app/data/hive/hive_vault.dart';
import 'package:hive_ce/hive.dart';

/// Cópia do cardápio no Hive cifrado. Pode ser perdida: volta na próxima busca.
class MenuCacheProvider {
  MenuCacheProvider(this._vault);

  static const _boxName = 'menu_cache';

  final HiveVault _vault;

  Future<Box<String>> _box() =>
      _vault.openBox<String>(_boxName, disposable: true);

  Future<String?> read(String key) async => (await _box()).get(key);

  Future<void> write(String key, String value) async =>
      (await _box()).put(key, value);
}
