import 'package:catracatv/app/modules/settings/controller/settings_controller.dart';
import 'package:catracatv/app/modules/settings/ui/widgets/settings_section.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:catracatv/app/ui/widgets/status_lines.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DeviceStatusSection extends GetView<SettingsController> {
  const DeviceStatusSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final reason = controller.contingencyReason;
      return SettingsSection(
        title: AppTexts.deviceStatus,
        children: [
          const InternetStatusLine(),
          reason == null
              ? const SctmStatusLine()
              : StatusLine(StatusKind.attention, Icons.cloud_off, reason),
          const PendingMealsStatusLine(),
          const ClockStatusLine(),
        ],
      );
    });
  }
}
