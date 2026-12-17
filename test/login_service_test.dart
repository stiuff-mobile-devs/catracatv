import 'package:catracatv/app/data/network/network_guard.dart';
import 'package:catracatv/app/data/services/session_service.dart';
import 'package:catracatv/app/data/session/operator_groups_provider.dart';
import 'package:catracatv/app/modules/login/data/device_code.dart';
import 'package:catracatv/app/modules/login/data/device_login_provider.dart';
import 'package:catracatv/app/modules/login/data/google_account_provider.dart';
import 'package:catracatv/app/modules/login/data/login_failure.dart';
import 'package:catracatv/app/modules/login/data/login_repository.dart';
import 'package:catracatv/app/modules/login/services/login_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fakes.dart';

class _NoGoogleAccount implements GoogleAccountProvider {
  @override
  Future<String?> requestIdToken() async => null;

  @override
  Future<void> signOut() async {}
}

Matcher _failsWith(LoginFailure failure) =>
    throwsA(isA<LoginException>().having((e) => e.failure, 'failure', failure));

void main() {
  group('LoginService', () {
    late FakeLoginRepository repository;
    late SessionService session;
    late LoginService service;

    setUp(() {
      repository = FakeLoginRepository();
      session = SessionService(FakeSessionRepository());
      service = LoginService(repository, session, missingConfig: const []);
    });

    // testWidgets controla o tempo: as esperas não são reais.
    Future<Object?> run(WidgetTester tester, Duration duration) async {
      Object? result = 'em andamento';
      service
          .signInWithDevice(onCode: (_) {}, onApproved: () {})
          .then<Object?>(
            (_) => result = null,
            onError: (Object e) => result = e,
          );
      for (var i = 0; i < duration.inSeconds; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      return result;
    }

    testWidgets('espera a aprovação e entra', (tester) async {
      repository.polls.addAll([
        const DevicePending(),
        const DeviceApproved('token'),
      ]);
      expect(await run(tester, const Duration(seconds: 11)), isNull);
      expect(session.current.value, isNotNull);
    });

    testWidgets('pergunta menos quando o Google pede', (tester) async {
      repository.polls.add(const DevicePending(slowDown: true));
      await run(tester, const Duration(seconds: 14));
      expect(repository.pollCalls, 1);
      await tester.pump(const Duration(seconds: 2));
      expect(repository.pollCalls, 2);
      service.cancel();
      await tester.pump(const Duration(seconds: 10));
    });

    testWidgets('queda da internet no meio não perde o código', (tester) async {
      repository.polls.addAll([
        const NetworkException(),
        const DeviceApproved('token'),
      ]);
      expect(await run(tester, const Duration(seconds: 11)), isNull);
      expect(repository.codeCalls, 1);
    });

    testWidgets('código sem aprovação vence', (tester) async {
      final result = await run(tester, const Duration(seconds: 62));
      expect((result! as LoginException).failure, LoginFailure.codeExpired);
    });

    testWidgets('aprovação depois de cancelar não entra', (tester) async {
      await run(tester, const Duration(seconds: 1));
      repository.polls.add(const DeviceApproved('token'));
      service.cancel();
      await tester.pump(const Duration(seconds: 10));
      expect(session.current.value, isNull);
    });

    test('configuração incompleta nem chama o Google', () async {
      final incomplete = LoginService(
        repository,
        session,
        missingConfig: const ['TV_CLIENT_ID'],
      );
      await expectLater(
        incomplete.signInWithDevice(onCode: (_) {}, onApproved: () {}),
        _failsWith(LoginFailure.misconfigured),
      );
      expect(repository.codeCalls, 0);
    });

    test('login manual entra e esquece a conta escolhida', () async {
      await service.signInWithGoogleAccount(onApproved: () {});
      expect(session.current.value, isNotNull);
      expect(repository.forgetCalls, 1);
    });
  });

  group('respostas do Google', () {
    LoginRepository respondWith(String body, [int status = 200]) =>
        LoginRepository(
          DeviceLoginProvider(
            MockClient((_) async => http.Response(body, status)),
          ),
          _NoGoogleAccount(),
        );

    test('lê o código', () async {
      final code = await respondWith(
        '{"device_code":"d","user_code":"ABCD-EFGH","expires_in":1800,'
        '"verification_url":"https://exemplo.test/device","interval":7}',
      ).requestDeviceCode();
      expect(code.userCode, 'ABCD-EFGH');
      expect(code.interval, const Duration(seconds: 7));
      expect(code.expiresIn, const Duration(minutes: 30));
    });

    test('aprovado, pendente e mais devagar', () async {
      final approved = await respondWith(
        '{"id_token":"t","access_token":"a"}',
      ).pollDevice(fakeDeviceCode);
      expect((approved as DeviceApproved).idToken, 't');

      final pending = await respondWith(
        '{"error":"authorization_pending"}',
        428,
      ).pollDevice(fakeDeviceCode);
      expect((pending as DevicePending).slowDown, isFalse);

      final slow = await respondWith(
        '{"error":"slow_down"}',
        403,
      ).pollDevice(fakeDeviceCode);
      expect((slow as DevicePending).slowDown, isTrue);
    });

    for (final (error, failure) in [
      ('access_denied', LoginFailure.deniedOnPhone),
      ('expired_token', LoginFailure.codeExpired),
      ('invalid_grant', LoginFailure.codeExpired),
      ('org_internal', LoginFailure.notAllowed),
      ('invalid_client', LoginFailure.misconfigured),
      ('erro_novo', LoginFailure.rejected),
    ]) {
      test('erro $error', () async {
        await expectLater(
          respondWith('{"error":"$error"}', 400).pollDevice(fakeDeviceCode),
          _failsWith(failure),
        );
      });
    }

    test('página que não é do Google conta como falta de rede', () async {
      await expectLater(
        respondWith('<html>').requestDeviceCode(),
        throwsA(isA<NetworkException>()),
      );
    });
  });

  group('serviço de grupos', () {
    OperatorGroupsProvider provider(MockClientHandler handler) =>
        OperatorGroupsProvider(
          MockClient(handler),
          host: 'exemplo.test',
          path: '/grupos',
        );

    test('envia o token no cabeçalho, nunca no endereço', () async {
      late http.Request sent;
      final groups =
          await provider((request) async {
            sent = request;
            return http.Response('{"groups":[{"id":"50022"}]}', 200);
          }).fetchGroups(
            firebaseToken: 'token-teste',
            email: 'maria.exemplo@id.uff.br',
          );
      expect(groups.single['id'], '50022');
      expect(sent.headers['Authorization'], 'Bearer token-teste');
      expect(sent.url.toString(), isNot(contains('token-teste')));
    });

    for (final response in [
      http.Response('erro', 500),
      http.Response('{"outro":1}', 200),
    ]) {
      test('resposta ${response.statusCode} ruim não vira lista vazia', () {
        expect(
          provider(
            (_) async => response,
          ).fetchGroups(firebaseToken: 't', email: 'e'),
          throwsA(isA<GroupsUnavailableException>()),
        );
      });
    }
  });
}
