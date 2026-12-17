import 'package:catracatv/app/data/services/screen_orientation_service.dart';
import 'package:catracatv/app/modules/login/controller/login_controller.dart';
import 'package:get/get.dart';

class LoginBindings implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LoginController>(
      () => LoginController(Get.find<ScreenOrientationService>()),
    );
  }
}
