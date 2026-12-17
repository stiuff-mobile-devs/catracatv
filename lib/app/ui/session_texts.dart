import 'package:catracatv/app/data/services/session_service.dart';
import 'package:catracatv/app/ui/app_texts.dart';

/// Aviso sobre a sessão, ou `null` se estiver tudo certo. Dentro de um `Obx`,
/// acompanha as mudanças.
String? sessionWarning(SessionService session) {
  // Lido sempre, para a tela reagir às duas mudanças.
  final needsNewLogin = session.needsNewLogin.value;
  if (session.current.value == null) return null;
  if (needsNewLogin) return AppTexts.sessionNeedsNewLogin;
  if (session.isExpiring) {
    return AppTexts.sessionExpiring(session.daysLeft ?? 0);
  }
  return null;
}
