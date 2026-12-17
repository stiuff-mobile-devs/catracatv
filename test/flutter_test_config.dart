import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Carrega a Roboto do Flutter: a fonte padrão dos testes é bem mais larga que
/// a real e acusaria textos cortados que cabem na tela.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final fonts =
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  final roboto = FontLoader('Roboto');
  for (final weight in ['Regular', 'Medium', 'Bold']) {
    roboto.addFont(_read('$fonts/Roboto-$weight.ttf'));
  }
  await roboto.load();
  await (FontLoader(
    'MaterialIcons',
  )..addFont(_read('$fonts/MaterialIcons-Regular.otf'))).load();
  await testMain();
}

Future<ByteData> _read(String path) async =>
    ByteData.sublistView(await File(path).readAsBytes());
