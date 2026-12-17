import 'package:catracatv/app/data/meals/meals_repository.dart';
import 'package:catracatv/app/data/sctm/sctm_repository.dart';
import 'package:catracatv/app/data/services/screen_orientation_service.dart';
import 'package:catracatv/app/data/services/session_service.dart';
import 'package:catracatv/app/data/settings/settings_repository.dart';
import 'package:catracatv/app/modules/home/controller/home_controller.dart';
import 'package:catracatv/app/modules/home/services/home_service.dart';
import 'package:get/get.dart';

class HomeBindings implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeService>(
      () => HomeService(
        Get.find<SctmRepository>(),
        Get.find<SettingsRepository>(),
        Get.find<MealsRepository>(),
        Get.find<SessionService>(),
      ),
    );
    Get.lazyPut<HomeController>(
      () => HomeController(
        Get.find<HomeService>(),
        Get.find<SessionService>(),
        Get.find<ScreenOrientationService>(),
      ),
    );
  }
}
