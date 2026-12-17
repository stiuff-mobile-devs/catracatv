import 'dart:async';

import 'package:catracatv/app/data/meals/meals_repository.dart';
import 'package:catracatv/app/data/network/internet_provider.dart';
import 'package:catracatv/app/data/sctm/area.dart';
import 'package:catracatv/app/data/sctm/sctm_provider.dart';
import 'package:catracatv/app/data/sctm/sctm_repository.dart';
import 'package:catracatv/app/data/services/session_service.dart';
import 'package:catracatv/app/data/settings/settings_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

enum ClockCheck { unknown, ok, wrongTime, wrongTimeZone }

/// Internet, SCTM, restaurantes e refeições pendentes. Todas as telas leem
/// daqui, para nunca mostrarem situações diferentes.
class DeviceStatusService extends GetxService {
  DeviceStatusService(
    this._internet,
    this._sctm,
    this._settings,
    this._meals,
    this._session, {
    this._now = DateTime.now,
    this._timeZoneOffset = _deviceTimeZone,
  });

  /// Diferença aceita entre a hora da TV e a do servidor.
  static const clockTolerance = Duration(minutes: 2);
  static const _brasiliaOffset = Duration(hours: -3);

  static Duration _deviceTimeZone() => DateTime.now().timeZoneOffset;

  static const _checkInterval = Duration(minutes: 1);
  static const _tokenTimeout = Duration(seconds: 5);
  static const _internetTimeout = Duration(seconds: 10);

  final InternetProvider _internet;
  final SctmRepository _sctm;
  final SettingsRepository _settings;
  final MealsRepository _meals;
  final SessionService _session;
  final DateTime Function() _now;
  final Duration Function() _timeZoneOffset;

  final RxList<Area> areas = <Area>[].obs;

  /// Os restaurantes são os guardados no aparelho, porque o SCTM não os enviou.
  final RxBool usingSavedAreas = false.obs;

  /// `null` enquanto a primeira conferência não termina.
  final RxnBool hasInternet = RxnBool();

  /// O SCTM responde, mesmo que não aceite este operador. `null` enquanto a
  /// primeira conferência não termina.
  final RxnBool sctmReachable = RxnBool();

  /// A hora da TV decide o turno da refeição, então precisa estar certa.
  final Rx<ClockCheck> clock = ClockCheck.unknown.obs;

  /// `null` enquanto conta ou se não deu para contar ([pendingUnavailable]).
  final RxnInt pendingMeals = RxnInt();
  final RxBool pendingUnavailable = false.obs;

  final RxBool refreshing = false.obs;

  Timer? _timer;

  /// O SCTM atende este operador. No ar, mas sem enviar os restaurantes, ele
  /// também não valida refeições.
  bool? get sctmOnline {
    // Lido sempre, para a tela reagir às duas mudanças.
    final savedAreas = usingSavedAreas.value;
    final reachable = sctmReachable.value;
    return reachable == null ? null : reachable && !savedAreas;
  }

  /// Mostra logo o que está no aparelho, espera a internet e passa a conferir
  /// de minuto em minuto, até [stop].
  Future<void> start() async {
    _timer?.cancel();
    _timer = Timer.periodic(_checkInterval, (_) => _checkConnection());
    areas.value = await _localAreas();
    await refreshAll();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void onClose() {
    stop();
    super.onClose();
  }

  Future<void> refreshAll() async {
    if (refreshing.value) return;
    refreshing.value = true;
    try {
      await Future.wait([_refreshInternet(), _refreshSctm(), _countPending()]);
    } finally {
      refreshing.value = false;
    }
  }

  Future<void> _refreshInternet() async {
    try {
      hasInternet.value = await _internet.hasAccess().timeout(_internetTimeout);
    } catch (_) {
      hasInternet.value = false;
    }
  }

  Future<void> _refreshSctm() async {
    final (reachable, fetched) = await (_isSctmReachable(), _fetchAreas()).wait;
    usingSavedAreas.value = fetched == null;
    if (fetched != null) areas.value = fetched;
    sctmReachable.value = reachable;
  }

  Future<void> _countPending() async {
    int? count;
    try {
      count = await _meals.countPending();
    } catch (_) {
      debugPrint('Refeições pendentes indisponíveis.');
    }
    pendingMeals.value = count;
    pendingUnavailable.value = count == null;
  }

  /// Confere só se respondem. Os restaurantes são buscados de novo quando o
  /// SCTM volta.
  Future<void> _checkConnection() async {
    if (refreshing.value) return;
    final (_, reachable) = await (_refreshInternet(), _isSctmReachable()).wait;
    if (refreshing.value) return;
    if (reachable && usingSavedAreas.value) {
      await _refreshSctm();
    } else {
      sctmReachable.value = reachable;
    }
  }

  Future<bool> _isSctmReachable() async {
    SctmStatus status;
    try {
      status = await _sctm.getStatus();
    } catch (_) {
      status = const SctmStatus(available: false);
    }
    clock.value = _checkClock(status.serverTime);
    return status.available;
  }

  ClockCheck _checkClock(DateTime? serverTime) {
    if (serverTime != null &&
        _now().difference(serverTime).abs() > clockTolerance) {
      return ClockCheck.wrongTime;
    }
    if (_timeZoneOffset() != _brasiliaOffset) return ClockCheck.wrongTimeZone;
    return serverTime == null ? ClockCheck.unknown : ClockCheck.ok;
  }

  /// Restaurantes sem usar a internet: os últimos do SCTM ou a lista fixa.
  Future<List<Area>> _localAreas() async {
    try {
      final saved = await _settings.getAreas();
      if (saved.isNotEmpty) return saved;
    } catch (_) {
      debugPrint('Restaurantes salvos indisponíveis.');
    }
    return fallbackAreas;
  }

  /// Restaurantes do SCTM, ou `null` se ele falhar ou não enviar nenhum.
  Future<List<Area>?> _fetchAreas() async {
    final List<Area> fetched;
    try {
      fetched = await _sctm.getAreas(await _googleToken());
    } catch (_) {
      return null;
    }
    if (fetched.isEmpty) return null;
    try {
      await _settings.saveAreas(fetched);
    } catch (_) {
      debugPrint('Não foi possível salvar os restaurantes.');
    }
    return fetched;
  }

  /// Sem token a chamada segue, como no UFF Mobile Plus: quem recusa é o SCTM.
  Future<String> _googleToken() async {
    try {
      return await _session.getIdToken().timeout(_tokenTimeout);
    } catch (_) {
      debugPrint('Token do Google indisponível.');
      return '';
    }
  }
}
