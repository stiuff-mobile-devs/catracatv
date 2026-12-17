import 'package:catracatv/app/modules/home/controller/home_controller.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:catracatv/app/ui/widgets/status_lines.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// SCTM, refeições pendentes e avisos.
class HomeStatus extends GetView<HomeController> {
  const HomeStatus({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final warning = controller.warning;
      return Wrap(
        spacing: 48,
        runSpacing: 12,
        children: [
          const SctmStatusLine(),
          const PendingMealsStatusLine(),
          if (controller.usingSavedAreas)
            const StatusLine(
              StatusKind.attention,
              Icons.info_outline,
              AppTexts.usingSavedRestaurants,
            ),
          if (warning != null)
            StatusLine(StatusKind.warning, Icons.warning_amber, warning),
        ],
      );
    });
  }
}
