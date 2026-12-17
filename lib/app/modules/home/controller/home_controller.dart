import 'dart:async';

import 'package:catracatv/app/data/sctm/area.dart';
import 'package:catracatv/app/data/services/screen_orientation_service.dart';
import 'package:catracatv/app/data/services/session_service.dart';
import 'package:catracatv/app/modules/home/services/home_service.dart';
import 'package:catracatv/app/modules/login/controller/login_status.dart';
import 'package:catracatv/app/routes/app_routes.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:get/get.dart';

/// Estado da home: operador, sincronização e restaurantes.
class HomeController extends GetxController {
  HomeController(this._service, this._session, this._orientationService);

  // A TV fica ligada por dias: sem isto, só conferiria o operador ao abrir.
  static const _revalidationInterval = Duration(hours: 6);
  static const _connectionInterval = Duration(minutes: 1);

  final HomeService _service;
  final SessionService _session;
  final ScreenOrientationService _orientationService;

  final RxList<Area> areas = <Area>[].obs;
  final RxnInt lastAreaId = RxnInt();

  /// `null` enquanto a primeira conferência não termina.
  final RxnBool sctmOnline = RxnBool();

  /// A lista na tela é a guardada no aparelho, porque o SCTM não a enviou.
  final RxBool usingSavedAreas = false.obs;

  /// `null` enquanto conta ou se não deu para contar ([pendingUnavailable]).
  final RxnInt pendingMeals = RxnInt();
  final RxBool pendingUnavailable = false.obs;

  final RxBool refreshing = false.obs;
  final RxBool confirmingSignOut = false.obs;

  Timer? _revalidationTimer;
  Timer? _connectionTimer;

  String get operatorName => _session.current.value?.name ?? '';

  /// Aviso sobre a sessão, ou `null` se estiver tudo certo.
  String? get warning {
    // Lido sempre, para a tela reagir às duas mudanças.
    final needsNewLogin = _session.needsNewLogin.value;
    if (_session.current.value == null) return null;
    if (needsNewLogin) return AppTexts.sessionNeedsNewLogin;
    if (_session.isExpiring) {
      return AppTexts.sessionExpiring(_session.daysLeft ?? 0);
    }
    return null;
  }

  @override
  void onReady() {
    super.onReady();
    _open();
    _revalidate();
    _revalidationTimer = Timer.periodic(
      _revalidationInterval,
      (_) => _revalidate(),
    );
    _connectionTimer = Timer.periodic(
      _connectionInterval,
      (_) => _checkConnection(),
    );
  }

  @override
  void onClose() {
    _revalidationTimer?.cancel();
    _connectionTimer?.cancel();
    super.onClose();
  }

  /// Mostra logo o que está no aparelho e só depois espera a internet.
  Future<void> _open() async {
    lastAreaId.value = (await _service.lastSelected())?.id;
    final local = await _service.localAreas();
    if (isClosed) return;
    areas.value = local;
    await refreshAll();
  }

  Future<void> refreshAll() async {
    if (refreshing.value) return;
    refreshing.value = true;
    try {
      await Future.wait([_refreshSctm(), _countPending()]);
    } finally {
      refreshing.value = false;
    }
  }

  Future<void> _refreshSctm() async {
    final (available, fetched) = await (
      _service.isSctmAvailable(),
      _service.fetchAreas(),
    ).wait;
    if (isClosed) return;
    _applyAreas(fetched);
    // No ar, mas sem aceitar este operador, ele também não valida refeições.
    sctmOnline.value = available && fetched != null;
  }

  void _applyAreas(List<Area>? fetched) {
    usingSavedAreas.value = fetched == null;
    if (fetched != null) areas.value = fetched;
  }

  Future<void> _countPending() async {
    final count = await _service.countPending();
    if (isClosed) return;
    pendingMeals.value = count;
    pendingUnavailable.value = count == null;
  }

  /// Confere só se o SCTM responde. A lista é buscada de novo quando ele volta.
  Future<void> _checkConnection() async {
    if (refreshing.value) return;
    final available = await _service.isSctmAvailable();
    if (isClosed || refreshing.value) return;
    if (available && usingSavedAreas.value) {
      await _refreshSctm();
    } else {
      sctmOnline.value = available;
    }
  }

  Future<void> openTurnstile(Area area) async {
    lastAreaId.value = area.id;
    await _service.select(area);
    if (isClosed) return;
    await Get.toNamed(Routes.turnstile, arguments: area);
    if (!isClosed) await refreshAll();
  }

  Future<void> _revalidate() async {
    final check = await _session.revalidate();
    if (isClosed) return;
    if (check == OperatorCheck.notOperator) {
      Get.offAllNamed(Routes.login, arguments: LoginStatus.notAllowed);
    } else if ((_session.daysLeft ?? 0) < 0) {
      Get.offAllNamed(
        Routes.login,
        arguments: LoginStatus.verificationUnavailable,
      );
    }
  }

  void askSignOut() => confirmingSignOut.value = true;

  void cancelSignOut() => confirmingSignOut.value = false;

  Future<void> signOut() async {
    await _session.signOut();
    if (!isClosed) Get.offAllNamed(Routes.login);
  }

  Future<void> toggleOrientation() => _orientationService.toggle();
}
