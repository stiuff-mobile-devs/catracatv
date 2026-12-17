import 'package:catracatv/app/ui/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';

/// Botão para o controle remoto.
class TvButton extends StatelessWidget {
  const TvButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.autofocus = false,
    this.focusNode,
    this.width,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final bool autofocus;
  final FocusNode? focusNode;

  /// Largura fixa, para alinhar botões empilhados. Sem ela, segue o texto.
  final double? width;

  @override
  Widget build(BuildContext context) {
    return TvFocusable(
      onPressed: onPressed,
      autofocus: autofocus,
      focusNode: focusNode,
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, color: Colors.white, size: 40),
            const SizedBox(width: 20),
          ],
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 36),
          ),
        ],
      ),
    );
  }
}
