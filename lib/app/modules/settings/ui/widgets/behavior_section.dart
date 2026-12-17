import 'package:catracatv/app/data/services/restaurant_service.dart';
import 'package:catracatv/app/data/services/screen_awake_service.dart';
import 'package:catracatv/app/modules/settings/ui/widgets/settings_section.dart';
import 'package:catracatv/app/modules/settings/ui/widgets/settings_toggle.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// O que o app faz sozinho nesta TV.
class BehaviorSection extends StatelessWidget {
  const BehaviorSection({super.key});

  @override
  Widget build(BuildContext context) {
    final restaurant = Get.find<RestaurantService>();
    final awake = Get.find<ScreenAwakeService>();
    return Obx(() {
      final opensDirectly = restaurant.opensDirectly.value;
      final keepAwake = awake.keepAwake.value;
      return SettingsSection(
        title: AppTexts.behavior,
        children: [
          Wrap(
            spacing: 24,
            runSpacing: 12,
            children: [
              SettingsToggle(
                key: const ValueKey('opensDirectly'),
                value: opensDirectly,
                label: AppTexts.opensDirectly(opensDirectly),
                onChanged: restaurant.setOpensDirectly,
              ),
              SettingsToggle(
                key: const ValueKey('keepAwake'),
                value: keepAwake,
                label: AppTexts.keepsAwake(keepAwake),
                onChanged: awake.setKeepAwake,
              ),
            ],
          ),
        ],
      );
    });
  }
}
