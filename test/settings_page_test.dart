import 'dart:async';
import 'dart:io';

import 'package:catracatv/app/data/network/network_guard.dart';
import 'package:catracatv/app/data/settings/screen_orientation.dart';
import 'package:catracatv/app/modules/login/controller/login_controller.dart';
import 'package:catracatv/app/modules/login/data/device_code.dart';
import 'package:catracatv/app/modules/settings/ui/widgets/orientation_section.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'fakes.dart';
import 'home_harness.dart';

void main() {
  late HomeHarness app;

  // A fonte padrão dos testes é bem mais larga que a da TV.
  setUpAll(() async {
    final fonts =
        '${Platform.environment['FLUTTER_ROOT']}'
        '/bin/cache/artifacts/material_fonts';
    final roboto = FontLoader('Roboto');
    for (final name in ['roboto-regular.ttf', 'roboto-bold.ttf']) {
      roboto.addFont(
        File('$fonts/$name').readAsBytes().then(ByteData.sublistView),
      );
    }
    await roboto.load();
  });

  setUp(() => app = HomeHarness());

  Future<void> openSettings(
    WidgetTester tester, {
    ScreenOrientation orientation = ScreenOrientation.portrait,
    int daysWithoutCheck = 0,
  }) async {
    await app.open(
      tester,
      orientation: orientation,
      sinceLastCheck: Duration(days: daysWithoutCheck),
    );
    await tester.tap(find.text(AppTexts.settings));
    await settle(tester);
    expect(find.text(AppTexts.screenOrientation), findsOneWidget);
  }

  // Rola antes de tocar: a lista pode ser maior que a tela.
  Future<void> tapOn(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await settle(tester);
    await tester.tap(find.text(text));
    await settle(tester);
  }

  // O login fica esperando aprovação: encerra a espera antes do fim do teste.
  Future<void> closeLogin(WidgetTester tester) async {
    await Get.delete<LoginController>(force: true);
    await tester.pump(const Duration(seconds: 10));
  }

  testWidgets('mostra operador, e-mail, situação e versão', (tester) async {
    await openSettings(tester);
    expect(find.text('Maria Exemplo'), findsOneWidget);
    expect(find.text('maria.exemplo@id.uff.br'), findsOneWidget);
    expect(find.text(AppTexts.internetConnected), findsOneWidget);
    expect(find.text(AppTexts.sctmActive), findsOneWidget);
    expect(find.text(AppTexts.allMealsRegistered), findsOneWidget);
    expect(find.text(AppTexts.sessionOk), findsOneWidget);
    expect(find.text(AppTexts.version('9.9.9')), findsOneWidget);
  });

  group('orientação', () {
    for (final from in ScreenOrientation.values) {
      for (final to in ScreenOrientation.values) {
        testWidgets('de ${from.name} para ${to.name}', (tester) async {
          await openSettings(tester, orientation: from);
          expect(hasFocus(tester, OrientationSection.labelFor(from)), isTrue);
          // Passa por outro botão, que não pode ficar com o foco depois.
          await press(tester, LogicalKeyboardKey.arrowDown);

          await tapOn(tester, OrientationSection.labelFor(to));
          expect(app.orientation.current.value, to);
          expect(await app.settingsRepository.getOrientation(), to);
          expect(hasFocus(tester, OrientationSection.labelFor(to)), isTrue);
        });
      }
    }

    testWidgets('gira mesmo sem conseguir salvar', (tester) async {
      await openSettings(tester);
      app.settings.fails = true;
      await tapOn(tester, AppTexts.landscape);
      expect(app.orientation.current.value, ScreenOrientation.landscape);
      expect(tester.takeException(), isNull);
    });
  });

  group('situação do aparelho', () {
    testWidgets('sem internet', (tester) async {
      app.internet.connected = false;
      app.sctm
        ..available = false
        ..areasError = const NetworkException();
      await openSettings(tester);
      expect(find.text(AppTexts.noInternet), findsOneWidget);
      expect(find.text(AppTexts.sctmNotResponding), findsOneWidget);
    });

    testWidgets('erro no teste de internet conta como sem internet', (
      tester,
    ) async {
      app.internet.error = Exception('falha simulada');
      await openSettings(tester);
      expect(find.text(AppTexts.noInternet), findsOneWidget);
    });

    testWidgets('SCTM no ar, mas sem enviar os restaurantes', (tester) async {
      app.sctm.areas = const [];
      await openSettings(tester);
      expect(find.text(AppTexts.internetConnected), findsOneWidget);
      expect(find.text(AppTexts.sctmWithoutRestaurants), findsOneWidget);
    });

    testWidgets('Conferir agora atualiza esta tela e a home', (tester) async {
      await openSettings(tester);
      app.internet.connected = false;
      app.sctm
        ..available = false
        ..areasError = const NetworkException();
      app.meals.stored = [fakeMeal(1), fakeMeal(2)];
      await tapOn(tester, AppTexts.checkNow);
      expect(find.text(AppTexts.noInternet), findsOneWidget);
      expect(find.text(AppTexts.pendingMeals(2)), findsOneWidget);

      await tapOn(tester, AppTexts.back);
      expect(find.text(AppTexts.chooseRestaurant), findsOneWidget);
      expect(find.text(AppTexts.contingency), findsOneWidget);
      expect(find.text(AppTexts.pendingMeals(2)), findsOneWidget);
    });

    testWidgets('a internet que volta aparece em até 1 minuto', (tester) async {
      app.internet.connected = false;
      await openSettings(tester);
      app.internet.connected = true;
      await tester.pump(const Duration(minutes: 1));
      await settle(tester);
      expect(find.text(AppTexts.internetConnected), findsOneWidget);
    });
  });

  group('acesso do operador', () {
    final offline = {
      0: AppTexts.renewalPending,
      24: AppTexts.renewalPending,
      25: AppTexts.sessionExpiring(5),
      29: AppTexts.sessionExpiring(1),
      30: AppTexts.sessionExpiring(0),
    };
    offline.forEach((days, text) {
      testWidgets('$days dias sem conseguir renovar', (tester) async {
        app.session.groupsError = const NetworkException();
        await openSettings(tester, daysWithoutCheck: days);
        expect(find.text(text), findsOneWidget);
        expect(find.text(AppTexts.sessionOk), findsNothing);
        expect(find.text(AppTexts.signInAgain), findsNothing);
      });
    });

    testWidgets('Conferir agora renova sem pedir login', (tester) async {
      app.session.groupsError = const NetworkException();
      await openSettings(tester, daysWithoutCheck: 27);
      final answer = Completer<void>();
      app.session
        ..groupsError = null
        ..groupsDelay = answer.future;
      await tapOn(tester, AppTexts.checkNow);
      expect(find.text(AppTexts.renewingSession), findsOneWidget);

      answer.complete();
      await settle(tester);
      expect(find.text(AppTexts.sessionOk), findsOneWidget);
    });

    testWidgets('Conferir agora tira quem deixou de ser operador', (
      tester,
    ) async {
      await openSettings(tester);
      app.session.groups = const [];
      await tapOn(tester, AppTexts.checkNow);
      expect(find.text(AppTexts.loginTitle), findsOneWidget);
      await closeLogin(tester);
    });

    testWidgets('conta desconectada: entra de novo ou desiste', (tester) async {
      app.session.user = null;
      await openSettings(tester);
      expect(find.text(AppTexts.signInAgainMessage), findsOneWidget);

      await tapOn(tester, AppTexts.signInAgain);
      expect(find.text(AppTexts.loginTitle), findsOneWidget);
      expect(app.sessionService.current.value, isNotNull);

      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.text(AppTexts.signInAgain), findsOneWidget);

      app.session.user = FakeSessionRepository().user;
      await tapOn(tester, AppTexts.signInAgain);
      // No login, "Configurações" volta para a tela que já estava aberta.
      await tapOn(tester, AppTexts.settings);
      expect(find.text(AppTexts.signInAgain), findsOneWidget);
      await tapOn(tester, AppTexts.signInAgain);
      await tapOn(tester, AppTexts.signInManually);
      expect(find.text(AppTexts.chooseRestaurant), findsOneWidget);

      // A home nova continua viva e funcionando depois da troca.
      final calls = app.sctm.areasCalls;
      await tapOn(tester, AppTexts.refresh);
      expect(app.sctm.areasCalls, calls + 1);
      await tapOn(tester, AppTexts.settings);
      expect(find.text(AppTexts.sessionOk), findsOneWidget);
      app.internet.connected = false;
      await tester.pump(const Duration(minutes: 1));
      await settle(tester);
      expect(find.text(AppTexts.noInternet), findsOneWidget);
    });
  });

  testWidgets('operador removido volta ao login com a tela aberta', (
    tester,
  ) async {
    await openSettings(tester);
    app.session.groups = const [];
    await tester.pump(const Duration(hours: 6));
    await settle(tester);
    expect(find.text(AppTexts.loginTitle), findsOneWidget);
    await closeLogin(tester);
  });

  testWidgets('Sair: Voltar e Cancelar desistem; confirmar sai', (
    tester,
  ) async {
    app.meals.stored = [fakeMeal(1)];
    await openSettings(tester);

    Future<void> askToLeave() async {
      await tapOn(tester, AppTexts.signOut);
      expect(find.text(AppTexts.signOutQuestion), findsOneWidget);
      expect(find.text(AppTexts.signOutKeepsPending(1)), findsOneWidget);
      expect(hasFocus(tester, AppTexts.cancel), isTrue);
    }

    await askToLeave();
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text(AppTexts.screenOrientation), findsOneWidget);
    expect(hasFocus(tester, AppTexts.portrait), isTrue);

    await askToLeave();
    await press(tester, LogicalKeyboardKey.select);
    expect(find.text(AppTexts.screenOrientation), findsOneWidget);

    await askToLeave();
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.select);
    expect(find.text(AppTexts.loginTitle), findsOneWidget);
    expect(app.session.saved, isNull);
    expect(app.meals.stored, hasLength(1));

    // Fora da conta, nada mais é conferido.
    final calls = app.sctm.areasCalls;
    app.sctm.areas = const [];
    await tester.pump(const Duration(minutes: 5));
    expect(app.sctm.areasCalls, calls);
  });

  testWidgets('sem pendentes, a confirmação não fala delas', (tester) async {
    await openSettings(tester);
    await tapOn(tester, AppTexts.signOut);
    expect(find.textContaining('pendente'), findsNothing);
  });

  testWidgets('Voltar do controle volta à home', (tester) async {
    await openSettings(tester);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text(AppTexts.chooseRestaurant), findsOneWidget);
  });

  for (final orientation in ScreenOrientation.values) {
    testWidgets('setas chegam a tudo, ${orientation.name}', (tester) async {
      app.session.user = null;
      await openSettings(tester, orientation: orientation);
      expect(await reachableByArrows(tester), {
        AppTexts.portrait,
        AppTexts.portraitReversed,
        AppTexts.landscape,
        AppTexts.opensDirectly(true),
        AppTexts.checkNow,
        AppTexts.keepsAwake(true),
        AppTexts.signInAgain,
        AppTexts.signOut,
        AppTexts.back,
      });
    });

    for (final withWarnings in [false, true]) {
      testWidgets('cabe sem rolar, ${orientation.name}, '
          '${withWarnings ? 'com todos os avisos' : 'uso normal'}', (
        tester,
      ) async {
        if (withWarnings) {
          app.internet.connected = false;
          app.sctm
            ..areas = const []
            ..serverTime = () => DateTime(2020);
          app.meals.fails = true;
          app.session.user = null;
        }
        await openSettings(tester, orientation: orientation);
        expectTextsOnScreen(tester);
        final list = tester.state<ScrollableState>(
          find.byType(Scrollable).last,
        );
        expect(list.position.maxScrollExtent, 0);
        if (withWarnings) {
          expect(find.text(AppTexts.clockWrongTime), findsOneWidget);
          expect(find.text(AppTexts.signInAgainMessage), findsOneWidget);
        }
      });
    }
  }

  testWidgets('abre da catraca e Voltar retorna a ela', (tester) async {
    await app.open(tester);
    await press(tester, LogicalKeyboardKey.select);
    expect(find.text(AppTexts.turnstileUnderConstruction), findsOneWidget);
    await tapOn(tester, AppTexts.settings);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text(AppTexts.turnstileUnderConstruction), findsOneWidget);
  });

  group('ligar direto na catraca', () {
    testWidgets('fica salvo', (tester) async {
      await openSettings(tester);
      await tapOn(tester, AppTexts.opensDirectly(true));
      expect(find.text(AppTexts.opensDirectly(false)), findsOneWidget);
      expect(await app.settingsRepository.getOpensTurnstileDirectly(), isFalse);
    });
  });

  group('tela sempre ligada', () {
    testWidgets('vem ligada; desligar aplica e salva', (tester) async {
      await app.awake.load();
      expect(app.awakeProvider.applied, [true]);
      await openSettings(tester);
      await tapOn(tester, AppTexts.keepsAwake(true));
      expect(app.awakeProvider.applied, [true, false]);
      expect(find.text(AppTexts.keepsAwake(false)), findsOneWidget);
      expect(await app.settingsRepository.getKeepsScreenAwake(), isFalse);
    });

    testWidgets('falha não trava o app', (tester) async {
      app.awakeProvider.fails = true;
      app.settings.fails = true;
      await app.awake.load();
      await openSettings(tester);
      await tapOn(tester, AppTexts.keepsAwake(true));
      expect(tester.takeException(), isNull);
    });
  });

  group('data e hora', () {
    DateTime Function() shifted(Duration by) =>
        () => DateTime.now().add(by);

    testWidgets('certa, com diferença pequena', (tester) async {
      app.sctm.serverTime = shifted(const Duration(seconds: 90));
      await openSettings(tester);
      expect(find.textContaining(AppTexts.clockOk), findsOneWidget);
    });

    for (final minutes in [3, -3]) {
      testWidgets('errada em $minutes minutos', (tester) async {
        app.sctm.serverTime = shifted(Duration(minutes: minutes));
        await openSettings(tester);
        expect(find.text(AppTexts.clockWrongTime), findsOneWidget);
      });
    }

    testWidgets('fuso errado', (tester) async {
      app.timeZoneOffset = Duration.zero;
      await openSettings(tester);
      expect(find.text(AppTexts.clockWrongTimeZone), findsOneWidget);
    });

    testWidgets('sem resposta, não diz que está certa', (tester) async {
      app.sctm.statusFails = true;
      await openSettings(tester);
      expect(find.textContaining(AppTexts.clockUnknown), findsOneWidget);
      expect(find.textContaining(AppTexts.clockOk), findsNothing);
    });
  });

  group('aberta pelo login', () {
    testWidgets('só orientação e versão, e o QR code continua', (tester) async {
      await app.open(tester, signedIn: false);
      expect(find.text(fakeDeviceCode.userCode), findsOneWidget);
      await tapOn(tester, AppTexts.settings);

      expect(find.text(AppTexts.screenOrientation), findsOneWidget);
      expect(find.text(AppTexts.version('9.9.9')), findsOneWidget);
      for (final hidden in [
        AppTexts.behavior,
        AppTexts.deviceStatus,
        AppTexts.operator,
        AppTexts.signOut,
      ]) {
        expect(find.text(hidden), findsNothing);
      }

      await tapOn(tester, AppTexts.landscape);
      expect(app.orientation.current.value, ScreenOrientation.landscape);
      await tapOn(tester, AppTexts.back);
      expect(find.text(fakeDeviceCode.userCode), findsOneWidget);
      expect(app.login.codeCalls, 1);
      await closeLogin(tester);
    });

    testWidgets('QR aprovado com ela aberta vai para a home', (tester) async {
      await app.open(tester, signedIn: false);
      await tapOn(tester, AppTexts.settings);
      app.login.polls.add(const DeviceApproved('token-google-teste'));
      await tester.pump(const Duration(seconds: 6));
      await settle(tester);
      expect(find.text(AppTexts.chooseRestaurant), findsOneWidget);
      await tapOn(tester, AppTexts.settings);
      expect(find.text(AppTexts.sessionOk), findsOneWidget);
    });
  });
}
