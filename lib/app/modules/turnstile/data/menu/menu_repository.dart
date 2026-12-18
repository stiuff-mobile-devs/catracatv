import 'dart:convert';

import 'package:catracatv/app/modules/turnstile/data/menu/menu_cache_provider.dart';
import 'package:catracatv/app/modules/turnstile/data/menu/menu_meal.dart';
import 'package:catracatv/app/modules/turnstile/data/menu/menu_provider.dart';
import 'package:flutter/foundation.dart';

/// Junta o Firestore e a cópia do aparelho. Guarda, por RU, o cardápio de hoje
/// em diante e o último já servido, que aparece quando não há outro.
class MenuRepository {
  MenuRepository(this._remote, this._cache);

  static const _mealsKey = 'meals';
  static const _lastAttemptKey = 'last_attempt';
  static const _lastLatestKey = 'last_latest_search';

  /// A busca na coleção `meals` custa várias leituras: no máximo uma por dia.
  static const latestSearchInterval = Duration(hours: 24);

  final MenuProvider _remote;
  final MenuCacheProvider _cache;

  /// Cardápio guardado. Uma cópia ilegível vale como vazia.
  Future<List<MenuMeal>> readSaved() async {
    try {
      final raw = await _cache.read(_mealsKey);
      if (raw == null) return const [];
      return [
        for (final item in jsonDecode(raw) as List)
          if (item case final Map<String, dynamic> map)
            ?MenuMeal.fromMap(map, map['campus']?.toString() ?? ''),
      ];
    } catch (_) {
      debugPrint('Cardápio guardado ilegível.');
      return const [];
    }
  }

  Future<DateTime?> lastAttempt() => _readTime(_lastAttemptKey);

  /// Busca no servidor e guarda o resultado. A tentativa é anotada antes, para
  /// uma falha também esperar o próximo intervalo. Lança se não conseguir.
  Future<List<MenuMeal>> fetch({
    required DateTime now,
    required Set<String> campuses,
  }) async {
    await _writeTime(_lastAttemptKey, now);
    final saved = await readSaved();
    final document = await _remote.fetchMenuDocument();

    final today = DateTime(now.year, now.month, now.day);
    var meals = _keep([
      ..._fromDocument(document),
      ...saved.where((m) => m.date.isBefore(today)),
    ], today);

    // O documento só tem hoje e o futuro. Sem nada guardado de um RU, procura
    // o último cardápio publicado dele na coleção `meals`.
    final missing = campuses.difference({for (final m in meals) m.campus});
    if (missing.isNotEmpty && await _latestSearchDue(now)) {
      await _writeTime(_lastLatestKey, now);
      final latest = await _remote.fetchLatestMeals();
      meals = _keep([...meals, ..._fromMeals(latest)], today);
    }

    await _cache.write(
      _mealsKey,
      jsonEncode([for (final meal in meals) meal.toMap()]),
    );
    return meals;
  }

  static List<MenuMeal> _fromDocument(Map<String, dynamic> document) => [
    if (document['refeicoes'] case final Map<dynamic, dynamic> campuses)
      for (final MapEntry(key: campus, value: byKey) in campuses.entries)
        if (byKey case final Map<dynamic, dynamic> entries)
          for (final fields in entries.values)
            if (fields case final Map<dynamic, dynamic> map)
              ?MenuMeal.fromMap(
                Map<String, dynamic>.from(map),
                campus.toString(),
              ),
  ];

  // Na coleção `meals`, a refeição excluída tem `open` igual a 0.
  static List<MenuMeal> _fromMeals(List<Map<String, dynamic>> docs) => [
    for (final doc in docs)
      if (doc['open'] != 0 && doc['open'] != false)
        ?MenuMeal.fromMap(doc, _campusCode(doc['campus'])),
  ];

  // Algumas refeições antigas de `meals` guardam o nome do RU, não a sigla.
  static const _campusByName = {
    'Gragoatá': 'gr',
    'Praia Vermelha': 'pv',
    'Reitoria': 're',
    'Veterinária': 've',
    'HUAP': 'hu',
  };

  static String _campusCode(Object? campus) {
    final text = campus?.toString() ?? '';
    return _campusByName[text] ?? text;
  }

  /// Por RU: tudo de hoje em diante e o último anterior a hoje. Com duas
  /// refeições no mesmo dia e turno, fica a primeira da lista.
  static List<MenuMeal> _keep(List<MenuMeal> meals, DateTime today) {
    final unique = <String, MenuMeal>{};
    for (final meal in meals) {
      unique.putIfAbsent(meal.key, () => meal);
    }
    final latestPast = <String, MenuMeal>{};
    final kept = <MenuMeal>[];
    for (final meal in unique.values) {
      if (!meal.date.isBefore(today)) {
        kept.add(meal);
      } else if (latestPast[meal.campus] case final current?
          when !meal.date.isAfter(current.date)) {
        continue;
      } else {
        latestPast[meal.campus] = meal;
      }
    }
    return [...kept, ...latestPast.values]
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  Future<bool> _latestSearchDue(DateTime now) async {
    final last = await _readTime(_lastLatestKey);
    return last == null ||
        last.isAfter(now) ||
        now.difference(last) >= latestSearchInterval;
  }

  Future<DateTime?> _readTime(String key) async {
    try {
      return DateTime.tryParse(await _cache.read(key) ?? '');
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeTime(String key, DateTime time) =>
      _cache.write(key, time.toIso8601String());
}
