import 'package:catracatv/app/modules/turnstile/data/menu/menu_meal.dart';

/// Início e fim de um turno, contados da meia-noite.
class ShiftTime {
  const ShiftTime(this.start, this.end);

  final Duration start;
  final Duration end;
}

/// Horários de um RU. Turno nulo: o RU não serve aquela refeição.
class CampusSchedule {
  const CampusSchedule({this.lunch, this.dinner});

  final ShiftTime? lunch;
  final ShiftTime? dinner;

  ShiftTime? of(MealShift shift) => switch (shift) {
    MealShift.lunch => lunch,
    MealShift.dinner => dinner,
  };
}

const _lunch = ShiftTime(Duration(hours: 12), Duration(hours: 14));
const _dinner = ShiftTime(Duration(hours: 17), Duration(hours: 19));

/// Os mesmos horários do `Campus.getSchedule` do cardápio do UFF Mobile Plus.
const _schedules = {
  'gr': CampusSchedule(
    lunch: ShiftTime(
      Duration(hours: 11, minutes: 15),
      Duration(hours: 14, minutes: 30),
    ),
    dinner: _dinner,
  ),
  'pv': CampusSchedule(lunch: _lunch, dinner: _dinner),
  're': CampusSchedule(lunch: _lunch),
  've': CampusSchedule(lunch: _lunch),
  'hu': CampusSchedule(lunch: _lunch),
};

/// Id da área no SCTM → sigla do RU no cardápio. O Coluni não tem cardápio.
const _campusByAreaId = {4: 'gr', 9: 'pv', 12: 've', 13: 'hu', 14: 're'};

/// Siglas de todos os RUs com cardápio.
Set<String> get menuCampuses => _schedules.keys.toSet();

String? campusOfArea(int areaId) => _campusByAreaId[areaId];

CampusSchedule scheduleOf(String campus) =>
    _schedules[campus] ?? const CampusSchedule();

/// Quando termina o turno de [meal]. Sem horário no RU, vale o fim da janela
/// do turno no UFF Mobile Plus: 15h no almoço e meia-noite no jantar.
DateTime shiftEnd(MenuMeal meal) {
  final day = DateTime(meal.date.year, meal.date.month, meal.date.day);
  final end =
      scheduleOf(meal.campus).of(meal.shift)?.end ??
      switch (meal.shift) {
        MealShift.lunch => const Duration(hours: 15),
        MealShift.dinner => const Duration(hours: 24),
      };
  return day.add(end);
}
