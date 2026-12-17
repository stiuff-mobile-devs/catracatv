import 'package:catracatv/app/modules/login/controller/login_status.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:catracatv/app/ui/widgets/tv_button.dart';
import 'package:flutter/material.dart';

/// Botões do login. Quando aparece o de tentar de novo, o foco vai para ele;
/// quando some, o foco volta para o login manual e nunca se perde.
class LoginActions extends StatefulWidget {
  const LoginActions({
    super.key,
    required this.status,
    required this.onRetry,
    required this.onSignInManually,
    required this.onRotateScreen,
  });

  final LoginStatus status;
  final VoidCallback onRetry;
  final VoidCallback onSignInManually;
  final VoidCallback onRotateScreen;

  @override
  State<LoginActions> createState() => _LoginActionsState();
}

class _LoginActionsState extends State<LoginActions> {
  static const _buttonWidth = 620.0;

  final _retryFocus = FocusNode();
  final _manualFocus = FocusNode();

  @override
  void didUpdateWidget(LoginActions oldWidget) {
    super.didUpdateWidget(oldWidget);
    final canRetry = widget.status.canRetry;
    if (canRetry == oldWidget.status.canRetry) return;

    final retryHadFocus = _retryFocus.hasFocus;
    if (!canRetry && !retryHadFocus) return;
    // O botão novo só existe depois deste quadro.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      (canRetry ? _retryFocus : _manualFocus).requestFocus();
    });
  }

  @override
  void dispose() {
    _retryFocus.dispose();
    _manualFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canRetry = widget.status.canRetry;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (canRetry) ...[
          TvButton(
            key: const ValueKey('retry'),
            width: _buttonWidth,
            focusNode: _retryFocus,
            autofocus: true,
            icon: Icons.refresh,
            label: switch (widget.status) {
              LoginStatus.codeExpired => AppTexts.generateNewCode,
              LoginStatus.manualUnavailable => AppTexts.backToQrCode,
              _ => AppTexts.tryAgain,
            },
            onPressed: widget.onRetry,
          ),
          const SizedBox(height: 24),
        ],
        TvButton(
          key: const ValueKey('manual'),
          width: _buttonWidth,
          focusNode: _manualFocus,
          autofocus: !canRetry,
          icon: Icons.account_circle_outlined,
          label: AppTexts.signInManually,
          onPressed: widget.onSignInManually,
        ),
        const SizedBox(height: 24),
        TvButton(
          key: const ValueKey('rotate'),
          width: _buttonWidth,
          icon: Icons.screen_rotation,
          label: AppTexts.rotateScreen,
          onPressed: widget.onRotateScreen,
        ),
      ],
    );
  }
}
