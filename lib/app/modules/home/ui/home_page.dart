import 'package:catracatv/app/modules/home/controller/home_controller.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:catracatv/app/ui/widgets/tv_background.dart';
import 'package:catracatv/app/ui/widgets/tv_button.dart';
import 'package:catracatv/app/ui/widgets/uff_logo.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Tela provisória: será substituída no módulo da home.
class HomePage extends GetView<HomeController> {
  const HomePage({super.key});

  static const _buttonWidth = 620.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: TvBackground(
        child: Center(
          child: Obx(() {
            final warning = controller.warning;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const UffLogo(width: 280),
                const SizedBox(height: 48),
                const Text(
                  AppTexts.homeUnderConstruction,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 64,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  AppTexts.operatorLabel(controller.operatorName),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 40),
                ),
                if (warning != null) ...[
                  const SizedBox(height: 32),
                  _Warning(warning),
                ],
                const SizedBox(height: 64),
                ...controller.confirmingSignOut.value
                    ? _confirmationButtons()
                    : _mainButtons(),
              ],
            );
          }),
        ),
      ),
    );
  }

  List<Widget> _mainButtons() => [
    TvButton(
      key: const ValueKey('rotate'),
      width: _buttonWidth,
      autofocus: true,
      icon: Icons.screen_rotation,
      label: AppTexts.rotateScreen,
      onPressed: controller.toggleOrientation,
    ),
    const SizedBox(height: 24),
    TvButton(
      key: const ValueKey('signOut'),
      width: _buttonWidth,
      icon: Icons.logout,
      label: AppTexts.signOut,
      onPressed: controller.askSignOut,
    ),
  ];

  // Sair sem querer, com a TV sem internet, impediria de voltar.
  List<Widget> _confirmationButtons() => [
    const Text(
      AppTexts.signOutQuestion,
      textAlign: TextAlign.center,
      style: TextStyle(color: Colors.white, fontSize: 36),
    ),
    const SizedBox(height: 32),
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
  ];
}

class _Warning extends StatelessWidget {
  const _Warning(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.warning_amber, color: Colors.amber, size: 44),
        const SizedBox(width: 16),
        Flexible(
          child: Text(
            text,
            style: const TextStyle(color: Colors.amber, fontSize: 32),
          ),
        ),
      ],
    );
  }
}
