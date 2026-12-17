import 'package:catracatv/app/modules/settings/controller/settings_controller.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:catracatv/app/ui/widgets/tv_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Sair sem querer, com a TV sem internet, impediria de voltar.
class SignOutConfirmation extends GetView<SettingsController> {
  const SignOutConfirmation({super.key});

  static const _buttonWidth = 620.0;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            AppTexts.signOutQuestion,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 48),
          ),
          Obx(() {
            final pending = controller.pendingMeals;
            if (pending == 0) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Text(
                AppTexts.signOutKeepsPending(pending),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 36),
              ),
            );
          }),
          const SizedBox(height: 48),
          TvButton(
            key: const ValueKey('cancel'),
            width: _buttonWidth,
            autofocus: true,
            icon: Icons.arrow_back,
            label: AppTexts.cancel,
            onPressed: controller.cancelSignOut,
          ),
          const SizedBox(height: 24),
          TvButton(
            key: const ValueKey('confirm'),
            width: _buttonWidth,
            icon: Icons.logout,
            label: AppTexts.confirmSignOut,
            onPressed: controller.signOut,
          ),
        ],
      ),
    );
  }
}
