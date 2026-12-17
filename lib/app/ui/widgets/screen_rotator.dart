import 'package:catracatv/app/ui/widgets/tv_focus_policy.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Gira o app inteiro e o desenha numa tela de referência com 1080 px no lado
/// menor, ajustada ao painel. Assim, as medidas valem em 720p, 1080p e 4K.
class ScreenRotator extends StatelessWidget {
  const ScreenRotator({
    super.key,
    required this.quarterTurns,
    required this.child,
  });

  static const referenceShortestSide = 1080.0;
  static const _fallbackPanel = Size(1920, 1080);

  /// Quartos de volta no sentido horário.
  final int quarterTurns;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Shortcuts(
      shortcuts: _rotatedArrows(quarterTurns),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Na abertura, o Android pode informar uma tela de tamanho zero.
          final panel = constraints.biggest.isEmpty
              ? _fallbackPanel
              : constraints.biggest;
          final visible = quarterTurns.isOdd ? panel.flipped : panel;
          final scale = visible.shortestSide / referenceShortestSide;
          final reference = visible / scale;
          final media = MediaQuery.of(context);

          return RotatedBox(
            quarterTurns: quarterTurns,
            child: FittedBox(
              fit: BoxFit.fill,
              child: SizedBox.fromSize(
                size: reference,
                child: MediaQuery(
                  data: media.copyWith(
                    size: reference,
                    devicePixelRatio: media.devicePixelRatio * scale,
                    // As margens do sistema são as do painel sem giro; as telas
                    // já têm margem própria.
                    padding: EdgeInsets.zero,
                    viewPadding: EdgeInsets.zero,
                    viewInsets: EdgeInsets.zero,
                    // Os tamanhos já são pensados para leitura a distância.
                    textScaler: TextScaler.noScaling,
                  ),
                  child: FocusTraversalGroup(
                    policy: TvFocusPolicy(quarterTurns: quarterTurns),
                    child: child,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// O Flutter procura o próximo foco na posição do painel, sem giro. Aqui,
  /// cada seta vira a direção correspondente ao que a pessoa vê.
  static Map<ShortcutActivator, Intent> _rotatedArrows(int quarterTurns) {
    const keys = [
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowLeft,
    ];
    const directions = [
      TraversalDirection.up,
      TraversalDirection.right,
      TraversalDirection.down,
      TraversalDirection.left,
    ];
    return {
      for (var i = 0; i < keys.length; i++)
        SingleActivator(keys[i]): DirectionalFocusIntent(
          directions[(i + quarterTurns) % directions.length],
        ),
    };
  }
}
