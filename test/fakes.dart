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
