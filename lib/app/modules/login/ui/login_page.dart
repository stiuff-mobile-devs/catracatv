import 'package:catracatv/app/modules/login/controller/login_controller.dart';
import 'package:catracatv/app/modules/login/controller/login_status.dart';
import 'package:catracatv/app/modules/login/ui/widgets/login_actions.dart';
import 'package:catracatv/app/modules/login/ui/widgets/login_qr_card.dart';
import 'package:catracatv/app/modules/login/ui/widgets/login_status_message.dart';
import 'package:catracatv/app/modules/login/ui/widgets/login_steps.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:catracatv/app/ui/widgets/tv_background.dart';
import 'package:catracatv/app/ui/widgets/uff_logo.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoginPage extends GetView<LoginController> {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: TvBackground(
        child: Obx(() {
          final status = controller.status.value;
          return LayoutBuilder(
            builder: (context, constraints) =>
                constraints.maxHeight > constraints.maxWidth
                ? _buildPortrait(status)
                : _buildLandscape(status),
          );
        }),
      ),
    );
  }

  Widget _buildPortrait(LoginStatus status) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Column(
          children: [UffLogo(width: 280), SizedBox(height: 32), _Title()],
        ),
        Column(
          children: [
            _qrCard(status),
            const SizedBox(height: 28),
            LoginStatusMessage(status: status),
            const SizedBox(height: 12),
            const _SampleNotice(),
          ],
        ),
        _steps(status),
        _actions(status),
      ],
    );
  }

  Widget _buildLandscape(LoginStatus status) {
    return Row(
      children: [
        Expanded(
          flex: 4,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const UffLogo(width: 240),
              const SizedBox(height: 40),
              _qrCard(status),
              const SizedBox(height: 28),
              LoginStatusMessage(status: status),
              const SizedBox(height: 12),
              const _SampleNotice(),
            ],
          ),
        ),
        const SizedBox(width: 64),
        Expanded(
          flex: 5,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _Title(),
              const SizedBox(height: 40),
              _steps(status),
              const SizedBox(height: 48),
              _actions(status),
            ],
          ),
        ),
      ],
    );
  }

  Widget _qrCard(LoginStatus status) =>
      LoginQrCard(status: status, qrData: controller.qrData);

  Widget _steps(LoginStatus status) => LoginSteps(
    userCode: status == LoginStatus.waitingApproval
        ? controller.userCode
        : null,
  );

  Widget _actions(LoginStatus status) => LoginActions(
    status: status,
    onRetry: controller.retry,
    onSignInManually: controller.signInManually,
    onRotateScreen: controller.toggleOrientation,
  );
}

class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) {
    return const Text(
      AppTexts.loginTitle,
      style: TextStyle(
        color: Colors.white,
        fontSize: 68,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

/// PROVISÓRIO: avisa que o código é de exemplo. Sai na lógica de login.
class _SampleNotice extends StatelessWidget {
  const _SampleNotice();

  @override
  Widget build(BuildContext context) {
    return const Text(
      AppTexts.loginSampleNotice,
      textAlign: TextAlign.center,
      style: TextStyle(color: Colors.white70, fontSize: 28),
    );
  }
}
