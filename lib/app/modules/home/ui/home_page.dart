import 'package:catracatv/app/modules/home/controller/home_controller.dart';
import 'package:catracatv/app/modules/home/ui/widgets/home_status.dart';
import 'package:catracatv/app/modules/home/ui/widgets/restaurant_card.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:catracatv/app/ui/widgets/tv_background.dart';
import 'package:catracatv/app/ui/widgets/tv_button.dart';
import 'package:catracatv/app/ui/widgets/tv_clock.dart';
import 'package:catracatv/app/ui/widgets/uff_logo.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Quem está operando, a situação da sincronização e os restaurantes.
class HomePage extends GetView<HomeController> {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final confirming = controller.confirmingSignOut.value;
      return PopScope(
        // Na confirmação, o Voltar do controle só cancela.
        canPop: !confirming,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) controller.cancelSignOut();
        },
        child: Scaffold(
          body: TvBackground(
            child: confirming ? const _SignOutConfirmation() : const _Content(),
          ),
        ),
      );
    });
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
                  label: controller.refreshing.value
                      ? AppTexts.refreshing
                      : AppTexts.refresh,
                  onPressed: controller.refreshAll,
                ),
              ),
              TvButton(
                key: const ValueKey('rotate'),
                icon: Icons.screen_rotation,
                label: AppTexts.rotateScreen,
                onPressed: controller.toggleOrientation,
              ),
              TvButton(
                key: const ValueKey('signOut'),
                icon: Icons.logout,
                label: AppTexts.signOut,
                onPressed: controller.askSignOut,
              ),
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
        (area) => area.id == controller.lastAreaId.value,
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

/// Sair sem querer, com a TV sem internet, impediria de voltar.
class _SignOutConfirmation extends GetView<HomeController> {
  const _SignOutConfirmation();

  static const _buttonWidth = 620.0;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            AppTexts.signOutQuestion,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 48),
          ),
          Obx(() {
            final pending = controller.pendingMeals.value ?? 0;
            if (pending == 0) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Text(
                AppTexts.signOutKeepsPending(pending),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 36),
              ),
            );
          }),
          const SizedBox(height: 48),
          TvButton(
            key: const ValueKey('cancel'),
            width: _buttonWidth,
            autofocus: true,
            icon: Icons.arrow_back,
            label: AppTexts.cancel,
            onPressed: controller.cancelSignOut,
          ),
          const SizedBox(height: 24),
          TvButton(
            key: const ValueKey('confirm'),
            width: _buttonWidth,
            icon: Icons.logout,
            label: AppTexts.confirmSignOut,
            onPressed: controller.signOut,
          ),
        ],
      ),
    );
  }
}
