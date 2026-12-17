import 'package:catracatv/app/data/services/screen_orientation_service.dart';
import 'package:catracatv/app/modules/login/controller/login_status.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

/// Estado da tela de login. Por enquanto só visual: o código é de exemplo e
/// nenhum login é feito.
class LoginController extends GetxController {
  LoginController(this._orientationService);

  final ScreenOrientationService _orientationService;

  final Rx<LoginStatus> status = LoginStatus.waitingApproval.obs;

  // PROVISÓRIO: dados de exemplo, trocados na lógica de login.
  final String userCode = 'ABCD-EFGH';
  final String qrData = 'CatracaTV: exemplo, login ainda não ativo';

  static const _previewOrder = [
    LoginStatus.waitingApproval,
    LoginStatus.codeExpired,
    LoginStatus.offline,
    LoginStatus.notAllowed,
    LoginStatus.generatingCode,
  ];
  int _previewIndex = 0;

  /// PROVISÓRIO: em debug, mostra o próximo estado da tela. Na lógica de
  /// login, abrirá o login do Google na TV.
  void signInManually() {
    if (!kDebugMode) return;
    _previewIndex = (_previewIndex + 1) % _previewOrder.length;
    status.value = _previewOrder[_previewIndex];
  }

  /// PROVISÓRIO: só volta ao estado de espera, sem gerar código.
  void retry() => status.value = LoginStatus.waitingApproval;

  Future<void> toggleOrientation() => _orientationService.toggle();
}
