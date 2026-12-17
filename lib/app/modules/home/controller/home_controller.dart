import 'dart:async';

import 'package:catracatv/app/data/sctm/area.dart';
import 'package:catracatv/app/data/services/device_status_service.dart';
import 'package:catracatv/app/data/services/restaurant_service.dart';
import 'package:catracatv/app/data/services/session_service.dart';
import 'package:catracatv/app/routes/app_routes.dart';
import 'package:catracatv/app/routes/session_navigation.dart';
import 'package:catracatv/app/ui/session_texts.dart';
import 'package:get/get.dart';

/// Estado da home. Ela fica aberta por baixo das outras telas, então também
/// mantém as conferências periódicas enquanto a pessoa está na conta.
class HomeController extends GetxController {
  HomeController(this._restaurant, this._status, this._session);

  // A TV fica ligada por dias: sem isto, só conferiria o operador ao abrir.
  static const _revalidationInterval = Duration(hours: 6);

  final RestaurantService _restaurant;
  final DeviceStatusService _status;
  final SessionService _session;

  Timer? _timer;
  Worker? _reconnection;

  int? get lastAreaId => _restaurant.selected.value?.id;
  List<Area> get areas => _status.areas;
  bool get refreshing => _status.refreshing.value;
  bool get usingSavedAreas => _status.usingSavedAreas.value;
  String get operatorName => _session.current.value?.name ?? '';
  String? get warning => sessionWarning(_session);

  @override
  void onReady() {
    super.onReady();
    _open();
    _revalidate();
    // Com a conta de volta, o SCTM pode aceitar o operador de novo.
    _reconnection = ever(_session.needsNewLogin, (needsNewLogin) {
      if (!needsNewLogin) refreshAll();
    });
    _timer = Timer.periodic(_revalidationInterval, (_) => _revalidate());
  }

  @override
  void onClose() {
    _timer?.cancel();
    _reconnection?.dispose();
    _status.stop();
    super.onClose();
  }

  Future<void> _open() async {
    await _restaurant.load();
    if (!isClosed) await _status.start();
  }

  Future<void> refreshAll() => _status.refreshAll();

  Future<void> openTurnstile(Area area) async {
    await _restaurant.select(area);
    if (isClosed) return;
    await Get.toNamed(Routes.turnstile, arguments: area);
    if (!isClosed) await refreshAll();
  }

  Future<void> _revalidate() async {
    final check = await _session.revalidate();
    if (isClosed) return;
    leaveIfAccessEnded(check, _session);
  }
}
