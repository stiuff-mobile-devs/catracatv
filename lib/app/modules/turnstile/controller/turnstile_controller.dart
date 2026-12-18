import 'dart:async';

import 'package:catracatv/app/data/sctm/area.dart';
import 'package:catracatv/app/modules/turnstile/services/campus_schedule.dart';
import 'package:catracatv/app/modules/turnstile/services/menu_service.dart';
import 'package:get/get.dart';

/// O que o painel da tela de espera mostra. Novos conteúdos, como o passo a
/// passo do UFF Mobile Plus, entram aqui.
enum PanelContent { menu }

class TurnstileController extends GetxController {
  TurnstileController(this._menu, this.area);

  // Só confere se a busca venceu; quem decide os 30 minutos é o MenuService.
  static const _checkInterval = Duration(minutes: 1);

  final MenuService _menu;
  final Area area;

  Timer? _timer;

  String? get campus => campusOfArea(area.id);
  PanelContent get panel => PanelContent.menu;
  bool get menuLoaded => _menu.loaded.value;
  bool get refreshingMenu => _menu.refreshing.value;

  MenuSelection? get menuSelection {
    _menu.meals.length; // para a tela reagir a cada busca
    final campus = this.campus;
    return campus == null ? null : _menu.selectionFor(campus);
  }

  DateTime now() => _menu.now();

  @override
  void onReady() {
    super.onReady();
    // Ao entrar no RU, tenta atualizar; depois, a cada 30 minutos.
    _menu.load(refreshNow: true);
    _timer = Timer.periodic(_checkInterval, (_) => _menu.refreshIfDue());
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  Future<void> refreshMenu() => _menu.refresh();
}
