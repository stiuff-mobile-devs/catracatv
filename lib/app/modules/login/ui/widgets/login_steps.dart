import 'package:catracatv/app/ui/app_colors.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:flutter/material.dart';

/// Passo a passo para aprovar o login no celular.
class LoginSteps extends StatelessWidget {
  const LoginSteps({super.key, required this.userCode});

  /// Código a digitar no celular, ou `null` enquanto não houver um válido.
  final String? userCode;

  static const _stepStyle = TextStyle(color: Colors.white, fontSize: 38);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(AppTexts.loginStepScan, style: _stepStyle),
        const SizedBox(height: 16),
        const Text(AppTexts.loginStepCode, style: _stepStyle),
        Padding(
          padding: const EdgeInsets.only(left: 44, top: 4, bottom: 4),
          child: Text(
            userCode ?? AppTexts.loginNoCode,
            style: const TextStyle(
              color: AppColors.lightBlue,
              fontSize: 92,
              fontWeight: FontWeight.w700,
              letterSpacing: 6,
            ),
          ),
        ),
        const Text(AppTexts.loginStepAccount, style: _stepStyle),
      ],
    );
  }
}
