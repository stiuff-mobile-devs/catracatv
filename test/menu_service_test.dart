import 'dart:convert';

import 'package:catracatv/app/modules/turnstile/data/menu/menu_meal.dart';
import 'package:catracatv/app/modules/turnstile/data/menu/menu_repository.dart';
import 'package:catracatv/app/modules/turnstile/services/campus_schedule.dart';
import 'package:catracatv/app/modules/turnstile/services/menu_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

MenuMeal meal(String campus, DateTime date) =>
    MenuMeal.fromMap(fakeMenuFields(date), campus)!;

void main() {
  // Quinta-feira, 17/12/2026.
  final day = DateTime(2026, 12, 17);
  DateTime at(int hour, [int minute = 0, int days = 0]) =>
      day.add(Duration(days: days, hours: hour, minutes: minute));

  group('qual refeição aparece', () {
    final lunch = meal('gr', at(11, 15));
    final dinner = meal('gr', at(17));
    final tomorrow = meal('gr', at(11, 15, 1));
    final meals = [tomorrow, dinner, lunch];

    for (final (now, expected) in [
      (at(8), lunch),
      (at(12), lunch),
      (at(14, 29), lunch),
      (at(14, 30), dinner),
      (at(18, 59), dinner),
      (at(19), tomorrow),
    ]) {
      test('às ${now.hour}h${now.minute}', () {
        final selection = selectMeal(meals, 'gr', now)!;
        expect(selection.meal, expected);
        expect(selection.latestPublished, isFalse);
      });
    }

    test('RU sem jantar: o almoço vale até as 14h', () {
      final reitoria = meal('re', at(12));
      expect(selectMeal([reitoria], 're', at(13, 59))!.latestPublished, false);
      expect(selectMeal([reitoria], 're', at(14))!.latestPublished, true);
    });

    test('sem refeição por vir, mostra a última servida', () {
      final old = meal('gr', DateTime(2026, 12, 12, 11, 15));
      final older = meal('gr', DateTime(2026, 12, 11, 17));
      final selection = selectMeal([old, older], 'gr', at(10))!;
      expect(selection.meal, old);
      expect(selection.latestPublished, isTrue);
    });

    test('só considera o RU pedido', () {
      expect(selectMeal([meal('pv', at(12))], 'gr', at(10)), isNull);
    });

    test('Coluni não tem cardápio', () {
      expect(campusOfArea(17), isNull);
      expect(campusOfArea(4), 'gr');
    });
  });

  group('quando buscar', () {
    test('primeira vez, 30 minutos e relógio voltando', () {
      expect(isRefreshDue(null, at(10)), isTrue);
      expect(isRefreshDue(at(10), at(10, 29)), isFalse);
      expect(isRefreshDue(at(10), at(10, 30)), isTrue);
      expect(isRefreshDue(at(10), at(9)), isTrue);
    });
  });

  group('busca e cópia guardada', () {
    late FakeMenuProvider remote;
    late FakeMenuCacheProvider cache;
    late MenuRepository repository;
    late DateTime now;
    late MenuService service;

    setUp(() {
      remote = FakeMenuProvider();
      cache = FakeMenuCacheProvider();
      repository = MenuRepository(remote, cache);
      now = at(10);
      service = MenuService(repository, now: () => now);
    });

    test('só busca de novo depois de 30 minutos', () async {
      remote.document = fakeMenuDocument({
        'gr': [at(11, 15)],
      });
      await service.load();
      expect(remote.documentCalls, 1);
      expect(service.selectionFor('gr')!.meal.main, 'Prato de teste');

      now = at(10, 29);
      await service.refreshIfDue();
      expect(remote.documentCalls, 1);

      now = at(10, 30);
      await service.refreshIfDue();
      expect(remote.documentCalls, 2);
    });

    test('o botão busca na hora', () async {
      await service.load();
      await service.refresh();
      expect(remote.documentCalls, 2);
    });

    test('a falha também espera 30 minutos e mantém a cópia', () async {
      remote.document = fakeMenuDocument({
        'gr': [at(11, 15)],
      });
      await service.load();

      // Outra TV abrindo depois, sem internet.
      remote.error = Exception('sem internet');
      now = at(10, 40);
      final reopened = MenuService(repository, now: () => now);
      await reopened.load();
      expect(remote.documentCalls, 2);
      expect(reopened.selectionFor('gr'), isNotNull);

      now = at(10, 50);
      await reopened.refreshIfDue();
      expect(remote.documentCalls, 2);
    });

    test('abrir de novo não busca antes da hora', () async {
      await service.load();
      await MenuService(repository, now: () => now).load();
      expect(remote.documentCalls, 1);
    });

    test('guarda o último servido quando o documento fica vazio', () async {
      remote.document = fakeMenuDocument({
        'gr': [at(11, 15)],
      });
      await service.load();

      remote.document = const {};
      now = at(11, 15, 3);
      await service.refresh();
      final selection = service.selectionFor('gr')!;
      expect(selection.latestPublished, isTrue);
      expect(selection.meal.date, at(11, 15));
    });

    test('sem nada guardado, procura o último publicado em meals', () async {
      remote.latest = [
        fakeMenuFields(DateTime(2026, 12, 12, 11, 15), campus: 'gr'),
        {
          ...fakeMenuFields(DateTime(2026, 12, 15, 11), campus: 'pv'),
          'open': 0,
        },
        fakeMenuFields(DateTime(2026, 12, 11, 11, 15), campus: 'gr'),
      ];
      await service.load();
      expect(remote.latestCalls, 1);
      expect(service.selectionFor('gr')!.meal.date.day, 12);
      expect(service.selectionFor('pv'), isNull);

      // Essa busca custa várias leituras: no máximo uma por dia.
      now = at(11);
      await service.refresh();
      expect(remote.latestCalls, 1);
      now = at(10, 0, 1);
      await service.refresh();
      expect(remote.latestCalls, 2);
    });

    test('documento malformado não derruba', () async {
      remote.document = {
        'refeicoes': {
          'gr': {
            'a': {'date': 'null'},
            'b': 'texto',
            'c': fakeMenuFields(at(17)),
          },
          'pv': 3,
        },
      };
      await service.load();
      expect(service.meals, hasLength(1));
    });

    test('cópia ilegível vale como vazia', () async {
      cache.values['meals'] = 'não é json';
      expect(await repository.readSaved(), isEmpty);
      cache.values['meals'] = jsonEncode([
        {'campus': 'gr', 'date': 'x'},
        meal('gr', at(12)).toMap(),
      ]);
      expect(await repository.readSaved(), hasLength(1));
    });
  });
}
