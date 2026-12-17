import 'package:flutter/material.dart';

/// Logo da UFF em branco, com a mesma animação suave do UFF Mobile Plus.
class AnimatedUffLogo extends StatefulWidget {
  const AnimatedUffLogo({super.key, required this.width});

  final double width;

  @override
  State<AnimatedUffLogo> createState() => _AnimatedUffLogoState();
}

class _AnimatedUffLogoState extends State<AnimatedUffLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat(reverse: true);

  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOut,
  );
  late final _offsetY = Tween<double>(begin: -6, end: 6).animate(_curve);
  late final _scale = Tween<double>(begin: 0.97, end: 1.03).animate(_curve);
  late final _opacity = Tween<double>(begin: 0.88, end: 1).animate(_curve);

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, _offsetY.value),
        child: Transform.scale(scale: _scale.value, child: child),
      ),
      child: FadeTransition(
        opacity: _opacity,
        child: Image.asset(
          'assets/logos/uff_logo.png',
          width: widget.width,
          // O original é azul: pinta de branco para aparecer no fundo escuro.
          color: Colors.white,
          // O arquivo tem cerca de 2000 px; reduz para poupar memória da TV.
          cacheWidth: 1120,
          semanticLabel: 'UFF',
        ),
      ),
    );
  }
}
