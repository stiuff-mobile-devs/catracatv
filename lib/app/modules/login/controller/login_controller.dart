import 'package:catracatv/app/data/services/screen_orientation_service.dart';
import 'package:get/get.dart';

class LoginController extends GetxController {
  LoginController(this._orientationService);

  final ScreenOrientationService _orientationService;

  Future<void> toggleOrientation() => _orientationService.toggle();
}
