import 'package:catracatv/app/data/services/device_status_service.dart';
import 'package:catracatv/app/data/services/restaurant_service.dart';
import 'package:catracatv/app/data/services/session_service.dart';
import 'package:catracatv/app/modules/home/controller/home_controller.dart';
import 'package:get/get.dart';

class HomeBindings implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(
      () => HomeController(
        Get.find<RestaurantService>(),
        Get.find<DeviceStatusService>(),
        Get.find<SessionService>(),
      ),
    );
  }
}
