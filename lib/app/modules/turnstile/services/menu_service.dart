import 'package:catracatv/app/data/network/network_guard.dart';
import 'package:catracatv/app/modules/turnstile/data/menu/menu_meal.dart';
import 'package:catracatv/app/modules/turnstile/data/menu/menu_provider.dart';
import 'package:catracatv/app/modules/turnstile/data/menu/menu_repository.dart';
import 'package:catracatv/app/modules/turnstile/services/campus_schedule.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

/// Refeição a mostrar. [latestPublished] quando não há uma para hoje ou para
/// depois e aparece a última já servida.
class MenuSelection {
  const MenuSelection(this.meal, {this.latestPublished = false});

  final MenuMeal meal;
  final bool latestPublished;
}

/// A refeição que ainda não acabou mais próxima; sem ela, a última servida.
/// `null` quando o RU não tem nenhuma.
MenuSelection? selectMeal(List<MenuMeal> meals, String campus, DateTime now) {
  final ofCampus = meals.where((meal) => meal.campus == campus).toList()
    ..sort((a, b) => a.date.compareTo(b.date));
  for (final meal in ofCampus) {
    if (now.isBefore(shiftEnd(meal))) return MenuSelection(meal);
  }
  if (ofCampus.isEmpty) return null;
  return MenuSelection(ofCampus.last, latestPublished: true);
}

/// Busca automática só se nunca tentou, se já passou [MenuService.interval]
/// ou se o relógio voltou para antes da última tentativa.
/// Motivo da falha para o log: só o tipo e o código, nunca a mensagem.
String _reason(Object error) => switch (error) {
  MenuUnavailableException() => 'Firebase do cardápio não configurado',
  NetworkException() => 'sem resposta a tempo',
  FirebaseException(:final code) => 'Firebase: $code',
  _ => error.runtimeType.toString(),
};

bool isRefreshDue(DateTime? lastAttempt, DateTime now) =>
    lastAttempt == null ||
    lastAttempt.isAfter(now) ||
    now.difference(lastAttempt) >= MenuService.interval;

/// Mantém o cardápio guardado e o atualiza no máximo a cada 30 minutos, fora o
/// pedido do operador.
class MenuService {
  MenuService(this._repository, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  static const interval = Duration(minutes: 30);

  final MenuRepository _repository;
  final DateTime Function() _now;

  final RxList<MenuMeal> meals = <MenuMeal>[].obs;
  final RxBool loaded = false.obs;
  final RxBool refreshing = false.obs;

  DateTime now() => _now();

  MenuSelection? selectionFor(String campus) =>
      selectMeal(meals, campus, _now());

  /// Lê a cópia do aparelho e busca no servidor se já estiver na hora. Com
  /// [refreshNow], busca de qualquer jeito, como ao entrar num RU.
  Future<void> load({bool refreshNow = false}) async {
    meals.assignAll(await _repository.readSaved());
    loaded.value = true;
    await (refreshNow ? refresh() : refreshIfDue());
  }

  Future<void> refreshIfDue() async {
    if (isRefreshDue(await _repository.lastAttempt(), _now())) await refresh();
  }

  /// Busca agora. Sem resposta, continua com a cópia guardada.
  Future<void> refresh() async {
    if (refreshing.value) return;
    refreshing.value = true;
    try {
      meals.assignAll(
        await _repository.fetch(now: _now(), campuses: menuCampuses),
      );
      debugPrint('Cardápio atualizado: ${meals.length} refeições guardadas.');
    } catch (e) {
      debugPrint(
        'Cardápio não atualizado (${_reason(e)}); usando a cópia guardada.',
      );
    } finally {
      refreshing.value = false;
    }
  }
}
