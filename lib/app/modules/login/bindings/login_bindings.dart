import 'package:catracatv/app/data/services/screen_orientation_service.dart';
import 'package:catracatv/app/data/services/session_service.dart';
import 'package:catracatv/app/modules/login/controller/login_controller.dart';
import 'package:catracatv/app/modules/login/controller/login_status.dart';
import 'package:catracatv/app/modules/login/data/device_login_provider.dart';
import 'package:catracatv/app/modules/login/data/google_account_provider.dart';
import 'package:catracatv/app/modules/login/data/login_repository.dart';
import 'package:catracatv/app/modules/login/services/login_service.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class LoginBindings implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DeviceLoginProvider>(
      () => DeviceLoginProvider(Get.find<http.Client>()),
    );
    Get.lazyPut<GoogleAccountProvider>(() => GoogleAccountProvider());
    Get.lazyPut<LoginRepository>(
      () => LoginRepository(
        Get.find<DeviceLoginProvider>(),
        Get.find<GoogleAccountProvider>(),
      ),
    );
    Get.lazyPut<LoginService>(
      () =>
          LoginService(Get.find<LoginRepository>(), Get.find<SessionService>()),
    );
    final reason = Get.arguments;
    Get.lazyPut<LoginController>(
      () => LoginController(
        Get.find<LoginService>(),
        Get.find<ScreenOrientationService>(),
        initialStatus: reason is LoginStatus ? reason : null,
      ),
    );
  }
}
