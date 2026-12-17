import 'package:catracatv/app/data/firebase/auth_user.dart';
import 'package:catracatv/app/data/firebase/firebase_provider.dart';
import 'package:catracatv/app/data/network/network_guard.dart';
import 'package:catracatv/app/data/session/operator_group.dart';
import 'package:catracatv/app/data/session/operator_session.dart';
import 'package:catracatv/app/data/session/session_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

/// Motivo de um login não ter sido aceito.
enum SignInFailure { offline, rejected, notAllowed, verificationUnavailable }

class SignInException implements Exception {
  const SignInException(this.failure);

  final SignInFailure failure;
}

enum OperatorCheck { confirmed, notOperator, unavailable }

/// Quem está operando esta TV e por quanto tempo ainda pode.
class SessionService extends GetxService {
  SessionService(
    this._repository, {
    this._now = DateTime.now,
    this._isOperator = isCatracaOperator,
  });

  static const allowedDomain = '@id.uff.br';

  /// Dias que a TV funciona sem confirmar o operador pela internet.
  static const maxUnverifiedDays = 30;
  static const warningDays = 5;

  final SessionRepository _repository;
  final DateTime Function() _now;
  final bool Function(Iterable<OperatorGroup>) _isOperator;

  final Rxn<OperatorSession> current = Rxn<OperatorSession>();

  /// O Firebase perdeu a sessão. A TV segue no modo offline, mas a pessoa
  /// precisa entrar de novo para falar com os servidores.
  final RxBool needsNewLogin = false.obs;

  /// O acesso está sendo renovado agora, sem a pessoa fazer nada.
  final RxBool renewing = false.obs;

  /// A última renovação falhou por falta de resposta. Tenta de novo sozinha.
  final RxBool renewalPending = false.obs;

  Future<OperatorCheck>? _runningCheck;

  /// Dias até a TV exigir um novo login. Negativo quando o prazo venceu.
  int? get daysLeft {
    final session = current.value;
    return session == null ? null : _daysLeft(session);
  }

  bool get isExpiring => (daysLeft ?? maxUnverifiedDays) <= warningDays;

  int _daysLeft(OperatorSession session) {
    final days = _now().difference(session.lastVerifiedAt).inDays;
    // Relógio atrasado não aumenta o prazo nem bloqueia a TV.
    return maxUnverifiedDays - (days < 0 ? 0 : days);
  }

  /// Entra com o token do Google. Só termina sem erro para quem é operador;
  /// nos outros casos, a sessão é encerrada.
  Future<void> signIn(String googleIdToken) async {
    try {
      final user = await _repository.signIn(googleIdToken);
      if (!_isInstitutional(user) ||
          !_isOperator(await _repository.fetchGroups(user.email))) {
        throw const SignInException(SignInFailure.notAllowed);
      }
      await _setCurrent(
        OperatorSession(
          uid: user.uid,
          name: user.name,
          email: user.email,
          lastVerifiedAt: _now(),
        ),
      );
      needsNewLogin.value = false;
      renewalPending.value = false;
    } catch (e) {
      await _repository.signOut();
      throw switch (e) {
        SignInException() => e,
        NetworkException() => const SignInException(SignInFailure.offline),
        FirebaseLoginException() => const SignInException(
          SignInFailure.rejected,
        ),
        _ => const SignInException(SignInFailure.verificationUnavailable),
      };
    }
  }

  /// Retoma a sessão salva. Retorna `true` se a pessoa pode seguir para a
  /// home. Dentro do prazo, não espera a internet.
  Future<bool> restore() async {
    final OperatorSession? saved;
    try {
      saved = await _repository.readSession().timeout(
        const Duration(seconds: 5),
      );
    } catch (_) {
      debugPrint('Sessão salva indisponível.');
      return false;
    }
    if (saved == null) return false;

    current.value = saved;
    if (_daysLeft(saved) >= 0) return true;
    if (await revalidate() == OperatorCheck.confirmed) return true;
    current.value = null;
    return false;
  }

  /// Confere de novo se a pessoa é operadora. Só uma resposta clara de que não
  /// é encerra a sessão; falha de rede ou do serviço, não.
  Future<OperatorCheck> revalidate() =>
      _runningCheck ??= _trackedCheck().whenComplete(() {
        _runningCheck = null;
      });

  Future<OperatorCheck> _trackedCheck() async {
    renewing.value = true;
    try {
      final check = await _check();
      renewalPending.value = check == OperatorCheck.unavailable;
      return check;
    } finally {
      renewing.value = false;
    }
  }

  Future<OperatorCheck> _check() async {
    final session = current.value;
    if (session == null) return OperatorCheck.unavailable;
    try {
      final user = await _repository.currentUser();
      if (user == null) throw const FirebaseSessionLostException();
      final isOperator =
          _isInstitutional(user) &&
          _isOperator(await _repository.fetchGroups(user.email));
      // A pessoa pode ter saído enquanto a resposta não chegava.
      if (current.value == null) return OperatorCheck.unavailable;
      if (!isOperator) {
        await signOut();
        return OperatorCheck.notOperator;
      }
      needsNewLogin.value = false;
      await _setCurrent(session.verifiedAt(_now()));
      return OperatorCheck.confirmed;
    } on FirebaseSessionLostException {
      needsNewLogin.value = true;
      return OperatorCheck.unavailable;
    } catch (_) {
      return OperatorCheck.unavailable;
    }
  }

  /// Token para o SCTM e para os grupos.
  Future<String> getIdToken() => _repository.getIdToken();

  /// Sai da conta. Não toca nas refeições pendentes, que são da TV.
  Future<void> signOut() async {
    current.value = null;
    needsNewLogin.value = false;
    try {
      await _repository.clearSession();
    } catch (_) {
      debugPrint('Não foi possível apagar a sessão salva.');
    }
    await _repository.signOut();
  }

  bool _isInstitutional(AuthUser user) =>
      user.emailVerified && user.email.toLowerCase().endsWith(allowedDomain);

  Future<void> _setCurrent(OperatorSession session) async {
    current.value = session;
    try {
      await _repository.saveSession(session);
    } catch (_) {
      // Vale até o app fechar; na próxima abertura, pede login.
      debugPrint('Não foi possível salvar a sessão.');
    }
  }
}
