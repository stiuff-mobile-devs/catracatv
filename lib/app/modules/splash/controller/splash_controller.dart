import 'package:catracatv/app/data/services/app_info_service.dart';
import 'package:catracatv/app/routes/app_routes.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class SplashController extends GetxController {
  SplashController(this._appInfoService);

  static const minimumDuration = Duration(seconds: 2);

  final AppInfoService _appInfoService;

  final RxString version = ''.obs;

  @override
  void onReady() {
    super.onReady();
    _start();
  }

  /// Carrega o app e espera o tempo mínimo, o que demorar mais.
  Future<void> _start() async {
    await Future.wait([Future<void>.delayed(minimumDuration), _loadVersion()]);
    if (isClosed) return;
    // A escolha entre login e home entra com a lógica de login.
    Get.offAllNamed(Routes.login);
  }

  Future<void> _loadVersion() async {
    try {
      version.value = await _appInfoService.getVersion();
    } catch (_) {
      // Sem a versão, a splash segue normalmente.
      debugPrint('Versão do app indisponível.');
    }
  }
}
