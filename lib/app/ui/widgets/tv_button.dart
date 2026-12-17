import 'package:catracatv/app/ui/app_colors.dart';
import 'package:flutter/material.dart';

/// Botão para o controle remoto: em foco, ganha borda branca e cresce um pouco.
class TvButton extends StatefulWidget {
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
  State<TvButton> createState() => _TvButtonState();
}

class _TvButtonState extends State<TvButton> {
  static const _duration = Duration(milliseconds: 150);

  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: FocusableActionDetector(
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        onFocusChange: (focused) => setState(() => _focused = focused),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onPressed();
              return null;
            },
          ),
        },
        child: GestureDetector(
          onTap: widget.onPressed,
          child: AnimatedScale(
            scale: _focused ? 1.05 : 1,
            duration: _duration,
            child: AnimatedContainer(
              duration: _duration,
              width: widget.width,
              padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 20),
              decoration: BoxDecoration(
                color: _focused ? AppColors.mediumBlue : Colors.white12,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _focused ? Colors.white : Colors.transparent,
                  width: 6,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.icon != null) ...[
                    Icon(widget.icon, color: Colors.white, size: 40),
                    const SizedBox(width: 20),
                  ],
                  Text(
                    widget.label,
                    style: const TextStyle(color: Colors.white, fontSize: 36),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
