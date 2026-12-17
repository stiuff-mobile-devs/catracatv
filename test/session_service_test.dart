import 'package:catracatv/app/data/firebase/auth_user.dart';
import 'package:catracatv/app/data/firebase/firebase_provider.dart';
import 'package:catracatv/app/data/network/network_guard.dart';
import 'package:catracatv/app/data/services/session_service.dart';
import 'package:catracatv/app/data/session/operator_group.dart';
import 'package:catracatv/app/data/session/operator_groups_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  final now = DateTime(2027, 3, 31, 12);
  late FakeSessionRepository repository;
  late SessionService service;

  setUp(() {
    repository = FakeSessionRepository();
    service = SessionService(repository, now: () => now);
  });

  Matcher failsWith(SignInFailure failure) => throwsA(
    isA<SignInException>().having((e) => e.failure, 'failure', failure),
  );

  AuthUser userWith({String? email, bool verified = true}) => AuthUser(
    uid: 'uid-teste',
    email: email ?? 'maria.exemplo@id.uff.br',
    name: 'Maria Exemplo',
    emailVerified: verified,
  );

  group('isCatracaOperator', () {
    const groupEmail = 'grupo@exemplo.test';
    bool check(List<OperatorGroup> groups) =>
        isCatracaOperator(groups, operatorsGroupEmail: groupEmail);

    test('aceita o gid ou o e-mail do grupo', () {
      expect(check(const [OperatorGroup(gid: '50022')]), isTrue);
      expect(check(const [OperatorGroup(email: 'GRUPO@exemplo.test')]), isTrue);
    });

    test('recusa outros grupos e lista vazia', () {
      expect(check(const []), isFalse);
      expect(
        check(const [OperatorGroup(gid: '1', email: 'x@exemplo.test')]),
        isFalse,
      );
    });

    test('e-mail do grupo não configurado não libera ninguém', () {
      expect(
        isCatracaOperator(const [
          OperatorGroup(email: ''),
        ], operatorsGroupEmail: ''),
        isFalse,
      );
    });
  });

  group('entrar', () {
    test('operador entra e a sessão é salva', () async {
      await service.signIn('token');
      expect(service.current.value!.name, 'Maria Exemplo');
      expect(repository.saved!.lastVerifiedAt, now);
      expect(repository.signOutCount, 0);
    });

    test('aceita o domínio em maiúsculas', () async {
      repository.user = userWith(email: 'Maria.Exemplo@ID.UFF.BR');
      await service.signIn('token');
      expect(service.current.value, isNotNull);
    });

    for (final (name, user) in [
      ('outro domínio', userWith(email: 'maria@exemplo.test')),
      ('domínio parecido', userWith(email: 'maria@id.uff.br.exemplo.com')),
      ('e-mail não verificado', userWith(verified: false)),
    ]) {
      test('recusa $name sem consultar os grupos', () async {
        repository.user = user;
        await expectLater(
          service.signIn('token'),
          failsWith(SignInFailure.notAllowed),
        );
        expect(repository.groupsCalls, 0);
        expect(repository.signOutCount, 1);
        expect(repository.saved, isNull);
      });
    }

    test('recusa quem não é operador', () async {
      repository.groups = const [OperatorGroup(gid: '1')];
      await expectLater(
        service.signIn('token'),
        failsWith(SignInFailure.notAllowed),
      );
      expect(repository.signOutCount, 1);
      expect(service.current.value, isNull);
    });

    test('falha ao conferir não vira falta de permissão', () async {
      repository.groupsError = const GroupsUnavailableException();
      await expectLater(
        service.signIn('token'),
        failsWith(SignInFailure.verificationUnavailable),
      );
      repository.groupsError = const NetworkException();
      await expectLater(
        service.signIn('token'),
        failsWith(SignInFailure.offline),
      );
      repository.signInError = const FirebaseLoginException();
      await expectLater(
        service.signIn('token'),
        failsWith(SignInFailure.rejected),
      );
      expect(repository.signOutCount, 3);
    });
  });

  group('prazo sem internet', () {
    for (final (days, canEnter, expiring) in [
      (24, true, false),
      (25, true, true),
      (30, true, true),
      (31, false, false),
    ]) {
      test('$days dias', () async {
        repository
          ..saved = fakeSession(
            lastVerifiedAt: now.subtract(Duration(days: days)),
          )
          ..groupsError = const NetworkException();
        expect(await service.restore(), canEnter);
        if (canEnter) {
          expect(service.isExpiring, expiring);
          expect(service.daysLeft, 30 - days);
          expect(repository.groupsCalls, 0, reason: 'não espera a rede');
        } else {
          expect(service.current.value, isNull);
        }
      });
    }

    test('vencido, mas confirmado pela internet, entra', () async {
      repository.saved = fakeSession(
        lastVerifiedAt: now.subtract(const Duration(days: 40)),
      );
      expect(await service.restore(), isTrue);
      expect(service.daysLeft, 30);
    });

    test('relógio atrasado não bloqueia nem aumenta o prazo', () async {
      repository.saved = fakeSession(
        lastVerifiedAt: now.add(const Duration(days: 10)),
      );
      expect(await service.restore(), isTrue);
      expect(service.daysLeft, 30);
    });

    test('sem sessão salva, pede login', () async {
      expect(await service.restore(), isFalse);
    });
  });

  group('conferir de novo', () {
    setUp(() async {
      repository.saved = fakeSession(
        lastVerifiedAt: now.subtract(const Duration(days: 3)),
      );
      await service.restore();
    });

    test('falha de rede mantém a sessão', () async {
      repository.groupsError = const NetworkException();
      expect(await service.revalidate(), OperatorCheck.unavailable);
      expect(service.daysLeft, 27);
      expect(repository.saved, isNotNull);
    });

    test('ex-operador perde a sessão', () async {
      repository.groups = const [];
      expect(await service.revalidate(), OperatorCheck.notOperator);
      expect(service.current.value, isNull);
      expect(repository.saved, isNull);
      expect(repository.signOutCount, 1);
    });

    test('sessão perdida no Firebase avisa, sem parar a TV', () async {
      repository.user = null;
      expect(await service.revalidate(), OperatorCheck.unavailable);
      expect(service.needsNewLogin.value, isTrue);
      expect(service.current.value, isNotNull);
    });
  });
}
