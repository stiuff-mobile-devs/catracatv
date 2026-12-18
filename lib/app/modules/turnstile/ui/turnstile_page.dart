import 'package:catracatv/app/modules/turnstile/controller/turnstile_controller.dart';
import 'package:catracatv/app/modules/turnstile/ui/widgets/menu_panel.dart';
import 'package:catracatv/app/modules/turnstile/ui/widgets/turnstile_header.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:catracatv/app/ui/widgets/settings_button.dart';
import 'package:catracatv/app/ui/widgets/tv_background.dart';
import 'package:catracatv/app/ui/widgets/tv_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Tela de espera da catraca: RU, hora e painel com o cardápio.
class TurnstilePage extends GetView<TurnstileController> {
  const TurnstilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final panel = switch (controller.panel) {
      PanelContent.menu => const MenuPanel(),
    };
    return Scaffold(
      body: TvBackground(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TurnstileHeader(area: controller.area),
            const SizedBox(height: 32),
            Expanded(child: panel),
            const SizedBox(height: 32),
            Center(
              child: Wrap(
                spacing: 24,
                runSpacing: 16,
                alignment: WrapAlignment.center,
                children: [
                  TvButton(
                    key: const ValueKey('back'),
                    autofocus: true,
                    icon: Icons.arrow_back,
                    label: AppTexts.back,
                    onPressed: Get.back,
                  ),
                  Obx(
                    () => TvButton(
                      key: const ValueKey('refreshMenu'),
                      icon: Icons.refresh,
                      label: controller.refreshingMenu
                          ? AppTexts.refreshingMenu
                          : AppTexts.refreshMenu,
                      onPressed: controller.refreshMenu,
                    ),
                  ),
                  const SettingsButton(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
