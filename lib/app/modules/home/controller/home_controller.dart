import 'dart:async';

import 'package:catracatv/app/data/services/screen_orientation_service.dart';
import 'package:catracatv/app/data/services/session_service.dart';
import 'package:catracatv/app/modules/login/controller/login_status.dart';
import 'package:catracatv/app/routes/app_routes.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:get/get.dart';

/// Estado da home provisória.
class HomeController extends GetxController {
  HomeController(this._session, this._orientationService);

  // A TV fica ligada por dias: sem isto, só conferiria o operador ao abrir.
  static const _revalidationInterval = Duration(hours: 6);

  final SessionService _session;
  final ScreenOrientationService _orientationService;

  final RxBool confirmingSignOut = false.obs;

  Timer? _timer;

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
    _revalidate();
    _timer = Timer.periodic(_revalidationInterval, (_) => _revalidate());
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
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
