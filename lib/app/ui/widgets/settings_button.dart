import 'package:catracatv/app/modules/settings/controller/settings_controller.dart';
import 'package:catracatv/app/routes/app_routes.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:catracatv/app/ui/widgets/tv_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Abre as configurações. Fica em todas as telas com botões.
class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key = const ValueKey('settings'), this.width});

  final double? width;

  @override
  Widget build(BuildContext context) => TvButton(
    width: width,
    icon: Icons.settings,
    label: AppTexts.settings,
    onPressed: _open,
  );

  static void _open() {
    // Quem veio das configurações para entrar de novo volta para elas, em vez
    // de abrir uma segunda por cima.
    if (Get.isRegistered<SettingsController>()) {
      Get.back();
    } else {
      Get.toNamed(Routes.settings);
    }
  }
}
