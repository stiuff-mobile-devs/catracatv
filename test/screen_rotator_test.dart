import 'package:catracatv/app/data/settings/screen_orientation.dart';
import 'package:catracatv/app/ui/widgets/screen_rotator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final orientation in ScreenOrientation.values) {
    // Um teste por seta: o Flutter guarda o caminho do foco, e a seta oposta
    // voltaria para a origem.
    for (final (key, expected) in [
      (LogicalKeyboardKey.arrowUp, 'cima'),
      (LogicalKeyboardKey.arrowDown, 'baixo'),
      (LogicalKeyboardKey.arrowLeft, 'esquerda'),
      (LogicalKeyboardKey.arrowRight, 'direita'),
    ]) {
      testWidgets('seta leva para $expected, ${orientation.name}', (
        tester,
      ) async {
        final nodes = {
          for (final name in ['centro', 'cima', 'baixo', 'esquerda', 'direita'])
            name: FocusNode(debugLabel: name),
        };
        addTearDown(() {
          for (final node in nodes.values) {
            node.dispose();
          }
        });

        Widget target(String name, Alignment alignment) => Align(
          alignment: alignment,
          child: Focus(
            focusNode: nodes[name],
            child: const SizedBox(width: 100, height: 100),
          ),
        );

        await tester.pumpWidget(
          MaterialApp(
            builder: (_, child) => ScreenRotator(
              quarterTurns: orientation.quarterTurns,
              child: child!,
            ),
            home: Stack(
              children: [
                target('centro', Alignment.center),
                target('cima', Alignment.topCenter),
                target('baixo', Alignment.bottomCenter),
                target('esquerda', Alignment.centerLeft),
                target('direita', Alignment.centerRight),
              ],
            ),
          ),
        );

        nodes['centro']!.requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(key);
        await tester.pump();
        expect(nodes[expected]!.hasPrimaryFocus, isTrue);
      });
    }
  }
}
