import 'package:catracatv/app/data/services/app_info_service.dart';
import 'package:catracatv/app/data/services/session_service.dart';
import 'package:catracatv/app/modules/splash/controller/splash_controller.dart';
import 'package:get/get.dart';

class SplashBindings implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SplashController>(
      () => SplashController(
        Get.find<AppInfoService>(),
        Get.find<SessionService>(),
      ),
    );
  }
}
