import 'package:catracatv/app/data/hive/hive_vault.dart';
import 'package:catracatv/app/data/services/app_info_service.dart';
import 'package:catracatv/app/data/services/screen_orientation_service.dart';
import 'package:catracatv/app/data/settings/settings_provider.dart';
import 'package:catracatv/app/data/settings/settings_repository.dart';
import 'package:get/get.dart';

/// Dependências usadas pelo app inteiro. São permanentes para não serem
/// descartadas nas trocas de tela.
class InitialBindings implements Bindings {
  @override
  void dependencies() {
    Get.put<HiveVault>(HiveVault(), permanent: true);
    Get.put<SettingsProvider>(
      SettingsProvider(Get.find<HiveVault>()),
      permanent: true,
    );
    Get.put<SettingsRepository>(
      SettingsRepository(Get.find<SettingsProvider>()),
      permanent: true,
    );
    Get.put<ScreenOrientationService>(
      ScreenOrientationService(Get.find<SettingsRepository>()),
      permanent: true,
    );
    Get.put<AppInfoService>(AppInfoService(), permanent: true);
  }
}
