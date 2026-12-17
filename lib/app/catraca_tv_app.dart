import 'package:catracatv/app/data/services/screen_orientation_service.dart';
import 'package:catracatv/app/routes/app_pages.dart';
import 'package:catracatv/app/routes/app_routes.dart';
import 'package:catracatv/app/ui/app_colors.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:catracatv/app/ui/widgets/screen_rotator.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CatracaTvApp extends StatelessWidget {
  const CatracaTvApp({super.key});

  @override
  Widget build(BuildContext context) {
    final orientationService = Get.find<ScreenOrientationService>();
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppTexts.appName,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.darkBlue,
      ),
      initialRoute: Routes.splash,
      getPages: AppPages.pages,
      defaultTransition: Transition.fade,
      // No builder, o giro vale para todas as telas e também para os pop-ups.
      builder: (context, child) => Obx(
        () => ScreenRotator(
          quarterTurns: orientationService.current.value.quarterTurns,
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}
