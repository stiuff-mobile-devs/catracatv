import 'package:catracatv/app/data/services/screen_orientation_service.dart';
import 'package:catracatv/app/data/settings/screen_orientation.dart';
import 'package:catracatv/app/data/settings/settings_repository.dart';
import 'package:catracatv/app/modules/login/controller/login_controller.dart';
import 'package:catracatv/app/modules/login/controller/login_status.dart';
import 'package:catracatv/app/modules/login/ui/login_page.dart';
import 'package:catracatv/app/modules/login/ui/widgets/login_status_message.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:catracatv/app/ui/widgets/screen_rotator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'fakes.dart';

void main() {
  late LoginController controller;

  Future<void> openLogin(
    WidgetTester tester, {
    ScreenOrientation orientation = ScreenOrientation.portrait,
    LoginStatus status = LoginStatus.waitingApproval,
  }) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    addTearDown(Get.reset);

    controller = LoginController(
      ScreenOrientationService(SettingsRepository(FakeSettingsProvider())),
    )..status.value = status;
    Get.put<LoginController>(controller);

    await tester.pumpWidget(
      MaterialApp(
        builder: (_, child) => ScreenRotator(
          quarterTurns: orientation.quarterTurns,
          child: child!,
        ),
        home: const LoginPage(),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  void expectFocusOn(WidgetTester tester, String label) {
    expect(
      Focus.of(tester.element(find.text(label))).hasPrimaryFocus,
      isTrue,
      reason: 'foco em "$label"',
    );
  }

  for (final orientation in ScreenOrientation.values) {
    for (final status in LoginStatus.values) {
      testWidgets('${status.name} cabe na tela, ${orientation.name}', (
        tester,
      ) async {
        await openLogin(tester, orientation: orientation, status: status);

        expect(tester.takeException(), isNull);
        expect(find.text(LoginStatusMessage.textFor(status)), findsOneWidget);
        expect(
          find.byType(QrImageView),
          status == LoginStatus.waitingApproval ? findsOneWidget : findsNothing,
        );

        const screen = Rect.fromLTWH(0, 0, 960, 540);
        for (final element in find.byType(Text).evaluate()) {
          final rect = tester.getRect(find.byWidget(element.widget));
          final text = (element.widget as Text).data;
          expect(screen.contains(rect.topLeft), isTrue, reason: text);
          expect(screen.contains(rect.bottomRight), isTrue, reason: text);
        }
      });
    }

    testWidgets('setas percorrem os botões, ${orientation.name}', (
      tester,
    ) async {
      await openLogin(
        tester,
        orientation: orientation,
        status: LoginStatus.offline,
      );
      expectFocusOn(tester, AppTexts.tryAgain);
      await press(tester, LogicalKeyboardKey.arrowDown);
      expectFocusOn(tester, AppTexts.signInManually);
      await press(tester, LogicalKeyboardKey.arrowDown);
      expectFocusOn(tester, AppTexts.rotateScreen);
      await press(tester, LogicalKeyboardKey.arrowUp);
      expectFocusOn(tester, AppTexts.signInManually);
    });
  }

  testWidgets('o foco acompanha o botão de tentar de novo', (tester) async {
    await openLogin(tester);
    expectFocusOn(tester, AppTexts.signInManually);

    controller.status.value = LoginStatus.codeExpired;
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expectFocusOn(tester, AppTexts.generateNewCode);

    await press(tester, LogicalKeyboardKey.select);
    expect(controller.status.value, LoginStatus.waitingApproval);
    expectFocusOn(tester, AppTexts.signInManually);
  });

  testWidgets('código vencido some da tela', (tester) async {
    await openLogin(tester);
    expect(find.text(controller.userCode), findsOneWidget);

    controller.status.value = LoginStatus.codeExpired;
    await tester.pump();
    expect(find.text(controller.userCode), findsNothing);
  });
}
