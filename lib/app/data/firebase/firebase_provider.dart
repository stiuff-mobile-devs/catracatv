import 'package:catracatv/app/config/missing_secrets.dart';
import 'package:catracatv/app/config/secrets.dart';
import 'package:catracatv/app/data/firebase/auth_user.dart';
import 'package:catracatv/app/data/network/network_guard.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// O Firebase recusou a conta ou o token.
class FirebaseLoginException implements Exception {
  const FirebaseLoginException();
}

/// A sessão guardada pelo Firebase não existe mais ou foi revogada.
class FirebaseSessionLostException implements Exception {
  const FirebaseSessionLostException();
}

/// Sessão nos projetos `uffmobileplus` (login e SCTM), `catraca` (registro das
/// refeições) e `cardapio` (cardápio do RU, opcional).
class FirebaseProvider {
  static const _mainApp = 'uffmobileplus';
  static const _turnstileApp = 'catraca';
  static const _menuApp = 'cardapio';
  static const _signInTimeout = Duration(seconds: 20);

  static const _lostSessionCodes = {
    'user-disabled',
    'user-not-found',
    'user-token-expired',
    'invalid-user-token',
  };

  Future<void>? _initialization;
  bool _menuReady = false;

  Future<FirebaseAuth> _auth(String app) async {
    try {
      await (_initialization ??= _initialize());
    } catch (_) {
      _initialization = null;
      rethrow;
    }
    return FirebaseAuth.instanceFor(app: Firebase.app(app));
  }

  static const _mainOptions = FirebaseOptions(
    apiKey: Secrets.uffMobilePlusApiKey,
    appId: Secrets.uffMobilePlusAppId,
    messagingSenderId: Secrets.uffMobilePlusSenderId,
    projectId: Secrets.uffMobilePlusProjectId,
  );

  Future<void> _initialize() async {
    // O Firestore precisa de um projeto padrão para abrir qualquer outro. No
    // UFF Mobile Plus, o google-services.json cria esse padrão; aqui ele usa
    // o projeto principal, sem guardar nada nele.
    if (!Firebase.apps.any((app) => app.name == defaultFirebaseAppName)) {
      await Firebase.initializeApp(options: _mainOptions);
    }
    await Firebase.initializeApp(name: _mainApp, options: _mainOptions);
    await Firebase.initializeApp(
      name: _turnstileApp,
      options: const FirebaseOptions(
        apiKey: Secrets.catracaApiKey,
        appId: Secrets.catracaAppId,
        messagingSenderId: Secrets.catracaSenderId,
        projectId: Secrets.catracaProjectId,
      ),
    );
    await _initializeMenu();
  }

  // O cardápio é um extra: sem configuração ou com erro, o resto funciona.
  Future<void> _initializeMenu() async {
    final missing = missingMenuSecrets;
    if (missing.isNotEmpty) {
      debugPrint(
        'Cardápio desligado. Faltam em secrets.dart: ${missing.join(', ')}',
      );
      return;
    }
    // Depois de um hot restart, o projeto já existe no Android.
    if (Firebase.apps.any((app) => app.name == _menuApp)) {
      _menuReady = true;
      return;
    }
    try {
      await Firebase.initializeApp(
        name: _menuApp,
        options: const FirebaseOptions(
          apiKey: Secrets.cardapioApiKey,
          appId: Secrets.cardapioAppId,
          messagingSenderId: Secrets.cardapioSenderId,
          projectId: Secrets.cardapioProjectId,
        ),
      );
      _menuReady = true;
    } catch (e) {
      final code = e is FirebaseException ? e.code : e.runtimeType;
      debugPrint('Não foi possível iniciar o Firebase do cardápio: $code');
    }
  }

  /// Projeto do cardápio, ou `null` se ele não estiver configurado.
  Future<FirebaseApp?> menuApp() async {
    try {
      await (_initialization ??= _initialize());
    } catch (_) {
      _initialization = null;
      return null;
    }
    return _menuReady ? Firebase.app(_menuApp) : null;
  }

  /// Entra nos dois projetos com o token do Google. Se um recusar, sai dos
  /// dois: sem o segundo, as refeições nunca seriam registradas.
  Future<AuthUser> signIn(String googleIdToken) async {
    final credential = GoogleAuthProvider.credential(idToken: googleIdToken);
    try {
      final user = await _signInTo(_mainApp, credential);
      await _signInTo(_turnstileApp, credential);
      await _signInToMenu(credential);
      return _toAuthUser(user);
    } catch (_) {
      await signOut();
      rethrow;
    }
  }

  /// Uma recusa do cardápio não impede o login: a TV só fica sem cardápio.
  Future<void> _signInToMenu(AuthCredential credential) async {
    if (!_menuReady) return;
    try {
      await _signInTo(_menuApp, credential);
    } catch (_) {
      debugPrint('Sem acesso ao Firebase do cardápio.');
    }
  }

  Future<User> _signInTo(String app, AuthCredential credential) async {
    final auth = await _auth(app);
    try {
      final result = await guardNetwork(
        () => auth.signInWithCredential(credential),
        timeout: _signInTimeout,
      );
      final user = result.user;
      if (user == null) throw const FirebaseLoginException();
      return user;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'network-request-failed') throw const NetworkException();
      // Só o código do erro: a mensagem pode trazer dados da conta.
      debugPrint('Firebase "$app" recusou o login: ${e.code}');
      throw const FirebaseLoginException();
    }
  }

  Future<AuthUser?> currentUser() async {
    final user = await _currentUser();
    return user == null ? null : _toAuthUser(user);
  }

  Future<User?> _currentUser() async {
    final auth = await _auth(_mainApp);
    // Logo na abertura, o Firebase ainda pode estar lendo a sessão salva.
    return auth.currentUser ??
        await auth.authStateChanges().first.timeout(
          const Duration(seconds: 5),
          onTimeout: () => null,
        );
  }

  /// Token do projeto principal. Só vai à rede quando está para vencer.
  Future<String> getIdToken() async {
    final user = await _currentUser();
    if (user == null) throw const FirebaseSessionLostException();
    try {
      final token = await guardNetwork(user.getIdToken);
      if (token == null) throw const FirebaseSessionLostException();
      return token;
    } on FirebaseAuthException catch (e) {
      if (_lostSessionCodes.contains(e.code)) {
        throw const FirebaseSessionLostException();
      }
      throw const NetworkException();
    }
  }

  Future<void> signOut() async {
    for (final app in [_mainApp, _turnstileApp, if (_menuReady) _menuApp]) {
      try {
        await (await _auth(app)).signOut();
      } catch (_) {
        debugPrint('Não foi possível sair do Firebase "$app".');
      }
    }
  }

  AuthUser _toAuthUser(User user) => AuthUser(
    uid: user.uid,
    email: user.email ?? '',
    name: user.displayName ?? '',
    emailVerified: user.emailVerified,
  );
}
