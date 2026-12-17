import 'package:flutter/material.dart';

/// Cores da marca, as mesmas do UFF Mobile Plus.
abstract final class AppColors {
  static const darkBlue = Color.fromARGB(255, 29, 50, 78);
  static const mediumBlue = Color.fromARGB(255, 57, 125, 198);
  static const lightBlue = Color.fromARGB(255, 204, 229, 255);

  static const darkBlueToBlackGradient = LinearGradient(
    colors: [darkBlue, Colors.black],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
