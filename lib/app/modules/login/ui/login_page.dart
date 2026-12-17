import 'package:catracatv/app/modules/login/controller/login_controller.dart';
import 'package:catracatv/app/modules/login/controller/login_status.dart';
import 'package:catracatv/app/modules/login/data/device_code.dart';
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
          final code = controller.code.value;
          return LayoutBuilder(
            builder: (context, constraints) =>
                constraints.maxHeight > constraints.maxWidth
                ? _buildPortrait(status, code)
                : _buildLandscape(status, code),
          );
        }),
      ),
    );
  }

  Widget _buildPortrait(LoginStatus status, DeviceCode? code) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Column(
          children: [UffLogo(width: 280), SizedBox(height: 32), _Title()],
        ),
        Column(
          children: [
            _qrCard(status, code),
            const SizedBox(height: 28),
            LoginStatusMessage(status: status),
          ],
        ),
        LoginSteps(code: code),
        _actions(status),
      ],
    );
  }

  Widget _buildLandscape(LoginStatus status, DeviceCode? code) {
    return Row(
      children: [
        Expanded(
          flex: 4,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const UffLogo(width: 240),
              const SizedBox(height: 40),
              _qrCard(status, code),
              const SizedBox(height: 28),
              LoginStatusMessage(status: status),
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
              LoginSteps(code: code),
              const SizedBox(height: 48),
              _actions(status),
            ],
          ),
        ),
      ],
    );
  }

  Widget _qrCard(LoginStatus status, DeviceCode? code) =>
      LoginQrCard(status: status, qrData: code?.verificationUrl);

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
