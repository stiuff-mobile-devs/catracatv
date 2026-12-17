import 'package:catracatv/app/data/services/app_info_service.dart';
import 'package:catracatv/app/data/services/device_status_service.dart';
import 'package:catracatv/app/data/services/screen_orientation_service.dart';
import 'package:catracatv/app/data/services/session_service.dart';
import 'package:catracatv/app/modules/settings/controller/settings_controller.dart';
import 'package:get/get.dart';

class SettingsBindings implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SettingsController>(
      () => SettingsController(
        Get.find<ScreenOrientationService>(),
        Get.find<DeviceStatusService>(),
        Get.find<SessionService>(),
        Get.find<AppInfoService>(),
      ),
    );
  }
}
