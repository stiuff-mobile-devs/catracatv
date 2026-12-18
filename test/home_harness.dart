import 'package:catracatv/app/data/meals/meals_repository.dart';
import 'package:catracatv/app/data/sctm/sctm_repository.dart';
import 'package:catracatv/app/data/services/app_info_service.dart';
import 'package:catracatv/app/data/services/device_status_service.dart';
import 'package:catracatv/app/data/services/restaurant_service.dart';
import 'package:catracatv/app/data/services/screen_awake_service.dart';
import 'package:catracatv/app/data/services/screen_orientation_service.dart';
import 'package:catracatv/app/data/services/session_service.dart';
import 'package:catracatv/app/data/settings/screen_orientation.dart';
import 'package:catracatv/app/data/settings/settings_repository.dart';
import 'package:catracatv/app/modules/login/controller/login_controller.dart';
import 'package:catracatv/app/modules/login/services/login_service.dart';
import 'package:catracatv/app/modules/login/ui/login_page.dart';
import 'package:catracatv/app/modules/turnstile/data/menu/menu_cache_provider.dart';
import 'package:catracatv/app/modules/turnstile/data/menu/menu_provider.dart';
import 'package:catracatv/app/routes/app_pages.dart';
import 'package:catracatv/app/routes/app_routes.dart';
import 'package:catracatv/app/ui/widgets/screen_rotator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'fakes.dart';

/// Abre o app já na home, com os servidores e o aparelho simulados.
class HomeHarness {
  final sctm = FakeSctmRepository();
  final meals = FakeMealsProvider();
  final settings = FakeSettingsProvider();
  final session = FakeSessionRepository();
  final internet = FakeInternetProvider();
  final awakeProvider = FakeScreenAwakeProvider();
  final login = FakeLoginRepository();
  final menu = FakeMenuProvider();
  final menuCache = FakeMenuCacheProvider();
  Duration timeZoneOffset = const Duration(hours: -3);

  late final settingsRepository = SettingsRepository(settings);
  late final restaurant = RestaurantService(settingsRepository);
  late final awake = ScreenAwakeService(awakeProvider, settingsRepository);
  late final sessionService = SessionService(session);
  late final orientation = ScreenOrientationService(settingsRepository);

  Future<void> open(
    WidgetTester tester, {
    ScreenOrientation orientation = ScreenOrientation.portrait,
    Duration sinceLastCheck = Duration.zero,
    bool signedIn = true,
  }) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    addTearDown(Get.reset);

    if (signedIn) {
      sessionService.current.value = fakeSession(
        lastVerifiedAt: DateTime.now().subtract(sinceLastCheck),
      );
    }
    this.orientation.current.value = orientation;
    final mealsRepository = MealsRepository(meals);
    Get.put<SettingsRepository>(settingsRepository, permanent: true);
    Get.put<SctmRepository>(sctm, permanent: true);
    Get.put<MealsRepository>(mealsRepository, permanent: true);
    Get.put<SessionService>(sessionService, permanent: true);
    Get.put<ScreenOrientationService>(this.orientation, permanent: true);
    Get.put<RestaurantService>(restaurant, permanent: true);
    Get.put<ScreenAwakeService>(awake, permanent: true);
    Get.put<AppInfoService>(FakeAppInfoService(), permanent: true);
    Get.put<MenuProvider>(menu, permanent: true);
    Get.put<MenuCacheProvider>(menuCache, permanent: true);
    Get.put<DeviceStatusService>(
      DeviceStatusService(
        internet,
        sctm,
        settingsRepository,
        mealsRepository,
        sessionService,
        timeZoneOffset: () => timeZoneOffset,
      ),
      permanent: true,
    );

    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: signedIn ? Routes.home : Routes.login,
        getPages: [
          ...AppPages.pages.where(
            (page) => page.name != Routes.splash && page.name != Routes.login,
          ),
          GetPage(
            name: Routes.login,
            page: () => const LoginPage(),
            binding: BindingsBuilder(
              () => Get.lazyPut<LoginController>(
                () => LoginController(
                  LoginService(login, sessionService, missingConfig: const []),
                ),
              ),
            ),
          ),
        ],
        builder: (_, child) => Obx(
          () => ScreenRotator(
            quarterTurns: this.orientation.current.value.quarterTurns,
            child: child!,
          ),
        ),
      ),
    );
    await settle(tester);
  }
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await settle(tester);
}

bool hasFocus(WidgetTester tester, String text) =>
    Focus.of(tester.element(find.text(text))).hasPrimaryFocus;

/// Textos dos itens a que se chega só com as setas, a partir do foco atual.
Future<Set<String>> reachableByArrows(WidgetTester tester) async {
  String labelOf(FocusNode node) {
    final texts = find.descendant(
      of: find.byElementPredicate((element) => element == node.context),
      matching: find.byType(Text),
    );
    return tester.widget<Text>(texts.first).data!;
  }

  final start = FocusManager.instance.primaryFocus!;
  final seen = {start};
  final queue = [start];
  while (queue.isNotEmpty) {
    final node = queue.removeLast();
    for (final key in const [
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.arrowRight,
    ]) {
      node.requestFocus();
      await settle(tester);
      await press(tester, key);
      final next = FocusManager.instance.primaryFocus!;
      if (seen.add(next)) queue.add(next);
    }
  }
  return seen.map(labelOf).toSet();
}

/// Falha se algum texto passar das bordas do painel.
void expectTextsOnScreen(WidgetTester tester) {
  const screen = Rect.fromLTWH(0, 0, 960, 540);
  for (final element in find.byType(Text).evaluate()) {
    final rect = tester.getRect(find.byWidget(element.widget));
    expect(screen.contains(rect.topLeft), isTrue, reason: '$element');
    expect(screen.contains(rect.bottomRight), isTrue, reason: '$element');
  }
  expect(tester.takeException(), isNull);
}
