import 'package:catracatv/app/data/network/network_guard.dart';
import 'package:catracatv/app/modules/login/data/device_code.dart';
import 'package:catracatv/app/modules/login/data/device_login_provider.dart';
import 'package:catracatv/app/modules/login/data/google_account_provider.dart';
import 'package:catracatv/app/modules/login/data/login_failure.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Traduz as respostas do Google. Falhas de rede seguem como
/// [NetworkException]; as demais viram [LoginException].
class LoginRepository {
  LoginRepository(this._deviceLogin, this._googleAccount);

  final DeviceLoginProvider _deviceLogin;
  final GoogleAccountProvider _googleAccount;

  Future<DeviceCode> requestDeviceCode() async {
    final json = await _deviceLogin.requestCode();
    if (json.containsKey('device_code')) return DeviceCode.fromJson(json);
    throw _failureFrom(json['error'] ?? json['error_code']);
  }

  Future<DevicePoll> pollDevice(DeviceCode code) async {
    final json = await _deviceLogin.requestToken(code.deviceCode);
    final idToken = json['id_token'];
    if (idToken is String) return DeviceApproved(idToken);
    return switch (json['error']) {
      'authorization_pending' => const DevicePending(),
      'slow_down' => const DevicePending(slowDown: true),
      final error => throw _failureFrom(error),
    };
  }

  Future<String> requestGoogleAccount() async {
    try {
      final idToken = await _googleAccount.requestIdToken();
      if (idToken != null) return idToken;
    } on GoogleSignInException catch (e) {
      // Só o código: a descrição pode trazer dados da conta.
      debugPrint('Login manual não concluído: ${e.code.name}');
    } catch (_) {
      debugPrint('Login manual não concluído.');
    }
    throw const LoginException(LoginFailure.manualUnavailable);
  }

  Future<void> forgetGoogleAccount() async {
    try {
      await _googleAccount.signOut();
    } catch (_) {
      debugPrint('Não foi possível esquecer a conta escolhida.');
    }
  }

  LoginException _failureFrom(Object? error) {
    // É só o código do erro, sem dados da pessoa.
    debugPrint('Login por código recusado pelo Google: $error');
    return LoginException(switch (error) {
      'access_denied' => LoginFailure.deniedOnPhone,
      'expired_token' || 'invalid_grant' => LoginFailure.codeExpired,
      'org_internal' || 'admin_policy_enforced' => LoginFailure.notAllowed,
      'invalid_client' || 'unauthorized_client' => LoginFailure.misconfigured,
      _ => LoginFailure.rejected,
    });
  }
}
