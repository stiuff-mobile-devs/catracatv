import 'package:catracatv/app/data/network/network_guard.dart';
import 'package:catracatv/app/data/sctm/area.dart';
import 'package:catracatv/app/data/settings/screen_orientation.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';
import 'home_harness.dart';

void main() {
  late HomeHarness app;

  setUp(() => app = HomeHarness());

  testWidgets('mostra operador, SCTM, pendentes e restaurantes', (
    tester,
  ) async {
    await app.open(tester);

    expect(find.text('Olá, Maria Exemplo'), findsOneWidget);
    expect(find.textContaining('@id.uff.br'), findsNothing);
    expect(find.text(AppTexts.sctmActive), findsOneWidget);
    expect(find.text(AppTexts.allMealsRegistered), findsOneWidget);
    expect(find.text(AppTexts.usingSavedRestaurants), findsNothing);
    for (final area in fakeAreas) {
      expect(find.text(area.name), findsOneWidget);
    }
    expect(hasFocus(tester, fakeAreas.first.name), isTrue);
    expect(app.sctm.receivedToken, 'token-teste');
  });

  group('lista de restaurantes', () {
    testWidgets('usa a salva quando o SCTM falha', (tester) async {
      await app.settingsRepository.saveAreas(const [
        Area(id: 99, name: 'Restaurante salvo'),
      ]);
      app.sctm
        ..available = false
        ..areasError = const NetworkException();
      await app.open(tester);

      expect(find.text('Restaurante salvo'), findsOneWidget);
      expect(find.text(AppTexts.contingency), findsOneWidget);
      expect(find.text(AppTexts.usingSavedRestaurants), findsOneWidget);
    });

    testWidgets('usa a fixa quando nunca houve resposta', (tester) async {
      app.sctm.areasError = const NetworkException();
      await app.open(tester);
      for (final area in fallbackAreas) {
        expect(find.text(area.name), findsOneWidget);
      }
    });

    testWidgets('lista vazia do SCTM é contingência, mesmo no ar', (
      tester,
    ) async {
      app.sctm.areas = const [];
      await app.open(tester);
      expect(find.text(AppTexts.contingency), findsOneWidget);
      expect(find.text(AppTexts.usingSavedRestaurants), findsOneWidget);
      expect(find.text(fallbackAreas.first.name), findsOneWidget);
    });

    testWidgets('guarda a lista recebida', (tester) async {
      app.sctm.areas = const [Area(id: 50, name: 'Restaurante novo')];
      await app.open(tester);
      expect(find.text('Restaurante novo'), findsOneWidget);
      expect(await app.settingsRepository.getAreas(), app.sctm.areas);
    });

    testWidgets('abre mesmo sem conseguir ler o aparelho', (tester) async {
      app.settings.fails = true;
      await app.open(tester);
      expect(find.text(fakeAreas.first.name), findsOneWidget);
      await press(tester, LogicalKeyboardKey.select);
      expect(find.text(AppTexts.turnstileUnderConstruction), findsOneWidget);
    });
  });

  testWidgets('SCTM cai e volta com a home aberta', (tester) async {
    await app.open(tester);
    final calls = app.sctm.areasCalls;

    app.sctm
      ..available = false
      ..areasError = const NetworkException();
    await tester.pump(const Duration(minutes: 1));
    await settle(tester);
    expect(find.text(AppTexts.contingency), findsOneWidget);
    expect(app.sctm.areasCalls, calls);

    // Atualizar durante a queda mantém os restaurantes na tela.
    await tester.tap(find.text(AppTexts.refresh));
    await settle(tester);
    expect(find.text(AppTexts.usingSavedRestaurants), findsOneWidget);
    expect(find.text(fakeAreas.first.name), findsOneWidget);

    app.sctm
      ..available = true
      ..areasError = null;
    await tester.pump(const Duration(minutes: 1));
    await settle(tester);
    expect(find.text(AppTexts.sctmActive), findsOneWidget);
    expect(find.text(AppTexts.usingSavedRestaurants), findsNothing);
  });

  group('refeições pendentes', () {
    testWidgets('conta só as não registradas', (tester) async {
      app.meals.stored = [
        fakeMeal(1),
        fakeMeal(2),
        fakeMeal(3, isSynced: true),
        fakeMeal(4),
      ];
      await app.open(tester);
      expect(find.text('3 refeições pendentes de registro'), findsOneWidget);
    });

    testWidgets('usa o singular para uma', (tester) async {
      app.meals.stored = [fakeMeal(1)];
      await app.open(tester);
      expect(find.text('1 refeição pendente de registro'), findsOneWidget);
    });

    testWidgets('falha de leitura não vira "tudo registrado"', (tester) async {
      app.meals.fails = true;
      await app.open(tester);
      expect(find.text(AppTexts.pendingMealsUnavailable), findsOneWidget);
      expect(find.text(AppTexts.allMealsRegistered), findsNothing);
    });

    testWidgets('registro ilegível não vira "tudo registrado"', (tester) async {
      app.meals.stored = [fakeMeal(1, isSynced: true), 'ilegível'];
      await app.open(tester);
      expect(find.text(AppTexts.pendingMealsUnavailable), findsOneWidget);
      expect(find.text(AppTexts.allMealsRegistered), findsNothing);
    });
  });

  testWidgets('abre o restaurante, salva e volta com o foco nele', (
    tester,
  ) async {
    await app.open(tester);
    await press(tester, LogicalKeyboardKey.arrowRight);
    await press(tester, LogicalKeyboardKey.select);
    expect(find.text(AppTexts.turnstileUnderConstruction), findsOneWidget);
    expect(find.text(fakeAreas[1].name), findsOneWidget);
    expect(await app.settingsRepository.getSelectedArea(), fakeAreas[1]);

    final calls = app.sctm.areasCalls;
    await press(tester, LogicalKeyboardKey.select);
    expect(find.text(AppTexts.chooseRestaurant), findsOneWidget);
    expect(hasFocus(tester, fakeAreas[1].name), isTrue);
    expect(app.sctm.areasCalls, calls + 1);
  });

  for (final orientation in ScreenOrientation.values) {
    testWidgets('setas chegam a tudo, ${orientation.name}', (tester) async {
      await app.settingsRepository.saveSelectedArea(fakeAreas.last);
      await app.open(tester, orientation: orientation);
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

      expect(await reachableByArrows(tester), {
        for (final area in fakeAreas) area.name,
        AppTexts.refresh,
        AppTexts.settings,
      });
    });

    testWidgets('cabe com todos os avisos, ${orientation.name}', (
      tester,
    ) async {
      app.sctm
        ..available = false
        ..areasError = const NetworkException();
      app.session.groupsError = const NetworkException();
      app.meals.stored = [for (var i = 0; i < 120; i++) fakeMeal(i)];
      await app.open(
        tester,
        orientation: orientation,
        sinceLastCheck: const Duration(days: 27),
      );
      expect(find.text(AppTexts.sessionExpiring(3)), findsOneWidget);
      expectTextsOnScreen(tester);
    });

    testWidgets('rola até os restaurantes que não cabem, ${orientation.name}', (
      tester,
    ) async {
      app.sctm.areas = [
        for (var i = 1; i <= 15; i++) Area(id: 100 + i, name: 'Unidade $i'),
      ];
      await app.open(tester, orientation: orientation);
      for (var i = 0; i < 4; i++) {
        await press(tester, LogicalKeyboardKey.arrowDown);
      }
      final columns = orientation == ScreenOrientation.landscape ? 3 : 2;
      expect(hasFocus(tester, 'Unidade ${columns * 4 + 1}'), isTrue);
    });
  }
}
