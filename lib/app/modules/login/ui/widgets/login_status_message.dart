import 'package:catracatv/app/modules/login/controller/login_status.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:flutter/material.dart';

/// Situação do login, sempre com ícone e texto.
class LoginStatusMessage extends StatelessWidget {
  const LoginStatusMessage({super.key, required this.status});

  final LoginStatus status;

  static IconData iconFor(LoginStatus status) => switch (status) {
    LoginStatus.generatingCode => Icons.hourglass_top,
    LoginStatus.waitingApproval => Icons.phone_android,
    LoginStatus.codeExpired => Icons.timer_off_outlined,
    LoginStatus.offline => Icons.wifi_off,
    LoginStatus.notAllowed => Icons.block,
  };

  static String textFor(LoginStatus status) => switch (status) {
    LoginStatus.generatingCode => AppTexts.loginGeneratingCode,
    LoginStatus.waitingApproval => AppTexts.loginWaitingApproval,
    LoginStatus.codeExpired => AppTexts.loginCodeExpired,
    LoginStatus.offline => AppTexts.loginOffline,
    LoginStatus.notAllowed => AppTexts.loginNotAllowed,
  };

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(iconFor(status), color: Colors.white, size: 44),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              textFor(status),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
