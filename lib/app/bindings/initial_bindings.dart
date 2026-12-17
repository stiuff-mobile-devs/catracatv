import 'package:catracatv/app/data/firebase/firebase_provider.dart';
import 'package:catracatv/app/data/hive/hive_vault.dart';
import 'package:catracatv/app/data/meals/meals_provider.dart';
import 'package:catracatv/app/data/meals/meals_repository.dart';
import 'package:catracatv/app/data/network/internet_provider.dart';
import 'package:catracatv/app/data/sctm/sctm_provider.dart';
import 'package:catracatv/app/data/sctm/sctm_repository.dart';
import 'package:catracatv/app/data/services/app_info_service.dart';
import 'package:catracatv/app/data/services/device_status_service.dart';
import 'package:catracatv/app/data/services/restaurant_service.dart';
import 'package:catracatv/app/data/services/screen_awake_service.dart';
import 'package:catracatv/app/data/services/screen_orientation_service.dart';
import 'package:catracatv/app/data/services/session_service.dart';
import 'package:catracatv/app/data/session/operator_groups_provider.dart';
import 'package:catracatv/app/data/session/session_repository.dart';
import 'package:catracatv/app/data/session/session_storage_provider.dart';
import 'package:catracatv/app/data/settings/screen_awake_provider.dart';
import 'package:catracatv/app/data/settings/settings_provider.dart';
import 'package:catracatv/app/data/settings/settings_repository.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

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
    Get.put<ScreenAwakeProvider>(ScreenAwakeProvider(), permanent: true);
    Get.put<ScreenAwakeService>(
      ScreenAwakeService(
        Get.find<ScreenAwakeProvider>(),
        Get.find<SettingsRepository>(),
      ),
      permanent: true,
    );
    Get.put<RestaurantService>(
      RestaurantService(Get.find<SettingsRepository>()),
      permanent: true,
    );
    Get.put<AppInfoService>(AppInfoService(), permanent: true);

    // Sessão do operador
    Get.put<http.Client>(http.Client(), permanent: true);
    Get.put<FirebaseProvider>(FirebaseProvider(), permanent: true);
    Get.put<OperatorGroupsProvider>(
      OperatorGroupsProvider(Get.find<http.Client>()),
      permanent: true,
    );
    Get.put<SessionStorageProvider>(
      SessionStorageProvider(Get.find<HiveVault>()),
      permanent: true,
    );
    Get.put<SessionRepository>(
      SessionRepository(
        Get.find<FirebaseProvider>(),
        Get.find<OperatorGroupsProvider>(),
        Get.find<SessionStorageProvider>(),
      ),
      permanent: true,
    );
    Get.put<SessionService>(
      SessionService(Get.find<SessionRepository>()),
      permanent: true,
    );

    // SCTM e refeições guardadas
    Get.put<SctmProvider>(
      SctmProvider(Get.find<http.Client>()),
      permanent: true,
    );
    Get.put<SctmRepository>(
      SctmRepository(Get.find<SctmProvider>()),
      permanent: true,
    );
    Get.put<MealsProvider>(
      MealsProvider(Get.find<HiveVault>()),
      permanent: true,
    );
    Get.put<MealsRepository>(
      MealsRepository(Get.find<MealsProvider>()),
      permanent: true,
    );
    Get.put<InternetProvider>(InternetProvider(), permanent: true);
    Get.put<DeviceStatusService>(
      DeviceStatusService(
        Get.find<InternetProvider>(),
        Get.find<SctmRepository>(),
        Get.find<SettingsRepository>(),
        Get.find<MealsRepository>(),
        Get.find<SessionService>(),
      ),
      permanent: true,
    );
  }
}
