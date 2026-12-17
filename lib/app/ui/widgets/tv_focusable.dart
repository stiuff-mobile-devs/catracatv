import 'package:catracatv/app/ui/app_colors.dart';
import 'package:flutter/material.dart';

/// Base do que se escolhe pelo controle remoto: em foco, ganha borda branca e
/// cresce um pouco.
class TvFocusable extends StatefulWidget {
  const TvFocusable({
    super.key,
    required this.onPressed,
    required this.child,
    this.autofocus = false,
    this.focusNode,
    this.width,
    this.padding = EdgeInsets.zero,
  });

  final VoidCallback onPressed;
  final Widget child;
  final bool autofocus;
  final FocusNode? focusNode;
  final double? width;
  final EdgeInsets padding;

  @override
  State<TvFocusable> createState() => _TvFocusableState();
}

class _TvFocusableState extends State<TvFocusable> {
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
              padding: widget.padding,
              decoration: BoxDecoration(
                color: _focused ? AppColors.mediumBlue : Colors.white12,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _focused ? Colors.white : Colors.transparent,
                  width: 6,
                ),
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
