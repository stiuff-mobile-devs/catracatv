import 'package:catracatv/app/data/settings/screen_awake_provider.dart';
import 'package:catracatv/app/data/settings/settings_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

/// Mantém a tela ligada durante o atendimento. Vem ligado.
class ScreenAwakeService extends GetxService {
  ScreenAwakeService(this._provider, this._settings);

  static const _loadTimeout = Duration(seconds: 5);

  final ScreenAwakeProvider _provider;
  final SettingsRepository _settings;

  final RxBool keepAwake = true.obs;

  Future<void> load() async {
    try {
      keepAwake.value = await _settings.getKeepsScreenAwake().timeout(
        _loadTimeout,
      );
    } catch (_) {
      debugPrint('Preferência de tela ligada indisponível.');
    }
    await _apply();
  }

  Future<void> setKeepAwake(bool value) async {
    keepAwake.value = value;
    await _apply();
    try {
      await _settings.saveKeepsScreenAwake(value);
    } catch (_) {
      debugPrint('Não foi possível salvar a preferência de tela ligada.');
    }
  }

  Future<void> _apply() async {
    try {
      await _provider.apply(keepAwake: keepAwake.value);
    } catch (_) {
      debugPrint('Não foi possível mudar o modo de tela ligada.');
    }
  }
}
