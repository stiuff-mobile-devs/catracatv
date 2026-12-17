import 'dart:async';
import 'dart:convert';

import 'package:catracatv/app/data/network/network_guard.dart';
import 'package:catracatv/app/data/sctm/area.dart';
import 'package:catracatv/app/data/sctm/sctm_provider.dart';
import 'package:catracatv/app/data/sctm/sctm_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  SctmRepository repository(MockClientHandler handler) => SctmRepository(
    SctmProvider(
      MockClient(handler),
      areasHost: 'sctm.exemplo.test',
      areasPath: '/areas',
      statusHost: 'sctm.exemplo.test',
      statusPath: '/status',
    ),
  );

  http.Response areasResponse(Object? areas) => http.Response(
    json.encode({
      'content': {'areas': areas},
    }),
    200,
  );

  test('envia só o token do Google', () async {
    late http.Request sent;
    await repository((request) async {
      sent = request;
      return areasResponse([]);
    }).getAreas('token-teste');

    expect(sent.method, 'GET');
    expect(sent.url.scheme, 'https');
    expect(sent.url.path, '/areas');
    expect(sent.url.queryParameters, {
      'iduff_operador': '',
      'token': '',
      'token_google': 'token-teste',
    });
  });

  test('lê as áreas e ignora as inválidas', () async {
    final areas = await repository(
      (_) async => areasResponse([
        {'id': 4, 'nome': 'Gragoata'},
        {'id': null, 'nome': 'Sem id'},
        {'id': 5},
        'texto',
      ]),
    ).getAreas('t');
    expect(areas, const [Area(id: 4, name: 'Gragoata')]);
  });

  final failures = {
    'erro do servidor': http.Response('', 500),
    'texto no lugar de JSON': http.Response('<html>', 200),
    'sem content': http.Response('{"status":"1"}', 200),
    'areas que não é lista': http.Response('{"content":{"areas":{}}}', 200),
  };
  failures.forEach((name, response) {
    test('falha com $name', () {
      expect(
        repository((_) async => response).getAreas('t'),
        throwsA(isA<SctmException>()),
      );
    });
  });

  testWidgets('desiste depois de 5 segundos', (tester) async {
    Object? error;
    unawaited(
      repository(
        (_) => Completer<http.Response>().future,
      ).getAreas('t').then<void>((_) {}, onError: (Object e) => error = e),
    );
    await tester.pump(const Duration(milliseconds: 4900));
    expect(error, isNull);
    await tester.pump(const Duration(milliseconds: 200));
    expect(error, isA<NetworkException>());
  });

  test('status: 200 é ativo, outro código não, e vai sem token', () async {
    late http.Request sent;
    final up = await repository((request) async {
      sent = request;
      return http.Response(
        '',
        200,
        headers: {'date': 'Mon, 05 Jan 2026 15:00:00 GMT'},
      );
    }).getStatus();
    expect(up.available, isTrue);
    expect(up.serverTime, DateTime.utc(2026, 1, 5, 15));
    expect(sent.url.hasQuery, isFalse);

    final down = await repository(
      (_) async => http.Response('', 503, headers: {'date': 'ontem'}),
    ).getStatus();
    expect(down.available, isFalse);
    expect(down.serverTime, isNull);
  });

  test('sem configuração, não faz nenhuma chamada', () {
    final provider = SctmProvider(
      MockClient((_) async => fail('não deveria chamar')),
      areasHost: '',
      areasPath: '',
      statusHost: '',
      statusPath: '',
    );
    expect(
      provider.fetchAreas(googleToken: 't'),
      throwsA(isA<SctmException>()),
    );
    expect(provider.fetchStatus(), throwsA(isA<SctmException>()));
  });

  test('o motivo da recusa vai ao terminal sem dados pessoais', () {
    final token = 'a' * 40;
    expect(
      SctmProvider.hidePersonalData(
        'Operador 000.000.000-00 (123456789), maria@exemplo.test, '
        'token $token.bbb.ccc inválido: erro 403',
      ),
      'Operador [número] ([número]), [e-mail] '
      'token [token] inválido: erro 403',
    );
  });

  test('recusa com HTTP 200 não vira lista vazia', () {
    expect(
      repository(
        (_) async => http.Response(
          '{"status":"1","content":{"descricao":"Acesso negado"}}',
          200,
        ),
      ).getAreas('t'),
      throwsA(isA<SctmException>()),
    );
  });
}
