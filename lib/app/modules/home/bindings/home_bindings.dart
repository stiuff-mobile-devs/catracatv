import 'package:catracatv/app/data/services/screen_orientation_service.dart';
import 'package:catracatv/app/data/services/session_service.dart';
import 'package:catracatv/app/modules/home/controller/home_controller.dart';
import 'package:get/get.dart';

class HomeBindings implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(
      () => HomeController(
        Get.find<SessionService>(),
        Get.find<ScreenOrientationService>(),
      ),
    );
  }
}
