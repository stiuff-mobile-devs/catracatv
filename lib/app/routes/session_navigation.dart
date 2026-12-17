import 'package:catracatv/app/data/services/session_service.dart';
import 'package:catracatv/app/modules/home/controller/home_controller.dart';
import 'package:catracatv/app/modules/login/controller/login_status.dart';
import 'package:catracatv/app/routes/app_routes.dart';
import 'package:get/get.dart';

/// Volta ao login quem deixou de ser operador ou passou do prazo sem internet.
void leaveIfAccessEnded(OperatorCheck check, SessionService session) {
  if (check == OperatorCheck.notOperator) {
    Get.offAllNamed(Routes.login, arguments: LoginStatus.notAllowed);
  } else if ((session.daysLeft ?? 0) < 0) {
    Get.offAllNamed(
      Routes.login,
      arguments: LoginStatus.verificationUnavailable,
    );
  }
}

/// Vai para a home depois do login. Quem só entrou de novo volta para a que
/// ficou aberta por baixo: abrir outra encerraria o controlador das duas.
void enterHome() {
  if (Get.isRegistered<HomeController>()) {
    Get.until((route) => route.settings.name == Routes.home);
  } else {
    Get.offAllNamed(Routes.home);
  }
}
