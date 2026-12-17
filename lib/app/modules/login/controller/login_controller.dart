import 'package:catracatv/app/data/services/screen_orientation_service.dart';
import 'package:catracatv/app/modules/login/controller/login_status.dart';
import 'package:catracatv/app/modules/login/data/device_code.dart';
import 'package:catracatv/app/modules/login/data/login_failure.dart';
import 'package:catracatv/app/modules/login/services/login_service.dart';
import 'package:catracatv/app/routes/app_routes.dart';
import 'package:get/get.dart';

/// Estado da tela de login.
class LoginController extends GetxController {
  LoginController(
    this._loginService,
    this._orientationService, {
    this.initialStatus,
  });

  final LoginService _loginService;
  final ScreenOrientationService _orientationService;

  /// Motivo de a pessoa ter voltado ao login, mostrado antes do QR code.
  final LoginStatus? initialStatus;

  late final Rx<LoginStatus> status =
      (initialStatus ?? LoginStatus.generatingCode).obs;

  /// Código em exibição, ou `null` quando não há um válido.
  final Rxn<DeviceCode> code = Rxn<DeviceCode>();

  bool _choosingAccount = false;

  @override
  void onReady() {
    super.onReady();
    if (initialStatus == null) _startDeviceLogin();
  }

  @override
  void onClose() {
    _loginService.cancel();
    super.onClose();
  }

  void retry() => _startDeviceLogin();

  Future<void> signInManually() async {
    if (_choosingAccount ||
        status.value == LoginStatus.checkingAccess ||
        status.value == LoginStatus.misconfigured) {
      return;
    }
    _choosingAccount = true;
    try {
      await _finish(
        _loginService.signInWithGoogleAccount(onApproved: _showChecking),
      );
    } finally {
      _choosingAccount = false;
    }
  }

  Future<void> toggleOrientation() => _orientationService.toggle();

  Future<void> _startDeviceLogin() {
    status.value = LoginStatus.generatingCode;
    code.value = null;
    return _finish(
      _loginService.signInWithDevice(
        onCode: (newCode) {
          code.value = newCode;
          status.value = LoginStatus.waitingApproval;
        },
        onApproved: _showChecking,
      ),
    );
  }

  void _showChecking() {
    code.value = null;
    status.value = LoginStatus.checkingAccess;
  }

  Future<void> _finish(Future<void> login) async {
    try {
      await login;
      if (!isClosed) Get.offAllNamed(Routes.home);
    } on LoginException catch (e) {
      final failed = _statusFor(e.failure);
      if (failed == null || isClosed) return;
      code.value = null;
      status.value = failed;
    }
  }

  /// `null` quando outra tentativa já assumiu a tela.
  LoginStatus? _statusFor(LoginFailure failure) => switch (failure) {
    LoginFailure.cancelled => null,
    LoginFailure.codeExpired => LoginStatus.codeExpired,
    LoginFailure.deniedOnPhone => LoginStatus.deniedOnPhone,
    LoginFailure.offline => LoginStatus.offline,
    LoginFailure.rejected => LoginStatus.rejected,
    LoginFailure.notAllowed => LoginStatus.notAllowed,
    LoginFailure.verificationUnavailable => LoginStatus.verificationUnavailable,
    LoginFailure.manualUnavailable => LoginStatus.manualUnavailable,
    LoginFailure.misconfigured => LoginStatus.misconfigured,
  };
}
