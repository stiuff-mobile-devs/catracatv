import 'package:catracatv/app/modules/turnstile/controller/turnstile_controller.dart';
import 'package:catracatv/app/modules/turnstile/data/menu/menu_meal.dart';
import 'package:catracatv/app/modules/turnstile/services/menu_service.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Quadro do painel da tela de espera.
class PanelFrame extends StatelessWidget {
  const PanelFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(32),
      ),
      child: Padding(padding: const EdgeInsets.all(40), child: child),
    );
  }
}

/// Cardápio do turno do RU, ou o último publicado.
class MenuPanel extends GetView<TurnstileController> {
  const MenuPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return PanelFrame(
      child: Obx(() {
        final selection = controller.menuSelection;
        if (selection != null) {
          return _Menu(selection, now: controller.now());
        }
        final searching =
            controller.campus != null &&
            (!controller.menuLoaded || controller.refreshingMenu);
        return _Message(
          icon: searching ? Icons.sync : Icons.no_meals,
          text: searching ? AppTexts.loadingMenu : AppTexts.menuUnavailable,
        );
      }),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white70, size: 96),
          const SizedBox(height: 24),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 40),
          ),
        ],
      ),
    );
  }
}

String _dayMonth(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/'
    '${date.month.toString().padLeft(2, '0')}';

/// "Hoje · 18/12", "Amanhã · 19/12" ou "Sexta-feira · 19/12". O último
/// publicado diz isso antes da data.
String menuSubtitle(MenuSelection selection, DateTime now) {
  final date = selection.meal.date;
  final weekday = AppTexts.weekdays[date.weekday - 1];
  if (selection.latestPublished) {
    return '${AppTexts.latestPublishedMenu} · ${weekday.toLowerCase()}, '
        '${_dayMonth(date)}';
  }
  final today = DateTime(now.year, now.month, now.day);
  final days = DateTime(
    date.year,
    date.month,
    date.day,
  ).difference(today).inDays;
  final name = switch (days) {
    0 => AppTexts.today,
    1 => AppTexts.tomorrow,
    _ => weekday,
  };
  return '$name · ${_dayMonth(date)}';
}

class _Menu extends StatelessWidget {
  const _Menu(this.selection, {required this.now});

  final MenuSelection selection;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final meal = selection.meal;
    final items = [
      (AppTexts.mainDish, meal.main, meal.mainIngr),
      (AppTexts.garnish, meal.garnish, meal.garnishIngr),
      (AppTexts.sideDish, meal.side, meal.sideIngr),
      (AppTexts.salad1, meal.salad1, null),
      (AppTexts.salad2, meal.salad2, null),
      (AppTexts.dessert, meal.dessert, null),
      (AppTexts.notes, meal.observ, null),
    ].where((item) => !_isEmpty(item.$2));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppTexts.menuTitle(lunch: meal.shift == MealShift.lunch),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 48,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          menuSubtitle(selection, now),
          style: const TextStyle(color: Colors.white70, fontSize: 32),
        ),
        const SizedBox(height: 32),
        // Diminui a letra quando o cardápio não cabe, em vez de cortar.
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) => FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: constraints.maxWidth,
                child: _columns(
                  [
                    for (final (label, dish, ingredients) in items)
                      _Item(label, dish!.trim(), ingredients),
                  ],
                  // Painel largo (TV na horizontal): duas colunas.
                  count: constraints.maxWidth > constraints.maxHeight * 1.2
                      ? 2
                      : 1,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          AppTexts.menuSubjectToChange,
          style: TextStyle(color: Colors.white54, fontSize: 24),
        ),
      ],
    );
  }

  static Widget _columns(List<Widget> items, {required int count}) {
    Widget column(List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 24,
      children: children,
    );
    if (count == 1 || items.length < 2) return column(items);
    final half = (items.length + 1) ~/ 2;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 40,
      children: [
        Expanded(child: column(items.sublist(0, half))),
        Expanded(child: column(items.sublist(half))),
      ],
    );
  }

  // No UFF Mobile Plus, "-" também quer dizer campo vazio.
  static bool _isEmpty(String? text) {
    final value = (text ?? '').trim();
    return value.isEmpty || value == '-';
  }
}

class _Item extends StatelessWidget {
  const _Item(this.label, this.dish, this.ingredients);

  final String label;
  final String dish;
  final String? ingredients;

  @override
  Widget build(BuildContext context) {
    final ingredients = this.ingredients?.trim() ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 28),
        ),
        Text(
          dish,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 40,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (ingredients.isNotEmpty && ingredients != '-')
          Text(
            ingredients,
            style: const TextStyle(color: Colors.white60, fontSize: 26),
          ),
      ],
    );
  }
}
