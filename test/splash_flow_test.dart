import 'package:catracatv/app/catraca_tv_app.dart';
import 'package:catracatv/app/data/services/app_info_service.dart';
import 'package:catracatv/app/data/services/screen_orientation_service.dart';
import 'package:catracatv/app/data/settings/screen_orientation.dart';
import 'package:catracatv/app/data/settings/settings_repository.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'fakes.dart';

void main() {
  late ScreenOrientationService orientationService;

  Future<void> openApp(
    WidgetTester tester, {
    Size panel = const Size(1920, 1080),
    Duration loadingTime = Duration.zero,
    ScreenOrientation orientation = ScreenOrientation.portrait,
  }) async {
    tester.view.physicalSize = panel;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    addTearDown(Get.reset);

    orientationService = ScreenOrientationService(
      SettingsRepository(FakeSettingsProvider()),
    )..current.value = orientation;
    Get.put<ScreenOrientationService>(orientationService, permanent: true);
    Get.put<AppInfoService>(
      FakeAppInfoService(delay: loadingTime),
      permanent: true,
    );

    await tester.pumpWidget(const CatracaTvApp());
    await tester.pump(const Duration(milliseconds: 1));
  }

  Future<void> finishTransition(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('fica 2 segundos e abre o login', (tester) async {
    await openApp(tester);
    await tester.pump(const Duration(milliseconds: 1900));
    expect(find.text(AppTexts.appName), findsOneWidget);
    expect(find.text('v9.9.9'), findsOneWidget);
    expect(find.text(AppTexts.loginTitle), findsNothing);

    await tester.pump(const Duration(milliseconds: 200));
    await finishTransition(tester);
    expect(find.text(AppTexts.loginTitle), findsOneWidget);
    expect(find.text(AppTexts.universityRestaurant), findsNothing);
  });

  testWidgets('espera o carregamento que passa de 2 segundos', (tester) async {
    await openApp(tester, loadingTime: const Duration(seconds: 4));
    await tester.pump(const Duration(seconds: 3));
    expect(find.text(AppTexts.loginTitle), findsNothing);

    await tester.pump(const Duration(seconds: 1));
    await finishTransition(tester);
    expect(find.text(AppTexts.loginTitle), findsOneWidget);
  });

  testWidgets('botão Girar tela gira sem sair do login', (tester) async {
    await openApp(tester);
    await tester.pump(const Duration(seconds: 2));
    await finishTransition(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump(const Duration(seconds: 1));
    expect(
      orientationService.current.value,
      ScreenOrientation.portraitReversed,
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump(const Duration(seconds: 1));
    expect(orientationService.current.value, ScreenOrientation.landscape);
    expect(find.text(AppTexts.loginTitle), findsOneWidget);
  });

  for (final orientation in ScreenOrientation.values) {
    for (final panel in const [
      Size(1280, 720),
      Size(1920, 1080),
      Size(3840, 2160),
    ]) {
      testWidgets(
        'telas cabem em ${panel.width.toInt()} px, ${orientation.name}',
        (tester) async {
          await openApp(tester, panel: panel, orientation: orientation);
          final screen = Offset.zero & (panel / 2);

          void expectInside(String text) {
            final rect = tester.getRect(find.text(text));
            expect(screen.contains(rect.topLeft), isTrue, reason: text);
            expect(screen.contains(rect.bottomRight), isTrue, reason: text);
          }

          expectInside(AppTexts.appName);
          expectInside(AppTexts.universityRestaurant);
          expect(tester.takeException(), isNull);

          await tester.pump(const Duration(seconds: 2));
          await finishTransition(tester);
          expectInside(AppTexts.loginTitle);
          expectInside(AppTexts.rotateScreen);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
