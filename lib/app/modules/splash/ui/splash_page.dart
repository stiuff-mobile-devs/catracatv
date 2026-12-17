import 'package:catracatv/app/modules/splash/controller/splash_controller.dart';
import 'package:catracatv/app/ui/app_colors.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:catracatv/app/ui/widgets/animated_uff_logo.dart';
import 'package:catracatv/app/ui/widgets/tv_background.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SplashPage extends GetView<SplashController> {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: TvBackground(
        child: Stack(
          children: [
            const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedUffLogo(width: 560),
                  SizedBox(height: 72),
                  Text(
                    AppTexts.appName,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 96,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    AppTexts.universityRestaurant,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.lightBlue, fontSize: 48),
                  ),
                  SizedBox(height: 72),
                  SizedBox(
                    width: 420,
                    child: LinearProgressIndicator(
                      minHeight: 10,
                      borderRadius: BorderRadius.all(Radius.circular(5)),
                      color: Colors.white,
                      backgroundColor: Colors.white24,
                    ),
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.bottomRight,
              child: Obx(
                () => Text(
                  controller.version.value.isEmpty
                      ? ''
                      : 'v${controller.version.value}',
                  style: const TextStyle(color: Colors.white70, fontSize: 28),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
