import 'package:catracatv/app/data/settings/screen_orientation.dart';
import 'package:catracatv/app/data/settings/settings_provider.dart';

/// Traduz as preferências gravadas para os tipos do app.
class SettingsRepository {
  SettingsRepository(this._provider);

  static const _orientationKey = 'screen_orientation';

  final SettingsProvider _provider;

  /// Retorna `null` quando nada foi escolhido ou o valor é desconhecido.
  Future<ScreenOrientation?> getOrientation() async {
    final saved = await _provider.read(_orientationKey);
    return ScreenOrientation.values.asNameMap()[saved];
  }

  Future<void> saveOrientation(ScreenOrientation orientation) =>
      _provider.write(_orientationKey, orientation.name);
}
