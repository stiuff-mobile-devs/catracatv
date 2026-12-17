import 'package:catracatv/app/data/meals/meals_provider.dart';
import 'package:catracatv/app/data/meals/operator_transaction_offline.dart';

class MealsRepository {
  MealsRepository(this._provider);

  final MealsProvider _provider;

  /// Quantas refeições ainda não chegaram ao Firebase. Um registro ilegível
  /// gera erro, para a tela nunca dizer que está tudo registrado sem saber.
  Future<int> countPending() async => (await _provider.readAll())
      .map(OperatorTransactionOffline.fromStorage)
      .where((meal) => !meal.isSynced)
      .length;
}
