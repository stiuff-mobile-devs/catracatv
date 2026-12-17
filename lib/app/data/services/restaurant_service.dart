import 'package:catracatv/app/data/sctm/area.dart';
import 'package:catracatv/app/data/settings/settings_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

/// Restaurante desta TV: o último em que a catraca foi aberta. Uma falha ao
/// ler ou gravar não impede de abrir a catraca.
class RestaurantService extends GetxService {
  RestaurantService(this._settings);

  final SettingsRepository _settings;

  final Rxn<Area> selected = Rxn<Area>();

  /// Ao ligar a TV, abrir a catraca de [selected] sem passar pela home.
  final RxBool opensDirectly = true.obs;

  Future<void> load() async {
    try {
      selected.value = await _settings.getSelectedArea();
      opensDirectly.value = await _settings.getOpensTurnstileDirectly();
    } catch (_) {
      debugPrint('Restaurante salvo indisponível.');
    }
  }

  Future<void> select(Area area) async {
    selected.value = area;
    try {
      await _settings.saveSelectedArea(area);
    } catch (_) {
      debugPrint('Não foi possível salvar o restaurante escolhido.');
    }
  }

  Future<void> setOpensDirectly(bool value) async {
    opensDirectly.value = value;
    try {
      await _settings.saveOpensTurnstileDirectly(value);
    } catch (_) {
      debugPrint('Não foi possível salvar a abertura direta na catraca.');
    }
  }
}
