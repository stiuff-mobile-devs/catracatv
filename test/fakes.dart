import 'package:catracatv/app/data/network/internet_provider.dart';
import 'package:catracatv/app/data/meals/meals_provider.dart';
import 'package:catracatv/app/data/meals/operator_transaction_offline.dart';
import 'package:catracatv/app/data/sctm/area.dart';
import 'package:catracatv/app/data/sctm/sctm_provider.dart';
import 'package:catracatv/app/data/sctm/sctm_repository.dart';
import 'package:catracatv/app/data/firebase/auth_user.dart';
import 'package:catracatv/app/data/session/operator_group.dart';
import 'package:catracatv/app/data/session/operator_session.dart';
import 'package:catracatv/app/data/session/session_repository.dart';
import 'package:catracatv/app/modules/login/data/device_code.dart';
import 'package:catracatv/app/modules/login/data/login_repository.dart';
import 'package:catracatv/app/data/services/app_info_service.dart';
import 'package:catracatv/app/data/settings/screen_awake_provider.dart';
import 'package:catracatv/app/data/settings/settings_provider.dart';
import 'package:catracatv/app/modules/turnstile/data/menu/menu_cache_provider.dart';
import 'package:catracatv/app/modules/turnstile/data/menu/menu_provider.dart';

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
  Future<void>? groupsDelay;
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
    await groupsDelay;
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

const fakeAreas = [
  Area(id: 4, name: 'R.U. do Gragoatá'),
  Area(id: 9, name: 'R.U. da Praia Vermelha'),
  Area(id: 12, name: 'R.U. Veterinária'),
  Area(id: 13, name: 'R.U. HUAP'),
  Area(id: 14, name: 'R.U. Reitoria'),
  Area(id: 17, name: 'Coluni'),
];

class FakeSctmRepository implements SctmRepository {
  List<Area> areas = fakeAreas;
  bool available = true;
  Object? areasError;
  int areasCalls = 0;
  String? receivedToken;

  @override
  Future<List<Area>> getAreas(String googleToken) async {
    areasCalls++;
    receivedToken = googleToken;
    if (areasError case final error?) throw error;
    return areas;
  }

  /// Hora informada pelo servidor; `null` é uma resposta sem hora.
  DateTime? Function() serverTime = DateTime.now;
  bool statusFails = false;

  @override
  Future<SctmStatus> getStatus() async {
    if (statusFails) throw const SctmException();
    return SctmStatus(available: available, serverTime: serverTime());
  }
}

/// Refeições guardadas, em memória.
class FakeMealsProvider implements MealsProvider {
  List<String> stored = [];
  bool fails = false;

  @override
  Future<List<String>> readAll() async {
    if (fails) throw Exception('falha simulada');
    return stored;
  }
}

String fakeMeal(int number, {bool isSynced = false}) =>
    OperatorTransactionOffline(
      id: 'refeicao-$number',
      entryTime: DateTime(2026, 1, 5, 12),
      isSynced: isSynced,
    ).toStorage();

class FakeInternetProvider implements InternetProvider {
  bool connected = true;
  Object? error;

  @override
  Future<bool> hasAccess() async {
    if (error case final error?) throw error;
    return connected;
  }
}

class FakeScreenAwakeProvider implements ScreenAwakeProvider {
  final List<bool> applied = [];
  bool fails = false;

  @override
  Future<void> apply({required bool keepAwake}) async {
    if (fails) throw Exception('falha simulada');
    applied.add(keepAwake);
  }
}

/// Firestore do cardápio simulado. As refeições são fictícias.
class FakeMenuProvider implements MenuProvider {
  Map<String, dynamic> document = const {};
  List<Map<String, dynamic>> latest = const [];
  Object? error;
  int documentCalls = 0;
  int latestCalls = 0;

  @override
  Future<Map<String, dynamic>> fetchMenuDocument() async {
    documentCalls++;
    if (error case final error?) throw error;
    return document;
  }

  @override
  Future<List<Map<String, dynamic>>> fetchLatestMeals() async {
    latestCalls++;
    if (error case final error?) throw error;
    return latest;
  }
}

/// Cópia do cardápio em memória, sem Hive.
class FakeMenuCacheProvider implements MenuCacheProvider {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;
}

/// Campos de uma refeição como vêm do Firestore. Pratos fictícios.
Map<String, dynamic> fakeMenuFields(
  DateTime date, {
  String main = 'Prato de teste',
  String? campus,
}) => {
  'date': date.toString(),
  'main': main,
  'main_ingr': 'Ingredientes de teste',
  'garnish': 'Guarnição de teste',
  'side': 'Arroz e feijão',
  'salad1': 'Alface',
  'salad2': '-',
  'dessert': 'Fruta',
  'observ': '',
  'campus': ?campus,
};

/// Documento `cardapio/refeicoes` com as refeições de [meals] (sigla → datas).
Map<String, dynamic> fakeMenuDocument(Map<String, List<DateTime>> meals) => {
  'refeicoes': {
    for (final MapEntry(key: campus, value: dates) in meals.entries)
      campus: {
        for (final date in dates) date.toIso8601String(): fakeMenuFields(date),
      },
  },
};
