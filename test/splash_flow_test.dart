import 'package:catracatv/app/catraca_tv_app.dart';
import 'package:catracatv/app/data/network/network_guard.dart';
import 'package:catracatv/app/data/services/app_info_service.dart';
import 'package:catracatv/app/data/services/screen_orientation_service.dart';
import 'package:catracatv/app/data/services/session_service.dart';
import 'package:catracatv/app/data/session/operator_session.dart';
import 'package:catracatv/app/data/settings/screen_orientation.dart';
import 'package:catracatv/app/data/settings/settings_repository.dart';
import 'package:catracatv/app/modules/login/controller/login_status.dart';
import 'package:catracatv/app/modules/login/ui/widgets/login_status_message.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fakes.dart';

void main() {
  late ScreenOrientationService orientationService;
  late FakeSessionRepository sessionRepository;

  Future<void> openApp(
    WidgetTester tester, {
    Size panel = const Size(1920, 1080),
    Duration loadingTime = Duration.zero,
    ScreenOrientation orientation = ScreenOrientation.portrait,
    OperatorSession? savedSession,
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

    sessionRepository = FakeSessionRepository()..saved = savedSession;
    Get.put<SessionService>(SessionService(sessionRepository), permanent: true);
    Get.put<http.Client>(
      MockClient((_) async => throw http.ClientException('sem rede')),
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

  group('com sessão salva', () {
    final recent = DateTime.now().subtract(const Duration(days: 2));

    Future<void> leaveSplash(WidgetTester tester) async {
      await tester.pump(const Duration(seconds: 2));
      await finishTransition(tester);
    }

    testWidgets('abre a home e renova a confirmação', (tester) async {
      await openApp(tester, savedSession: fakeSession(lastVerifiedAt: recent));
      await leaveSplash(tester);

      expect(find.text(AppTexts.homeUnderConstruction), findsOneWidget);
      expect(sessionRepository.saved!.lastVerifiedAt.isAfter(recent), isTrue);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('quem deixou de ser operador volta ao login', (tester) async {
      await openApp(tester, savedSession: fakeSession(lastVerifiedAt: recent));
      sessionRepository.groups = const [];
      await leaveSplash(tester);
      await finishTransition(tester);

      expect(
        find.text(LoginStatusMessage.textFor(LoginStatus.notAllowed)),
        findsOneWidget,
      );
      expect(sessionRepository.saved, isNull);
    });

    testWidgets('sair pede confirmação, com o foco em cancelar', (
      tester,
    ) async {
      await openApp(tester, savedSession: fakeSession(lastVerifiedAt: recent));
      await leaveSplash(tester);

      Future<void> press(LogicalKeyboardKey key) async {
        await tester.sendKeyEvent(key);
        await finishTransition(tester);
      }

      await press(LogicalKeyboardKey.arrowDown);
      await press(LogicalKeyboardKey.select);
      expect(find.text(AppTexts.signOutQuestion), findsOneWidget);
      expect(
        Focus.of(tester.element(find.text(AppTexts.cancel))).hasPrimaryFocus,
        isTrue,
      );

      await press(LogicalKeyboardKey.arrowDown);
      await press(LogicalKeyboardKey.select);
      expect(find.text(AppTexts.loginTitle), findsOneWidget);
      expect(sessionRepository.saved, isNull);
    });
  });

  for (final orientation in ScreenOrientation.values) {
    testWidgets('home com aviso cabe na tela, ${orientation.name}', (
      tester,
    ) async {
      await openApp(
        tester,
        orientation: orientation,
        savedSession: fakeSession(
          lastVerifiedAt: DateTime.now().subtract(const Duration(days: 27)),
        ),
      );
      sessionRepository.groupsError = const NetworkException();
      await tester.pump(const Duration(seconds: 2));
      await finishTransition(tester);

      expect(find.text(AppTexts.sessionExpiring(3)), findsOneWidget);
      const screen = Rect.fromLTWH(0, 0, 960, 540);
      for (final element in find.byType(Text).evaluate()) {
        final rect = tester.getRect(find.byWidget(element.widget));
        expect(screen.contains(rect.topLeft), isTrue);
        expect(screen.contains(rect.bottomRight), isTrue);
      }
      expect(tester.takeException(), isNull);
    });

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
