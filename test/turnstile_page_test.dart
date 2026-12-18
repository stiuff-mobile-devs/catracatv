import 'package:catracatv/app/data/settings/screen_orientation.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';
import 'home_harness.dart';

void main() {
  late HomeHarness app;

  setUp(() => app = HomeHarness());

  Future<void> openTurnstile(
    WidgetTester tester, {
    int area = 0,
    ScreenOrientation orientation = ScreenOrientation.portrait,
  }) async {
    await app.open(tester, orientation: orientation);
    await tester.tap(find.text(fakeAreas[area].name));
    await settle(tester);
    expect(find.text(AppTexts.refreshMenu), findsOneWidget);
  }

  DateTime today(int hour) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, hour);
  }

  testWidgets('mostra o cardápio do próximo turno', (tester) async {
    final tomorrow = today(11).add(const Duration(days: 1));
    app.menu.document = fakeMenuDocument({
      'gr': [tomorrow],
    });
    await openTurnstile(tester);
    expect(find.text(AppTexts.menuTitle(lunch: true)), findsOneWidget);
    expect(find.textContaining(AppTexts.tomorrow), findsOneWidget);
    expect(find.text('Prato de teste'), findsOneWidget);
    expect(find.text(AppTexts.salad2), findsNothing);
    expect(find.text(AppTexts.notes), findsNothing);
  });

  testWidgets('sem cardápio novo, mostra o último publicado', (tester) async {
    app.menu.latest = [
      fakeMenuFields(DateTime(2026, 12, 12, 17), campus: 'gr'),
    ];
    await openTurnstile(tester);
    expect(find.text(AppTexts.menuTitle(lunch: false)), findsOneWidget);
    expect(
      find.text('${AppTexts.latestPublishedMenu} · sábado, 12/12'),
      findsOneWidget,
    );
  });

  testWidgets('Coluni: cardápio indisponível, sem buscar', (tester) async {
    await openTurnstile(tester, area: 5);
    expect(find.text(AppTexts.menuUnavailable), findsOneWidget);
  });

  testWidgets('sem internet, mostra a cópia guardada', (tester) async {
    app.menu.document = fakeMenuDocument({
      'gr': [today(11).add(const Duration(days: 1))],
    });
    await openTurnstile(tester);
    await tester.binding.handlePopRoute();
    await settle(tester);

    app.menu.error = Exception('sem internet');
    await tester.tap(find.text(fakeAreas.first.name));
    await settle(tester);
    await tester.tap(find.text(AppTexts.refreshMenu));
    await settle(tester);
    expect(find.text('Prato de teste'), findsOneWidget);
  });

  testWidgets('o botão atualiza na hora', (tester) async {
    await openTurnstile(tester);
    expect(app.menu.documentCalls, 1);
    await tester.tap(find.text(AppTexts.refreshMenu));
    await settle(tester);
    expect(app.menu.documentCalls, 2);
  });

  testWidgets('entrar no RU tenta atualizar na hora', (tester) async {
    await openTurnstile(tester);
    await tester.binding.handlePopRoute();
    await settle(tester);
    await tester.tap(find.text(fakeAreas.first.name));
    await settle(tester);
    expect(app.menu.documentCalls, 2);
  });

  for (final orientation in ScreenOrientation.values) {
    testWidgets('cardápio longo cabe, ${orientation.name}', (tester) async {
      final long = 'Prato com um nome muito comprido ' * 6;
      app.menu.document = {
        'refeicoes': {
          'gr': {
            'x': {
              ...fakeMenuFields(today(11).add(const Duration(days: 1))),
              'main': long,
              'observ': 'Observação de teste ' * 8,
            },
          },
        },
      };
      await openTurnstile(tester, orientation: orientation);
      expectTextsOnScreen(tester);
      expect(await reachableByArrows(tester), {
        AppTexts.back,
        AppTexts.refreshMenu,
        AppTexts.settings,
      });
    });
  }

  testWidgets('Voltar retorna à home', (tester) async {
    await openTurnstile(tester);
    await press(tester, LogicalKeyboardKey.select);
    expect(find.text(AppTexts.chooseRestaurant), findsOneWidget);
  });
}
