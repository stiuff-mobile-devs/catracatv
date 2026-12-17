import 'package:wakelock_plus/wakelock_plus.dart';

/// Impede, ou não, que a tela apague enquanto o app está na frente.
class ScreenAwakeProvider {
  Future<void> apply({required bool keepAwake}) =>
      WakelockPlus.toggle(enable: keepAwake);
}
