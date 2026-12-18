import 'package:catracatv/app/data/firebase/firebase_provider.dart';
import 'package:catracatv/app/data/hive/hive_vault.dart';
import 'package:catracatv/app/data/sctm/area.dart';
import 'package:catracatv/app/modules/turnstile/controller/turnstile_controller.dart';
import 'package:catracatv/app/modules/turnstile/data/menu/menu_cache_provider.dart';
import 'package:catracatv/app/modules/turnstile/data/menu/menu_provider.dart';
import 'package:catracatv/app/modules/turnstile/data/menu/menu_repository.dart';
import 'package:catracatv/app/modules/turnstile/services/menu_service.dart';
import 'package:get/get.dart';

class TurnstileBindings implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MenuProvider>(() => MenuProvider(Get.find<FirebaseProvider>()));
    Get.lazyPut<MenuCacheProvider>(
      () => MenuCacheProvider(Get.find<HiveVault>()),
    );
    Get.lazyPut<MenuRepository>(
      () => MenuRepository(
        Get.find<MenuProvider>(),
        Get.find<MenuCacheProvider>(),
      ),
    );
    Get.lazyPut<MenuService>(() => MenuService(Get.find<MenuRepository>()));
    Get.lazyPut<TurnstileController>(
      () => TurnstileController(Get.find<MenuService>(), Get.arguments as Area),
    );
  }
}
