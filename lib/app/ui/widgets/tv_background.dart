import 'package:catracatv/app/ui/app_colors.dart';
import 'package:flutter/material.dart';

/// Fundo padrão das telas, com margem de 5% porque algumas TVs cortam as bordas.
class TvBackground extends StatelessWidget {
  const TvBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: AppColors.darkBlueToBlackGradient,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => Padding(
          padding: EdgeInsets.symmetric(
            horizontal: constraints.maxWidth * 0.05,
            vertical: constraints.maxHeight * 0.05,
          ),
          child: SizedBox.expand(child: child),
        ),
      ),
    );
  }
}
