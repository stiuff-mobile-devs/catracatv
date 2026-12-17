import 'package:catracatv/app/data/firebase/auth_user.dart';
import 'package:catracatv/app/data/session/operator_group.dart';
import 'package:catracatv/app/data/session/operator_session.dart';
import 'package:catracatv/app/data/session/session_repository.dart';
import 'package:catracatv/app/modules/login/data/device_code.dart';
import 'package:catracatv/app/modules/login/data/login_repository.dart';
import 'package:catracatv/app/data/services/app_info_service.dart';
import 'package:catracatv/app/data/settings/settings_provider.dart';

/// Guarda as preferências em memória, sem Hive.
class FakeSettingsProvider implements SettingsProvider {
  final Map<String, String> values = {};
  bool fails = false;

  @override
  Future<String?> read(String key) async {
    if (fails) throw Exception('falha simulada');
    return values[key];
  }

  @override
  Future<void> write(String key, String value) async {
    if (fails) throw Exception('falha simulada');
    values[key] = value;
  }
}

class FakeAppInfoService extends AppInfoService {
  FakeAppInfoService({this.delay = Duration.zero});

  final Duration delay;

  @override
  Future<String> getVersion() => Future.delayed(delay, () => '9.9.9');
}

/// Servidores e sessão simulados. Pessoas e e-mails são fictícios.
class FakeSessionRepository implements SessionRepository {
  AuthUser? user = const AuthUser(
    uid: 'uid-teste',
    email: 'maria.exemplo@id.uff.br',
    name: 'Maria Exemplo',
    emailVerified: true,
  );
  List<OperatorGroup> groups = const [OperatorGroup(gid: accessControllersGid)];
  OperatorSession? saved;

  Object? signInError;
  Object? groupsError;
  int signOutCount = 0;
  int groupsCalls = 0;

  @override
  Future<AuthUser> signIn(String googleIdToken) async {
    if (signInError case final error?) throw error;
    return user!;
  }

  @override
  Future<void> signOut() async => signOutCount++;

  @override
  Future<AuthUser?> currentUser() async => user;

  @override
  Future<String> getIdToken() async => 'token-teste';

  @override
  Future<List<OperatorGroup>> fetchGroups(String email) async {
    groupsCalls++;
    if (groupsError case final error?) throw error;
    return groups;
  }

  @override
  Future<OperatorSession?> readSession() async => saved;

  @override
  Future<void> saveSession(OperatorSession session) async => saved = session;

  @override
  Future<void> clearSession() async => saved = null;
}

OperatorSession fakeSession({required DateTime lastVerifiedAt}) =>
    OperatorSession(
      uid: 'uid-teste',
      name: 'Maria Exemplo',
      email: 'maria.exemplo@id.uff.br',
      lastVerifiedAt: lastVerifiedAt,
    );

const fakeDeviceCode = DeviceCode(
  deviceCode: 'segredo-teste',
  userCode: 'ABCD-EFGH',
  verificationUrl: 'https://exemplo.test/device',
  expiresIn: Duration(seconds: 60),
  interval: Duration(seconds: 5),
);

/// Cada item de [polls] responde a uma pergunta; depois, fica pendente.
class FakeLoginRepository implements LoginRepository {
  final List<Object> polls = [];
  Object? codeError;
  Object? accountError;
  int codeCalls = 0;
  int pollCalls = 0;
  int forgetCalls = 0;

  @override
  Future<DeviceCode> requestDeviceCode() async {
    codeCalls++;
    if (codeError case final error?) throw error;
    return fakeDeviceCode;
  }

  @override
  Future<DevicePoll> pollDevice(DeviceCode code) async {
    pollCalls++;
    if (polls.isEmpty) return const DevicePending();
    final next = polls.removeAt(0);
    return next is DevicePoll ? next : throw next;
  }

  @override
  Future<String> requestGoogleAccount() async {
    if (accountError case final error?) throw error;
    return 'token-google-teste';
  }

  @override
  Future<void> forgetGoogleAccount() async => forgetCalls++;
}
