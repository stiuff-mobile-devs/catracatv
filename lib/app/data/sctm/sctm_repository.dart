import 'package:catracatv/app/data/sctm/area.dart';
import 'package:catracatv/app/data/sctm/sctm_provider.dart';

/// Traduz as respostas do SCTM.
class SctmRepository {
  SctmRepository(this._provider);

  final SctmProvider _provider;

  /// Uma área inválida não impede de mostrar as outras.
  Future<List<Area>> getAreas(String googleToken) async {
    final items = await _provider.fetchAreas(googleToken: googleToken);
    return [
      for (final item in items)
        if (item case {'id': final int id, 'nome': final String name})
          Area(id: id, name: name),
    ];
  }

  Future<SctmStatus> getStatus() => _provider.fetchStatus();
}
