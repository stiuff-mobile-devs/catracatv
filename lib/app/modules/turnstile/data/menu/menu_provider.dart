import 'package:catracatv/app/data/firebase/firebase_provider.dart';
import 'package:catracatv/app/data/network/network_guard.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// O Firebase do cardápio não está configurado neste aparelho.
class MenuUnavailableException implements Exception {
  const MenuUnavailableException();
}

/// Lê o cardápio no Firestore do projeto `cardapio`, como o `MealResource` do
/// UFF Mobile Plus. Sempre no servidor: o aparelho guarda a própria cópia.
class MenuProvider {
  MenuProvider(this._firebase);

  /// Máximo de leituras na busca do último cardápio publicado.
  static const latestLimit = 50;
  static const _timeout = Duration(seconds: 15);
  static const _server = GetOptions(source: Source.server);

  final FirebaseProvider _firebase;

  Future<FirebaseFirestore> _firestore() async {
    final app = await _firebase.menuApp();
    if (app == null) throw const MenuUnavailableException();
    return FirebaseFirestore.instanceFor(app: app);
  }

  /// Documento `cardapio/refeicoes`, com hoje e o futuro de todos os RUs
  /// (1 leitura).
  Future<Map<String, dynamic>> fetchMenuDocument() async {
    final firestore = await _firestore();
    final snapshot = await guardNetwork(
      () => firestore.collection('cardapio').doc('refeicoes').get(_server),
      timeout: _timeout,
    );
    return snapshot.data() ?? const {};
  }

  /// Últimas refeições da coleção `meals`, da mais nova para a mais velha.
  /// `date` é texto: o limite '3' deixa de fora valores que não são datas.
  Future<List<Map<String, dynamic>>> fetchLatestMeals() async {
    final firestore = await _firestore();
    final query = await guardNetwork(
      () => firestore
          .collection('meals')
          .where('date', isLessThan: '3')
          .orderBy('date', descending: true)
          .limit(latestLimit)
          .get(_server),
      timeout: _timeout,
    );
    return [for (final doc in query.docs) doc.data()];
  }
}
