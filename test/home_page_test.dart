import 'package:catracatv/app/data/meals/meals_repository.dart';
import 'package:catracatv/app/data/network/network_guard.dart';
import 'package:catracatv/app/data/sctm/area.dart';
import 'package:catracatv/app/data/sctm/sctm_repository.dart';
import 'package:catracatv/app/data/services/screen_orientation_service.dart';
import 'package:catracatv/app/data/services/session_service.dart';
import 'package:catracatv/app/data/settings/screen_orientation.dart';
import 'package:catracatv/app/data/settings/settings_repository.dart';
import 'package:catracatv/app/modules/home/bindings/home_bindings.dart';
import 'package:catracatv/app/routes/app_pages.dart';
import 'package:catracatv/app/routes/app_routes.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:catracatv/app/ui/widgets/screen_rotator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'fakes.dart';

void main() {
  late FakeSctmRepository sctm;
  late FakeMealsProvider meals;
  late FakeSettingsProvider settings;
  late FakeSessionRepository session;

  setUp(() {
    sctm = FakeSctmRepository();
    meals = FakeMealsProvider();
    settings = FakeSettingsProvider();
    session = FakeSessionRepository();
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  Future<void> openHome(
    WidgetTester tester, {
    ScreenOrientation orientation = ScreenOrientation.portrait,
    Duration sinceLastCheck = Duration.zero,
  }) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    addTearDown(Get.reset);

    final settingsRepository = SettingsRepository(settings);
    Get.put<SettingsRepository>(settingsRepository, permanent: true);
    Get.put<SctmRepository>(sctm, permanent: true);
    Get.put<MealsRepository>(MealsRepository(meals), permanent: true);
    Get.put<SessionService>(
      SessionService(session),
      permanent: true,
    ).current.value = fakeSession(
      lastVerifiedAt: DateTime.now().subtract(sinceLastCheck),
    );
    Get.put<ScreenOrientationService>(
      ScreenOrientationService(settingsRepository),
      permanent: true,
    );

    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: Routes.home,
        getPages: [
          ...AppPages.pages.where(
            (page) => page.name != Routes.splash && page.name != Routes.login,
          ),
          GetPage(
            name: Routes.login,
            page: () => const Scaffold(body: Text('tela de login')),
          ),
        ],
        initialBinding: HomeBindings(),
        builder: (_, child) => ScreenRotator(
          quarterTurns: orientation.quarterTurns,
          child: child!,
        ),
      ),
    );
    await settle(tester);
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await settle(tester);
  }

  bool hasFocus(WidgetTester tester, String text) =>
      Focus.of(tester.element(find.text(text))).hasPrimaryFocus;

  Future<void> save(Area area) =>
      SettingsRepository(settings).saveSelectedArea(area);

  testWidgets('mostra operador, SCTM, pendentes e restaurantes', (
    tester,
  ) async {
    await openHome(tester);

    expect(find.text('Olá, Maria Exemplo'), findsOneWidget);
    expect(find.textContaining('@id.uff.br'), findsNothing);
    expect(find.text(AppTexts.sctmActive), findsOneWidget);
    expect(find.text(AppTexts.allMealsRegistered), findsOneWidget);
    expect(find.text(AppTexts.usingSavedRestaurants), findsNothing);
    for (final area in fakeAreas) {
      expect(find.text(area.name), findsOneWidget);
    }
    expect(hasFocus(tester, fakeAreas.first.name), isTrue);
    expect(sctm.receivedToken, 'token-teste');
  });

  group('lista de restaurantes', () {
    testWidgets('usa a salva quando o SCTM falha', (tester) async {
      await SettingsRepository(
        settings,
      ).saveAreas(const [Area(id: 99, name: 'Restaurante salvo')]);
      sctm
        ..available = false
        ..areasError = const NetworkException();
      await openHome(tester);

      expect(find.text('Restaurante salvo'), findsOneWidget);
      expect(find.text(AppTexts.contingency), findsOneWidget);
      expect(find.text(AppTexts.usingSavedRestaurants), findsOneWidget);
    });

    testWidgets('usa a fixa quando nunca houve resposta', (tester) async {
      sctm.areasError = const NetworkException();
      await openHome(tester);
      for (final area in fallbackAreas) {
        expect(find.text(area.name), findsOneWidget);
      }
    });

    testWidgets('lista vazia do SCTM é contingência, mesmo no ar', (
      tester,
    ) async {
      sctm.areas = const [];
      await openHome(tester);
      expect(find.text(AppTexts.contingency), findsOneWidget);
      expect(find.text(AppTexts.usingSavedRestaurants), findsOneWidget);
      expect(find.text(fallbackAreas.first.name), findsOneWidget);
    });

    testWidgets('guarda a lista recebida', (tester) async {
      sctm.areas = const [Area(id: 50, name: 'Restaurante novo')];
      await openHome(tester);
      expect(find.text('Restaurante novo'), findsOneWidget);
      expect(await SettingsRepository(settings).getAreas(), sctm.areas);
    });

    testWidgets('abre mesmo sem conseguir ler o aparelho', (tester) async {
      settings.fails = true;
      await openHome(tester);
      expect(find.text(fakeAreas.first.name), findsOneWidget);
      await press(tester, LogicalKeyboardKey.select);
      expect(find.text(AppTexts.turnstileUnderConstruction), findsOneWidget);
    });
  });

  testWidgets('SCTM cai e volta com a home aberta', (tester) async {
    await openHome(tester);
    final calls = sctm.areasCalls;

    sctm
      ..available = false
      ..areasError = const NetworkException();
    await tester.pump(const Duration(minutes: 1));
    await settle(tester);
    expect(find.text(AppTexts.contingency), findsOneWidget);
    expect(sctm.areasCalls, calls);

    // Atualizar durante a queda mantém os restaurantes na tela.
    await tester.tap(find.text(AppTexts.refresh));
    await settle(tester);
    expect(find.text(AppTexts.usingSavedRestaurants), findsOneWidget);
    expect(find.text(fakeAreas.first.name), findsOneWidget);

    sctm
      ..available = true
      ..areasError = null;
    await tester.pump(const Duration(minutes: 1));
    await settle(tester);
    expect(find.text(AppTexts.sctmActive), findsOneWidget);
    expect(find.text(AppTexts.usingSavedRestaurants), findsNothing);
  });

  group('refeições pendentes', () {
    testWidgets('conta só as não registradas', (tester) async {
      meals.stored = [
        fakeMeal(1),
        fakeMeal(2),
        fakeMeal(3, isSynced: true),
        fakeMeal(4),
      ];
      await openHome(tester);
      expect(find.text('3 refeições pendentes de registro'), findsOneWidget);
    });

    testWidgets('usa o singular para uma', (tester) async {
      meals.stored = [fakeMeal(1)];
      await openHome(tester);
      expect(find.text('1 refeição pendente de registro'), findsOneWidget);
    });

    testWidgets('falha de leitura não vira "tudo registrado"', (tester) async {
      meals.fails = true;
      await openHome(tester);
      expect(find.text(AppTexts.pendingMealsUnavailable), findsOneWidget);
      expect(find.text(AppTexts.allMealsRegistered), findsNothing);
    });

    testWidgets('registro ilegível não vira "tudo registrado"', (tester) async {
      meals.stored = [fakeMeal(1, isSynced: true), 'ilegível'];
      await openHome(tester);
      expect(find.text(AppTexts.pendingMealsUnavailable), findsOneWidget);
      expect(find.text(AppTexts.allMealsRegistered), findsNothing);
    });
  });

  testWidgets('abre o restaurante, salva e volta com o foco nele', (
    tester,
  ) async {
    await openHome(tester);
    await press(tester, LogicalKeyboardKey.arrowRight);
    await press(tester, LogicalKeyboardKey.select);
    expect(find.text(AppTexts.turnstileUnderConstruction), findsOneWidget);
    expect(find.text(fakeAreas[1].name), findsOneWidget);
    expect(await SettingsRepository(settings).getSelectedArea(), fakeAreas[1]);

    final calls = sctm.areasCalls;
    await press(tester, LogicalKeyboardKey.select);
    expect(find.text(AppTexts.chooseRestaurant), findsOneWidget);
    expect(hasFocus(tester, fakeAreas[1].name), isTrue);
    expect(sctm.areasCalls, calls + 1);
  });

  testWidgets('Sair pede confirmação; Voltar cancela', (tester) async {
    meals.stored = [fakeMeal(1)];
    await openHome(tester);
    await tester.tap(find.text(AppTexts.signOut));
    await settle(tester);
    expect(find.text(AppTexts.signOutQuestion), findsOneWidget);
    expect(find.text(AppTexts.signOutKeepsPending(1)), findsOneWidget);
    expect(hasFocus(tester, AppTexts.cancel), isTrue);

    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text(AppTexts.signOutQuestion), findsNothing);
    expect(hasFocus(tester, fakeAreas.first.name), isTrue);

    await tester.tap(find.text(AppTexts.signOut));
    await settle(tester);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.select);
    expect(find.text('tela de login'), findsOneWidget);
    expect(meals.stored, hasLength(1));
  });

  for (final orientation in ScreenOrientation.values) {
    testWidgets('setas chegam a tudo, ${orientation.name}', (tester) async {
      await save(fakeAreas.last);
      await openHome(tester, orientation: orientation);
      expect(hasFocus(tester, fakeAreas.last.name), isTrue);

      await press(tester, LogicalKeyboardKey.arrowLeft);
      expect(hasFocus(tester, fakeAreas[4].name), isTrue);

      await press(tester, LogicalKeyboardKey.arrowUp);
      expect(
        hasFocus(
          tester,
          fakeAreas[orientation == ScreenOrientation.landscape ? 1 : 2].name,
        ),
        isTrue,
      );

      // Desce dos cartões aos botões e percorre os três.
      for (var i = 0; i < 4; i++) {
        await press(tester, LogicalKeyboardKey.arrowDown);
      }
      for (var i = 0; i < 2; i++) {
        await press(tester, LogicalKeyboardKey.arrowLeft);
      }
      expect(hasFocus(tester, AppTexts.refresh), isTrue);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(hasFocus(tester, AppTexts.rotateScreen), isTrue);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(hasFocus(tester, AppTexts.signOut), isTrue);
      await press(tester, LogicalKeyboardKey.arrowUp);
      expect(hasFocus(tester, AppTexts.signOut), isFalse);
    });

    testWidgets('cabe com todos os avisos, ${orientation.name}', (
      tester,
    ) async {
      sctm
        ..available = false
        ..areasError = const NetworkException();
      session.groupsError = const NetworkException();
      meals.stored = [for (var i = 0; i < 120; i++) fakeMeal(i)];
      await openHome(
        tester,
        orientation: orientation,
        sinceLastCheck: const Duration(days: 27),
      );
      expect(find.text(AppTexts.sessionExpiring(3)), findsOneWidget);
      const screen = Rect.fromLTWH(0, 0, 960, 540);
      for (final element in find.byType(Text).evaluate()) {
        final rect = tester.getRect(find.byWidget(element.widget));
        expect(screen.contains(rect.topLeft), isTrue, reason: '$element');
        expect(screen.contains(rect.bottomRight), isTrue, reason: '$element');
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('rola até os restaurantes que não cabem, ${orientation.name}', (
      tester,
    ) async {
      sctm.areas = [
        for (var i = 1; i <= 15; i++) Area(id: 100 + i, name: 'Unidade $i'),
      ];
      await openHome(tester, orientation: orientation);
      for (var i = 0; i < 4; i++) {
        await press(tester, LogicalKeyboardKey.arrowDown);
      }
      final columns = orientation == ScreenOrientation.landscape ? 3 : 2;
      expect(hasFocus(tester, 'Unidade ${columns * 4 + 1}'), isTrue);
    });
  }
}
