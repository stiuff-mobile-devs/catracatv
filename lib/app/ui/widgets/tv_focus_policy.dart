import 'package:flutter/material.dart';

/// Escolhe o próximo foco pelas setas. A busca do Flutter erra quando o app
/// está girado, porque lê os cantos de cada item sem desfazer o giro.
///
/// As direções chegam na posição do painel, já convertidas pelo ScreenRotator.
class TvFocusPolicy extends ReadingOrderTraversalPolicy {
  TvFocusPolicy({required this.quarterTurns});

  static const _scrollDuration = Duration(milliseconds: 150);

  /// Folga ao rolar, para a borda do item em foco não ficar cortada.
  static const _scrollMargin = 16.0;

  /// Quartos de volta da tela, no sentido horário.
  final int quarterTurns;

  // A busca original é substituída por inteiro; chamá-la moveria o foco de novo.
  @override
  // ignore: must_call_super
  bool inDirection(FocusNode currentNode, TraversalDirection direction) {
    final scope = currentNode.nearestScope;
    if (scope == null) return false;
    final focused = scope.focusedChild;
    final next = focused == null
        ? findFirstFocus(currentNode)
        : _nearest(focused, scope.traversalDescendants, direction);
    if (next == null || next == focused) return false;

    next.requestFocus();
    final box = next.context?.findRenderObject();
    if (box is RenderBox) {
      box.showOnScreen(
        rect: (Offset.zero & box.size).inflate(_scrollMargin),
        duration: _scrollDuration,
      );
    }
    return true;
  }

  /// O item mais próximo na direção, de preferência alinhado com o atual.
  FocusNode? _nearest(
    FocusNode focused,
    Iterable<FocusNode> candidates,
    TraversalDirection direction,
  ) {
    final from = _Span.of(focused, direction);
    if (from == null) return null;
    // Para quem olha, esquerda e direita nunca trocam de linha.
    final sameRowOnly = direction.index.isOdd != quarterTurns.isOdd;

    FocusNode? best;
    (int, double, double)? bestScore;
    for (final node in candidates) {
      final to = _Span.of(node, direction);
      if (node == focused || to == null || to.center <= from.end) continue;
      final aligned =
          to.sideStart < from.sideEnd && to.sideEnd > from.sideStart;
      if (!aligned && sameRowOnly) continue;
      final score = (
        aligned ? 0 : 1,
        to.start - from.end,
        (to.sideCenter - from.sideCenter).abs(),
      );
      if (bestScore == null || _isBetter(score, bestScore)) {
        best = node;
        bestScore = score;
      }
    }
    return best;
  }

  static bool _isBetter((int, double, double) a, (int, double, double) b) {
    if (a.$1 != b.$1) return a.$1 < b.$1;
    // Itens da mesma linha podem diferir em frações de pixel.
    if ((a.$2 - b.$2).abs() > 1) return a.$2 < b.$2;
    return a.$3 < b.$3;
  }
}

/// Posição de um item medida no sentido da seta: [start] é o lado mais perto
/// de quem vem, [end] o mais longe, e "side" é o eixo perpendicular.
class _Span {
  const _Span(this.start, this.end, this.sideStart, this.sideEnd);

  static _Span? of(FocusNode node, TraversalDirection direction) {
    final box = node.context?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    final rect = MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
    return switch (direction) {
      TraversalDirection.up => _Span(
        -rect.bottom,
        -rect.top,
        rect.left,
        rect.right,
      ),
      TraversalDirection.right => _Span(
        rect.left,
        rect.right,
        rect.top,
        rect.bottom,
      ),
      TraversalDirection.down => _Span(
        rect.top,
        rect.bottom,
        rect.left,
        rect.right,
      ),
      TraversalDirection.left => _Span(
        -rect.right,
        -rect.left,
        rect.top,
        rect.bottom,
      ),
    };
  }

  final double start;
  final double end;
  final double sideStart;
  final double sideEnd;

  double get center => (start + end) / 2;
  double get sideCenter => (sideStart + sideEnd) / 2;
}
