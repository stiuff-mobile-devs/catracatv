import 'package:catracatv/app/modules/login/controller/login_status.dart';
import 'package:catracatv/app/modules/login/ui/widgets/login_status_message.dart';
import 'package:catracatv/app/ui/app_colors.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// Cartão branco do QR code. Sem um código válido, mostra a situação no lugar,
/// com o mesmo tamanho.
class LoginQrCard extends StatelessWidget {
  const LoginQrCard({super.key, required this.status, required this.qrData});

  static const _size = 440.0;

  final LoginStatus status;
  final String qrData;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _size,
      height: _size,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
      ),
      child: switch (status) {
        LoginStatus.waitingApproval => QrImageView(
          data: qrData,
          padding: EdgeInsets.zero,
          semanticsLabel: AppTexts.loginQrLabel,
        ),
        LoginStatus.generatingCode => const Center(
          child: SizedBox.square(
            dimension: 120,
            child: CircularProgressIndicator(
              strokeWidth: 10,
              color: AppColors.mediumBlue,
            ),
          ),
        ),
        _ => Icon(
          LoginStatusMessage.iconFor(status),
          size: 220,
          color: AppColors.darkBlue,
        ),
      },
    );
  }
}
