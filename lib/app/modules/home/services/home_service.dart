import 'package:catracatv/app/data/meals/meals_repository.dart';
import 'package:catracatv/app/data/sctm/area.dart';
import 'package:catracatv/app/data/sctm/sctm_repository.dart';
import 'package:catracatv/app/data/services/session_service.dart';
import 'package:catracatv/app/data/settings/settings_repository.dart';
import 'package:flutter/foundation.dart';

/// Restaurantes, situação do SCTM e refeições pendentes.
class HomeService {
  HomeService(this._sctm, this._settings, this._meals, this._session);

  static const _tokenTimeout = Duration(seconds: 5);

  final SctmRepository _sctm;
  final SettingsRepository _settings;
  final MealsRepository _meals;
  final SessionService _session;

  /// Restaurantes sem usar a internet: os últimos do SCTM ou a lista fixa.
  Future<List<Area>> localAreas() async {
    try {
      final saved = await _settings.getAreas();
      if (saved.isNotEmpty) return saved;
    } catch (_) {
      debugPrint('Restaurantes salvos indisponíveis.');
    }
    return fallbackAreas;
  }

  /// Restaurantes do SCTM, ou `null` se ele falhar ou não enviar nenhum.
  Future<List<Area>?> fetchAreas() async {
    final List<Area> areas;
    try {
      areas = await _sctm.getAreas(await _googleToken());
    } catch (_) {
      return null;
    }
    if (areas.isEmpty) return null;
    try {
      await _settings.saveAreas(areas);
    } catch (_) {
      debugPrint('Não foi possível salvar os restaurantes.');
    }
    return areas;
  }

  Future<bool> isSctmAvailable() async {
    try {
      return await _sctm.isAvailable();
    } catch (_) {
      return false;
    }
  }

  /// Retorna `null` quando não dá para saber.
  Future<int?> countPending() async {
    try {
      return await _meals.countPending();
    } catch (_) {
      debugPrint('Refeições pendentes indisponíveis.');
      return null;
    }
  }

  Future<Area?> lastSelected() async {
    try {
      return await _settings.getSelectedArea();
    } catch (_) {
      debugPrint('Último restaurante indisponível.');
      return null;
    }
  }

  Future<void> select(Area area) async {
    try {
      await _settings.saveSelectedArea(area);
    } catch (_) {
      debugPrint('Não foi possível salvar o restaurante escolhido.');
    }
  }

  /// Sem token a chamada segue, como no UFF Mobile Plus: quem recusa é o SCTM.
  Future<String> _googleToken() async {
    try {
      return await _session.getIdToken().timeout(_tokenTimeout);
    } catch (_) {
      debugPrint('Token do Google indisponível.');
      return '';
    }
  }
}
