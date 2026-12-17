import 'package:catracatv/app/modules/home/controller/home_controller.dart';
import 'package:catracatv/app/modules/home/ui/widgets/home_status.dart';
import 'package:catracatv/app/modules/home/ui/widgets/restaurant_card.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:catracatv/app/ui/widgets/settings_button.dart';
import 'package:catracatv/app/ui/widgets/tv_background.dart';
import 'package:catracatv/app/ui/widgets/tv_button.dart';
import 'package:catracatv/app/ui/widgets/tv_clock.dart';
import 'package:catracatv/app/ui/widgets/uff_logo.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Quem está operando, a situação da sincronização e os restaurantes.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: TvBackground(child: _Content()));
  }
}

class _Content extends GetView<HomeController> {
  const _Content();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const UffLogo(width: 150),
            const SizedBox(width: 32),
            Expanded(
              child: Obx(
                () => Text(
                  AppTexts.greeting(controller.operatorName),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 48),
                ),
              ),
            ),
            const SizedBox(width: 32),
            const TvClock(),
          ],
        ),
        const SizedBox(height: 28),
        const HomeStatus(),
        const SizedBox(height: 28),
        const Text(
          AppTexts.chooseRestaurant,
          style: TextStyle(
            color: Colors.white,
            fontSize: 48,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        const Expanded(child: _RestaurantGrid()),
        const SizedBox(height: 16),
        Center(
          child: Wrap(
            spacing: 24,
            runSpacing: 16,
            alignment: WrapAlignment.center,
            children: [
              Obx(
                () => TvButton(
                  key: const ValueKey('refresh'),
                  icon: Icons.refresh,
                  label: controller.refreshing
                      ? AppTexts.refreshing
                      : AppTexts.refresh,
                  onPressed: controller.refreshAll,
                ),
              ),
              const SettingsButton(),
            ],
          ),
        ),
      ],
    );
  }
}

class _RestaurantGrid extends GetView<HomeController> {
  const _RestaurantGrid();

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.orientationOf(context) == Orientation.landscape;
    return Obx(() {
      final areas = controller.areas.toList();
      final lastIndex = areas.indexWhere(
        (area) => area.id == controller.lastAreaId,
      );
      final initialIndex = lastIndex < 0 ? 0 : lastIndex;
      return GridView.builder(
        // Espaço para a borda e o crescimento do cartão em foco.
        padding: const EdgeInsets.all(16),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: wide ? 3 : 2,
          mainAxisExtent: wide ? 200 : 330,
          crossAxisSpacing: 24,
          mainAxisSpacing: 24,
        ),
        itemCount: areas.length,
        itemBuilder: (_, index) => RestaurantCard(
          key: ValueKey(areas[index].id),
          area: areas[index],
          wide: wide,
          autofocus: index == initialIndex,
          onPressed: () => controller.openTurnstile(areas[index]),
        ),
      );
    });
  }
}
