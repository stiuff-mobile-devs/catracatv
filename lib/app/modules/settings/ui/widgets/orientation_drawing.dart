import 'package:catracatv/app/data/settings/screen_orientation.dart';
import 'package:flutter/material.dart';

/// Desenho da TV pendurada, com o conteúdo em pé. A barra grossa é a base do
/// aparelho: é ela que diferencia as duas posições verticais.
class OrientationDrawing extends StatelessWidget {
  const OrientationDrawing(this.orientation, {super.key});

  static const _size = Size(150, 130);

  final ScreenOrientation orientation;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: _size, painter: _TvPainter(orientation));
}

class _TvPainter extends CustomPainter {
  const _TvPainter(this.orientation);

  final ScreenOrientation orientation;

  @override
  void paint(Canvas canvas, Size size) {
    final landscape = orientation == ScreenOrientation.landscape;
    final panel = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: landscape ? 136 : 76,
      height: landscape ? 76 : 120,
    );
    final line = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5;
    final fill = Paint()..color = Colors.white;

    canvas.drawRRect(
      RRect.fromRectAndRadius(panel, const Radius.circular(8)),
      line,
    );

    // Para o conteúdo ficar em pé, a TV é girada para o lado contrário dele.
    const thickness = 12.0;
    final base = switch (orientation) {
      ScreenOrientation.landscape => Rect.fromLTWH(
        panel.left + 34,
        panel.bottom + 4,
        panel.width - 68,
        thickness,
      ),
      ScreenOrientation.portrait => Rect.fromLTWH(
        panel.right + 4,
        panel.top + 28,
        thickness,
        panel.height - 56,
      ),
      ScreenOrientation.portraitReversed => Rect.fromLTWH(
        panel.left - 4 - thickness,
        panel.top + 28,
        thickness,
        panel.height - 56,
      ),
    };
    canvas.drawRRect(
      RRect.fromRectAndRadius(base, const Radius.circular(4)),
      fill,
    );

    // Uma pessoa e duas linhas de texto, sempre em pé.
    final person = landscape
        ? panel.centerLeft + const Offset(38, 0)
        : panel.topCenter + const Offset(0, 38);
    canvas
      ..drawCircle(person - const Offset(0, 12), 9, fill)
      ..drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(person.dx - 16, person.dy + 1, 32, 16),
          topLeft: const Radius.circular(14),
          topRight: const Radius.circular(14),
        ),
        fill,
      );
    final text = landscape
        ? panel.center + const Offset(0, -12)
        : Offset(panel.left + 16, panel.top + 72);
    for (final (index, width) in const [(0, 44.0), (1, 30.0)]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(text.dx, text.dy + index * 16, width, 7),
          const Radius.circular(3),
        ),
        fill,
      );
    }
  }

  @override
  bool shouldRepaint(_TvPainter oldDelegate) =>
      oldDelegate.orientation != orientation;
}
