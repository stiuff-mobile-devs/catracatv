import 'package:catracatv/app/data/hive/hive_vault.dart';
import 'package:hive_ce/hive.dart';

/// Refeições guardadas no Hive cifrado.
class MealsProvider {
  MealsProvider(this._vault);

  static const _boxName = 'operator_transactions';

  final HiveVault _vault;

  // Nunca descartável: as pendentes só existem aqui até serem enviadas.
  Future<Box<String>> _box() => _vault.openBox<String>(_boxName);

  Future<List<String>> readAll() async => (await _box()).values.toList();
}
