import 'package:catracatv/app/modules/login/controller/login_controller.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:catracatv/app/ui/widgets/tv_background.dart';
import 'package:catracatv/app/ui/widgets/tv_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Tela provisória: será substituída no módulo de login. O botão de orientação
/// continua.
class LoginPage extends GetView<LoginController> {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: TvBackground(
        child: Stack(
          children: [
            const Center(
              child: Text(
                AppTexts.loginUnderConstruction,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 64),
              ),
            ),
            Align(
              alignment: Alignment.bottomRight,
              child: TvButton(
                autofocus: true,
                icon: Icons.screen_rotation,
                label: AppTexts.rotateScreen,
                onPressed: controller.toggleOrientation,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
