import 'package:catracatv/app/data/sctm/area.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:catracatv/app/ui/widgets/settings_button.dart';
import 'package:catracatv/app/ui/widgets/tv_background.dart';
import 'package:catracatv/app/ui/widgets/tv_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Tela provisória: será substituída no módulo da catraca.
class TurnstilePage extends StatelessWidget {
  const TurnstilePage({super.key, required this.area});

  final Area area;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: TvBackground(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                area.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 72,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                AppTexts.turnstileUnderConstruction,
                style: TextStyle(color: Colors.white, fontSize: 48),
              ),
              const SizedBox(height: 64),
              TvButton(
                autofocus: true,
                icon: Icons.arrow_back,
                label: AppTexts.back,
                onPressed: Get.back,
              ),
              const SizedBox(height: 24),
              const SettingsButton(),
            ],
          ),
        ),
      ),
    );
  }
}
