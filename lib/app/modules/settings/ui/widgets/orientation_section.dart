import 'package:catracatv/app/data/settings/screen_orientation.dart';
import 'package:catracatv/app/modules/settings/controller/settings_controller.dart';
import 'package:catracatv/app/modules/settings/ui/widgets/orientation_drawing.dart';
import 'package:catracatv/app/modules/settings/ui/widgets/settings_section.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:catracatv/app/ui/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OrientationSection extends GetView<SettingsController> {
  const OrientationSection({super.key});

  static String labelFor(ScreenOrientation orientation) =>
      switch (orientation) {
        ScreenOrientation.portrait => AppTexts.portrait,
        ScreenOrientation.portraitReversed => AppTexts.portraitReversed,
        ScreenOrientation.landscape => AppTexts.landscape,
      };

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final current = controller.orientation;
      return SettingsSection(
        title: AppTexts.screenOrientation,
        children: [
          Row(
            spacing: 20,
            children: [
              for (final orientation in ScreenOrientation.values)
                Expanded(
                  child: _OrientationCard(
                    key: ValueKey(orientation),
                    orientation: orientation,
                    selected: orientation == current,
                    focusNode: controller.orientationFocus[orientation]!,
                    onPressed: () => controller.selectOrientation(orientation),
                  ),
                ),
            ],
          ),
        ],
      );
    });
  }
}

class _OrientationCard extends StatelessWidget {
  const _OrientationCard({
    super.key,
    required this.orientation,
    required this.selected,
    required this.focusNode,
    required this.onPressed,
  });

  final ScreenOrientation orientation;
  final bool selected;
  final FocusNode focusNode;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TvFocusable(
      autofocus: selected,
      focusNode: focusNode,
      onPressed: onPressed,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: OrientationDrawing(orientation)),
              const SizedBox(height: 8),
              Text(
                OrientationSection.labelFor(orientation),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 28),
              ),
              Text(
                switch (orientation) {
                  ScreenOrientation.portrait => AppTexts.tvBaseRight,
                  ScreenOrientation.portraitReversed => AppTexts.tvBaseLeft,
                  ScreenOrientation.landscape => AppTexts.tvBaseBottom,
                },
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 24),
              ),
            ],
          ),
          if (selected)
            const Positioned(
              top: 0,
              right: 12,
              child: Icon(Icons.check_circle, color: Colors.white, size: 40),
            ),
        ],
      ),
    );
  }
}
