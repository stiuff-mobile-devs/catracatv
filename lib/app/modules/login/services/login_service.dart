import 'package:catracatv/app/config/env_config.dart';
import 'package:catracatv/app/data/network/network_guard.dart';
import 'package:catracatv/app/data/services/session_service.dart';
import 'package:catracatv/app/modules/login/data/device_code.dart';
import 'package:catracatv/app/modules/login/data/login_failure.dart';
import 'package:catracatv/app/modules/login/data/login_repository.dart';
import 'package:flutter/foundation.dart';

/// Conduz as duas formas de entrar. Só uma tentativa vale por vez: começar
/// outra ou chamar [cancel] encerra a anterior.
class LoginService {
  LoginService(this._repository, this._session, {List<String>? missingConfig})
    : _missingConfig = missingConfig ?? Secrets.missing;

  // Acréscimo pedido pelo padrão OAuth quando o servidor responde "slow_down".
  static const _slowDownStep = Duration(seconds: 5);

  final LoginRepository _repository;
  final SessionService _session;
  final List<String> _missingConfig;

  int _attempt = 0;

  void cancel() => _attempt++;

  /// Gera o código, espera a aprovação no celular e entra.
  Future<void> signInWithDevice({
    required void Function(DeviceCode code) onCode,
    required VoidCallback onApproved,
  }) => _run((attempt) async {
    final code = await _repository.requestDeviceCode();
    _ensureCurrent(attempt);
    onCode(code);

    final idToken = await _waitApproval(code, attempt);
    onApproved();
    await _session.signIn(idToken);
  });

  /// Entra com uma conta escolhida na TV.
  Future<void> signInWithGoogleAccount({required VoidCallback onApproved}) =>
      _run((attempt) async {
        final idToken = await _repository.requestGoogleAccount();
        _ensureCurrent(attempt);
        onApproved();
        try {
          await _session.signIn(idToken);
        } finally {
          await _repository.forgetGoogleAccount();
        }
      });

  Future<String> _waitApproval(DeviceCode code, int attempt) async {
    var interval = code.interval;
    var waited = Duration.zero;
    while (waited < code.expiresIn) {
      await Future<void>.delayed(interval);
      waited += interval;
      _ensureCurrent(attempt);

      final DevicePoll poll;
      try {
        poll = await _repository.pollDevice(code);
      } on NetworkException {
        // O código continua válido: a internet pode voltar antes do prazo.
        continue;
      }
      // Nunca entra com uma aprovação que chegou depois do cancelamento.
      _ensureCurrent(attempt);
      switch (poll) {
        case DeviceApproved(:final idToken):
          return idToken;
        case DevicePending(:final slowDown):
          if (slowDown) interval += _slowDownStep;
      }
    }
    throw const LoginException(LoginFailure.codeExpired);
  }

  Future<void> _run(Future<void> Function(int attempt) action) async {
    final attempt = ++_attempt;
    if (_missingConfig.isNotEmpty) {
      debugPrint('Faltam em dart_defines.json: ${_missingConfig.join(', ')}');
      throw const LoginException(LoginFailure.misconfigured);
    }
    try {
      await action(attempt);
    } catch (e) {
      _ensureCurrent(attempt);
      throw switch (e) {
        LoginException() => e,
        NetworkException() => const LoginException(LoginFailure.offline),
        SignInException(:final failure) => LoginException(switch (failure) {
          SignInFailure.offline => LoginFailure.offline,
          SignInFailure.rejected => LoginFailure.rejected,
          SignInFailure.notAllowed => LoginFailure.notAllowed,
          SignInFailure.verificationUnavailable =>
            LoginFailure.verificationUnavailable,
        }),
        _ => const LoginException(LoginFailure.rejected),
      };
    }
  }

  void _ensureCurrent(int attempt) {
    if (attempt != _attempt) {
      throw const LoginException(LoginFailure.cancelled);
    }
  }
}
