import 'package:catracatv/app/data/services/screen_orientation_service.dart';
import 'package:catracatv/app/data/settings/screen_orientation.dart';
import 'package:catracatv/app/data/settings/settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  late FakeSettingsProvider provider;

  ScreenOrientationService createService() =>
      ScreenOrientationService(SettingsRepository(provider));

  setUp(() => provider = FakeSettingsProvider());

  test('começa na vertical quando nada foi salvo', () async {
    final service = createService();
    await service.load();
    expect(service.current.value, ScreenOrientation.portrait);
  });

  test('alterna entre as três posições e volta ao início', () async {
    final service = createService();
    final seen = <ScreenOrientation>[];
    for (var i = 0; i < 3; i++) {
      await service.toggle();
      seen.add(service.current.value);
    }
    expect(seen, [
      ScreenOrientation.portraitReversed,
      ScreenOrientation.landscape,
      ScreenOrientation.portrait,
    ]);
  });

  test('a escolha continua depois de reabrir o app', () async {
    await createService().toggle();

    final reopened = createService();
    await reopened.load();
    expect(reopened.current.value, ScreenOrientation.portraitReversed);
  });

  test('valor desconhecido abre na vertical', () async {
    provider.values['screen_orientation'] = 'diagonal';
    final service = createService();
    await service.load();
    expect(service.current.value, ScreenOrientation.portrait);
  });

  test('falha no armazenamento não impede abrir nem girar', () async {
    provider.fails = true;
    final service = createService();
    await service.load();
    expect(service.current.value, ScreenOrientation.portrait);

    await service.toggle();
    expect(service.current.value, ScreenOrientation.portraitReversed);
  });
}
