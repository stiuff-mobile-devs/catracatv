import 'package:catracatv/app/modules/home/bindings/home_bindings.dart';
import 'package:catracatv/app/modules/home/ui/home_page.dart';
import 'package:catracatv/app/modules/login/bindings/login_bindings.dart';
import 'package:catracatv/app/modules/login/ui/login_page.dart';
import 'package:catracatv/app/modules/settings/bindings/settings_bindings.dart';
import 'package:catracatv/app/modules/settings/ui/settings_page.dart';
import 'package:catracatv/app/modules/splash/bindings/splash_bindings.dart';
import 'package:catracatv/app/modules/splash/ui/splash_page.dart';
import 'package:catracatv/app/modules/turnstile/bindings/turnstile_bindings.dart';
import 'package:catracatv/app/modules/turnstile/ui/turnstile_page.dart';
import 'package:catracatv/app/routes/app_routes.dart';
import 'package:get/get.dart';

abstract final class AppPages {
  static final pages = [
    GetPage(
      name: Routes.splash,
      page: () => const SplashPage(),
      binding: SplashBindings(),
    ),
    GetPage(
      name: Routes.login,
      page: () => const LoginPage(),
      binding: LoginBindings(),
    ),
    GetPage(
      name: Routes.home,
      page: () => const HomePage(),
      binding: HomeBindings(),
    ),
    GetPage(
      name: Routes.settings,
      page: () => const SettingsPage(),
      binding: SettingsBindings(),
    ),
    GetPage(
      name: Routes.turnstile,
      page: () => const TurnstilePage(),
      binding: TurnstileBindings(),
    ),
  ];
}
