import 'package:catracatv/app/data/settings/screen_orientation.dart';
import 'package:catracatv/app/data/settings/settings_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

/// Orientação da tela em uso, com a vertical como padrão.
class ScreenOrientationService extends GetxService {
  ScreenOrientationService(this._repository);

  static const _loadTimeout = Duration(seconds: 5);

  final SettingsRepository _repository;

  final Rx<ScreenOrientation> current = ScreenOrientation.portrait.obs;

  /// Falha ou demora na leitura não impede o app de abrir: segue na vertical.
  Future<void> load() async {
    try {
      final saved = await _repository.getOrientation().timeout(_loadTimeout);
      if (saved != null) current.value = saved;
    } catch (_) {
      debugPrint('Orientação salva indisponível; usando a vertical.');
    }
  }

  /// Passa para a próxima orientação. Se a gravação falhar, a troca vale até o
  /// app fechar.
  Future<void> toggle() async {
    final next = current.value.next;
    current.value = next;
    try {
      await _repository.saveOrientation(next);
    } catch (_) {
      debugPrint('Não foi possível salvar a orientação.');
    }
  }
}
