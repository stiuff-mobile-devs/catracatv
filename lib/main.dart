import 'dart:async';

import 'package:catracatv/app/bindings/initial_bindings.dart';
import 'package:catracatv/app/catraca_tv_app.dart';
import 'package:catracatv/app/data/services/screen_awake_service.dart';
import 'package:catracatv/app/data/services/screen_orientation_service.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  InitialBindings().dependencies();

  // Antes da primeira tela, para a splash já abrir na posição certa.
  await Get.find<ScreenOrientationService>().load();

  // Não faz a abertura esperar.
  unawaited(Get.find<ScreenAwakeService>().load());

  runApp(const CatracaTvApp());
}
