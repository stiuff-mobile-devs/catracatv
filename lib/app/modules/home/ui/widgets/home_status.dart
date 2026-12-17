import 'package:catracatv/app/modules/home/controller/home_controller.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// SCTM, refeições pendentes e avisos, sempre com ícone e palavra.
class HomeStatus extends GetView<HomeController> {
  const HomeStatus({super.key});

  static const _ok = Colors.greenAccent;
  static const _attention = Colors.orangeAccent;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final warning = controller.warning;
      return Wrap(
        spacing: 48,
        runSpacing: 12,
        children: [
          _sctm(),
          _pending(),
          if (controller.usingSavedAreas.value)
            const _StatusLine(
              Icons.info_outline,
              AppTexts.usingSavedRestaurants,
              _attention,
            ),
          if (warning != null)
            _StatusLine(Icons.warning_amber, warning, Colors.amber),
        ],
      );
    });
  }

  Widget _sctm() => switch (controller.sctmOnline.value) {
    null => const _StatusLine(
      Icons.sync,
      AppTexts.checkingSctm,
      Colors.white70,
    ),
    true => const _StatusLine(Icons.cloud_done, AppTexts.sctmActive, _ok),
    false => const _StatusLine(
      Icons.cloud_off,
      AppTexts.contingency,
      _attention,
    ),
  };

  Widget _pending() {
    final count = controller.pendingMeals.value;
    if (controller.pendingUnavailable.value) {
      return const _StatusLine(
        Icons.help_outline,
        AppTexts.pendingMealsUnavailable,
        _attention,
      );
    }
    return switch (count) {
      null => const _StatusLine(
        Icons.sync,
        AppTexts.countingPendingMeals,
        Colors.white70,
      ),
      0 => const _StatusLine(
        Icons.check_circle,
        AppTexts.allMealsRegistered,
        _ok,
      ),
      _ => _StatusLine(
        Icons.cloud_upload,
        AppTexts.pendingMeals(count),
        _attention,
      ),
    };
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine(this.icon, this.text, this.color);

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 40),
        const SizedBox(width: 16),
        Flexible(
          child: Text(text, style: TextStyle(color: color, fontSize: 32)),
        ),
      ],
    );
  }
}
