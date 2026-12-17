import 'package:catracatv/app/modules/settings/controller/settings_controller.dart';
import 'package:catracatv/app/modules/settings/ui/widgets/device_status_section.dart';
import 'package:catracatv/app/modules/settings/ui/widgets/operator_section.dart';
import 'package:catracatv/app/modules/settings/ui/widgets/orientation_section.dart';
import 'package:catracatv/app/modules/settings/ui/widgets/behavior_section.dart';
import 'package:catracatv/app/modules/settings/ui/widgets/sign_out_confirmation.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:catracatv/app/ui/widgets/tv_background.dart';
import 'package:catracatv/app/ui/widgets/tv_button.dart';
import 'package:catracatv/app/ui/widgets/tv_clock.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Orientação, situação do aparelho, operador e versão.
class SettingsPage extends GetView<SettingsController> {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final confirming = controller.confirmingSignOut.value;
      return PopScope(
        // Na confirmação, o Voltar do controle só cancela.
        canPop: !confirming,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) controller.cancelSignOut();
        },
        child: Scaffold(
          body: TvBackground(
            child: confirming ? const SignOutConfirmation() : const _Content(),
          ),
        ),
      );
    });
  }
}

class _Content extends GetView<SettingsController> {
  const _Content();

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.orientationOf(context) == Orientation.landscape;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Expanded(
              child: Text(
                AppTexts.settings,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 56,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TvClock(),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: SingleChildScrollView(
            // Espaço para a borda e o crescimento do item em foco.
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Obx(() => _sections(wide: wide)),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            TvButton(
              key: const ValueKey('back'),
              icon: Icons.arrow_back,
              label: AppTexts.back,
              onPressed: Get.back,
            ),
            // Serve ao aparelho e à conta, por isso fica fora das seções.
            Obx(
              () => controller.signedIn
                  ? Padding(
                      padding: const EdgeInsets.only(left: 24),
                      child: TvButton(
                        key: const ValueKey('checkNow'),
                        icon: Icons.refresh,
                        label: controller.refreshing
                            ? AppTexts.refreshing
                            : AppTexts.checkNow,
                        onPressed: controller.checkNow,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            const Spacer(),
            Obx(
              () => Text(
                controller.version.value.isEmpty
                    ? ''
                    : AppTexts.version(controller.version.value),
                style: const TextStyle(color: Colors.white70, fontSize: 32),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _sections({required bool wide}) {
    // Antes do login, só o que ajuda a acertar a tela.
    if (!controller.signedIn) return const OrientationSection();
    if (!wide) {
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 32,
        children: [
          OrientationSection(),
          BehaviorSection(),
          DeviceStatusSection(),
          OperatorSection(),
        ],
      );
    }
    return const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 64,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 32,
            children: [OrientationSection(), BehaviorSection()],
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 32,
            children: [DeviceStatusSection(), OperatorSection()],
          ),
        ),
      ],
    );
  }
}
