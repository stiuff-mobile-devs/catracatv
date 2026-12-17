import 'package:flutter/material.dart';

/// Logo da UFF em branco, para o fundo escuro do app.
class UffLogo extends StatelessWidget {
  const UffLogo({super.key, required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/logos/uff_logo.png',
      width: width,
      // O original é azul: pinta de branco para aparecer no fundo escuro.
      color: Colors.white,
      // O arquivo tem cerca de 2000 px; reduz para poupar memória da TV.
      cacheWidth: 1120,
      semanticLabel: 'UFF',
    );
  }
}
