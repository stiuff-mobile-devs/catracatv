import 'package:catracatv/app/config/env_config.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Login com uma conta Google escolhida na própria TV.
class GoogleAccountProvider {
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  late final Future<void> _initialization = _googleSignIn.initialize(
    serverClientId: Secrets.googleServerClientId,
  );

  Future<String?> requestIdToken() async {
    await _initialization;
    final account = await _googleSignIn.authenticate();
    return account.authentication.idToken;
  }

  /// Esquece a conta no app, para a próxima pessoa poder escolher outra.
  Future<void> signOut() async {
    await _initialization;
    await _googleSignIn.signOut();
  }
}
