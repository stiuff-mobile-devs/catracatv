/// Turno de uma refeição. Como no UFF Mobile Plus, almoço é antes das 15h.
enum MealShift {
  lunch,
  dinner;

  static MealShift of(DateTime date) => date.hour < 15 ? lunch : dinner;
}

/// Uma refeição do cardápio. Os campos são os do `MealModel` do UFF Mobile
/// Plus, com os mesmos nomes no Firestore.
class MenuMeal {
  const MenuMeal({
    required this.campus,
    required this.date,
    this.main,
    this.mainIngr,
    this.garnish,
    this.garnishIngr,
    this.side,
    this.sideIngr,
    this.salad1,
    this.salad2,
    this.dessert,
    this.observ,
  });

  /// Lê uma entrada de `cardapio/refeicoes`, um documento de `meals` ou o que
  /// foi guardado no aparelho. Devolve `null` se a data for inválida.
  static MenuMeal? fromMap(Map<String, dynamic> map, String campus) {
    final date = DateTime.tryParse(map['date']?.toString() ?? '');
    if (date == null || campus.isEmpty) return null;
    String? text(String key) => switch (map[key]) {
      final String value => value,
      _ => null,
    };
    return MenuMeal(
      campus: campus,
      date: date,
      main: text('main'),
      mainIngr: text('main_ingr'),
      garnish: text('garnish'),
      garnishIngr: text('garnish_ingr'),
      side: text('side'),
      sideIngr: text('side_ingr'),
      salad1: text('salad1'),
      salad2: text('salad2'),
      dessert: text('dessert'),
      observ: text('observ'),
    );
  }

  /// Sigla do RU no cardápio, como `gr`.
  final String campus;
  final DateTime date;
  final String? main;
  final String? mainIngr;
  final String? garnish;
  final String? garnishIngr;
  final String? side;
  final String? sideIngr;
  final String? salad1;
  final String? salad2;
  final String? dessert;
  final String? observ;

  MealShift get shift => MealShift.of(date);

  /// Um prato por RU, dia e turno, como a chave de `cardapio/refeicoes`.
  String get key =>
      '$campus|${date.year}-${date.month}-${date.day}|${shift.name}';

  Map<String, dynamic> toMap() => {
    'campus': campus,
    'date': date.toIso8601String(),
    'main': main,
    'main_ingr': mainIngr,
    'garnish': garnish,
    'garnish_ingr': garnishIngr,
    'side': side,
    'side_ingr': sideIngr,
    'salad1': salad1,
    'salad2': salad2,
    'dessert': dessert,
    'observ': observ,
  };
}
