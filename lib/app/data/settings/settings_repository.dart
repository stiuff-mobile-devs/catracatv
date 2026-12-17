import 'dart:convert';

import 'package:catracatv/app/data/sctm/area.dart';
import 'package:catracatv/app/data/settings/screen_orientation.dart';
import 'package:catracatv/app/data/settings/settings_provider.dart';

/// Traduz as preferências gravadas para os tipos do app.
class SettingsRepository {
  SettingsRepository(this._provider);

  static const _orientationKey = 'screen_orientation';
  static const _areasKey = 'last_areas';
  static const _selectedAreaKey = 'selected_area';
  static const _opensDirectlyKey = 'opens_turnstile_directly';
  static const _keepsAwakeKey = 'keeps_screen_awake';

  final SettingsProvider _provider;

  /// Retorna `null` quando nada foi escolhido ou o valor é desconhecido.
  Future<ScreenOrientation?> getOrientation() async {
    final saved = await _provider.read(_orientationKey);
    return ScreenOrientation.values.asNameMap()[saved];
  }

  Future<void> saveOrientation(ScreenOrientation orientation) =>
      _provider.write(_orientationKey, orientation.name);

  /// Última lista de restaurantes recebida do SCTM, ou vazia.
  Future<List<Area>> getAreas() async {
    final saved = await _provider.read(_areasKey);
    if (saved == null) return const [];
    return [
      for (final item in jsonDecode(saved) as List)
        Area.fromJson(item as Map<String, dynamic>),
    ];
  }

  Future<void> saveAreas(List<Area> areas) =>
      _provider.write(_areasKey, jsonEncode(areas));

  /// Último restaurante em que a catraca foi aberta.
  Future<Area?> getSelectedArea() async {
    final saved = await _provider.read(_selectedAreaKey);
    return saved == null
        ? null
        : Area.fromJson(jsonDecode(saved) as Map<String, dynamic>);
  }

  Future<void> saveSelectedArea(Area area) =>
      _provider.write(_selectedAreaKey, jsonEncode(area));

  Future<bool> getOpensTurnstileDirectly() => _readFlag(_opensDirectlyKey);

  Future<void> saveOpensTurnstileDirectly(bool value) =>
      _provider.write(_opensDirectlyKey, '$value');

  Future<bool> getKeepsScreenAwake() => _readFlag(_keepsAwakeKey);

  Future<void> saveKeepsScreenAwake(bool value) =>
      _provider.write(_keepsAwakeKey, '$value');

  /// As duas preferências vêm ligadas.
  Future<bool> _readFlag(String key) async =>
      await _provider.read(key) != 'false';
}
