import 'package:catracatv/app/data/services/app_info_service.dart';
import 'package:catracatv/app/data/services/device_status_service.dart';
import 'package:catracatv/app/data/services/screen_orientation_service.dart';
import 'package:catracatv/app/data/services/session_service.dart';
import 'package:catracatv/app/data/settings/screen_orientation.dart';
import 'package:catracatv/app/routes/app_routes.dart';
import 'package:catracatv/app/routes/session_navigation.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

/// Como está o acesso do operador, do melhor caso ao que exige ação.
enum SessionState { ok, renewing, renewalPending, expiring, needsNewLogin }

class SettingsController extends GetxController {
  SettingsController(
    this._orientationService,
    this._status,
    this._session,
    this._appInfoService,
  );

  final ScreenOrientationService _orientationService;
  final DeviceStatusService _status;
  final SessionService _session;
  final AppInfoService _appInfoService;

  final RxString version = ''.obs;
  final RxBool confirmingSignOut = false.obs;

  final Map<ScreenOrientation, FocusNode> orientationFocus = {
    for (final orientation in ScreenOrientation.values)
      orientation: FocusNode(),
  };

  ScreenOrientation get orientation => _orientationService.current.value;
  bool get refreshing => _status.refreshing.value;
  int get pendingMeals => _status.pendingMeals.value ?? 0;
  bool get signedIn => _session.current.value != null;
  String get operatorName => _session.current.value?.name ?? '';
  String get operatorEmail => _session.current.value?.email ?? '';

  SessionState get sessionState {
    // Lidos sempre, para a tela reagir a qualquer mudança.
    final renewing = _session.renewing.value;
    final needsNewLogin = _session.needsNewLogin.value;
    final renewalPending = _session.renewalPending.value;
    if (renewing) return SessionState.renewing;
    if (needsNewLogin) return SessionState.needsNewLogin;
    if (_session.isExpiring) return SessionState.expiring;
    return renewalPending ? SessionState.renewalPending : SessionState.ok;
  }

  int get daysLeft => _session.daysLeft ?? 0;

  /// Por que a catraca está em contingência, ou `null` se não estiver.
  String? get contingencyReason {
    if (_status.sctmOnline ?? true) return null;
    return _status.sctmReachable.value ?? false
        ? AppTexts.sctmWithoutRestaurants
        : AppTexts.sctmNotResponding;
  }

  @override
  void onReady() {
    super.onReady();
    _loadVersion();
  }

  @override
  void onClose() {
    for (final node in orientationFocus.values) {
      node.dispose();
    }
    super.onClose();
  }

  Future<void> _loadVersion() async {
    try {
      version.value = await _appInfoService.getVersion();
    } catch (_) {
      debugPrint('Versão do app indisponível.');
    }
  }

  Future<void> selectOrientation(ScreenOrientation orientation) async {
    final saving = _orientationService.select(orientation);
    // O giro pode remontar a tela e levar o foco para outro lugar.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!isClosed) orientationFocus[orientation]!.requestFocus();
    });
    await saving;
  }

  /// Confere o aparelho e tenta renovar o acesso sem pedir login.
  Future<void> checkNow() async {
    final (_, check) = await (_status.refreshAll(), _session.revalidate()).wait;
    if (!isClosed) leaveIfAccessEnded(check, _session);
  }

  /// Não sai da conta: quem desistir volta e continua no modo offline.
  void signInAgain() => Get.toNamed(Routes.login);

  void askSignOut() => confirmingSignOut.value = true;

  void cancelSignOut() => confirmingSignOut.value = false;

  Future<void> signOut() async {
    await _session.signOut();
    if (!isClosed) Get.offAllNamed(Routes.login);
  }
}
