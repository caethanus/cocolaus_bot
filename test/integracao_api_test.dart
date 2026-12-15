import 'package:cocolaus_bot/config/env/bot_env.dart';
import 'package:cocolaus_bot/modules/dia_coca/enums/enum_status_dia_coca.dart';
import 'package:cocolaus_bot/modules/dia_coca/repository/dia_coca_repository.dart';
import 'package:cocolaus_bot/modules/pessoa/entity/pessoa_entity.dart';
import 'package:cocolaus_bot/modules/pessoa/repository/pessoa_repository.dart';
import 'package:cocolaus_bot/modules/pessoa/service/pessoa_service.dart';
import 'package:cocolaus_bot/shared/api/api_exception.dart';
import 'package:cocolaus_bot/shared/api/bot_api_interface.dart';
import 'package:cocolaus_bot/shared/entity/base_entity.dart';
import 'package:cocolaus_bot/shared/extensions/date_time_extension.dart';
import 'package:test/test.dart';

/// Responde por rota e registra as chamadas, sem rede.
class FakeApi implements IApi {
  final Map<String, dynamic> respostas;
  final List<String> chamadas = [];
  Object? ultimoCorpo;

  FakeApi(this.respostas);

  dynamic _responder(String metodo, String uri) {
    chamadas.add('$metodo $uri');
    final r = respostas['$metodo $uri'];
    if (r is ApiException) throw r;
    return r;
  }

  @override
  Future<dynamic> get(String uri, {Map<String, dynamic>? queryParameters}) async => _responder('GET', uri);

  @override
  Future<dynamic> post(String uri, {Object? data}) async {
    ultimoCorpo = data;
    return _responder('POST', uri);
  }

  @override
  Future<dynamic> put(String uri, {Object? data}) async => _responder('PUT', uri);

  @override
  Future<dynamic> delete(String uri) async => _responder('DELETE', uri);
}

// Formato real devolvido pela cocolaus_bot_api.
Map<String, dynamic> pessoaJson(String id, String nome, String idDiscord) => {
      'base': {'id': id, 'criadoEm': '2026-12-15T14:08:19.200Z', 'atualizadoEm': null, 'deletadoEm': null},
      'nome': nome,
      'idDiscord': idDiscord,
    };

Map<String, dynamic> diaJson({required String data, int status = 0, int? posicao = 1}) => {
      'base': {'id': 'dia-1', 'criadoEm': '2026-12-15T14:08:19.200Z', 'atualizadoEm': null, 'deletadoEm': null},
      'data': data,
      'status': status,
      'posicao': posicao,
      'pessoa': pessoaJson('p-1', 'Ana', '123'),
    };

void main() {
  group('BotEnv', () {
    test('dev usa localhost:8080 por padrão', () {
      final env = BotEnv.carregar({'TOKEN_BOT_DISCORD': 't'});
      expect(env.ambiente, Ambiente.dev);
      expect(env.urlApi, 'http://localhost:8080');
    });

    test('prod usa API_URL_PROD, sem barra final', () {
      final env = BotEnv.carregar({'TOKEN_BOT_DISCORD': 't', 'APP_ENV': 'PROD', 'API_URL_PROD': 'https://api.exemplo.com/'});
      expect(env.urlApi, 'https://api.exemplo.com');
    });

    test('prod sem API_URL_PROD, sem token, APP_ENV ou URL inválidos falham', () {
      expect(() => BotEnv.carregar({'TOKEN_BOT_DISCORD': 't', 'APP_ENV': 'prod'}), throwsStateError);
      expect(() => BotEnv.carregar({}), throwsStateError);
      expect(() => BotEnv.carregar({'TOKEN_BOT_DISCORD': 't', 'APP_ENV': 'hml'}), throwsStateError);
      expect(() => BotEnv.carregar({'TOKEN_BOT_DISCORD': 't', 'API_URL_DEV': 'localhost:8080'}), throwsStateError);
    });
  });

  group('PessoaRepository', () {
    test('POST /pessoas manda base com id vazio e campos em camelCase', () async {
      final api = FakeApi({'POST /pessoas': ''});
      await PessoaRepository(api).save(PessoaEntity(base: BaseEntity.novo(), nome: 'Ana', idDiscord: '123'));
      expect(api.ultimoCorpo, {'base': {'id': ''}, 'nome': 'Ana', 'idDiscord': '123'});
    });

    test('remover por Discord acha o id e chama DELETE /pessoas/<id>', () async {
      final api = FakeApi({
        'GET /pessoas': [pessoaJson('p-1', 'Ana', '123'), pessoaJson('p-2', 'Bia', '456')],
        'DELETE /pessoas/p-2': null,
      });
      final removida = await PessoaService(PessoaRepository(api)).removerPorDiscord('456');
      expect(removida!.nome, 'Bia');
      expect(api.chamadas, ['GET /pessoas', 'DELETE /pessoas/p-2']);
    });

    test('remover quem não está cadastrado não chama DELETE', () async {
      final api = FakeApi({'GET /pessoas': []});
      expect(await PessoaService(PessoaRepository(api)).removerPorDiscord('999'), isNull);
      expect(api.chamadas, ['GET /pessoas']);
    });
  });

  group('DiaCocaRepository', () {
    test('fila mapeia dia, status, posição e pessoa do JOIN', () async {
      final api = FakeApi({'GET /dias-coca/fila': [diaJson(data: '2026-12-18T00:00:00.000Z', status: 1)]});
      final dia = (await DiaCocaRepository(api).fila()).single;
      expect(dia.statusDiaCoca, EnumStatusDiaCoca.confirmado);
      expect(dia.posicao, 1);
      expect(dia.pessoa.idDiscord, '123');
      expect(dia.base.criadoEm, DateTime.utc(2026, 12, 15, 14, 8, 19, 200));
      // A sexta continua sexta: sem conversão de fuso.
      expect(dia.data.formatoData, '18/12/2026');
      expect(dia.data.weekday, DateTime.friday);
    });

    test('diaDaPessoa: 404 vira null', () async {
      final api = FakeApi({'GET /dias-coca/pessoa/999': const ApiException(404, 'Pessoa não encontrada na fila da coca')});
      expect(await DiaCocaRepository(api).diaDaPessoa('999'), isNull);
    });

    test('confirmar e pular usam as rotas por id do Discord', () async {
      final api = FakeApi({
        'POST /dias-coca/pessoa/123/confirmar': diaJson(data: '2026-12-18T00:00:00.000Z', status: 1),
        'POST /dias-coca/pessoa/123/pular': diaJson(data: '2027-01-15T00:00:00.000Z', posicao: 5),
      });
      final repo = DiaCocaRepository(api);
      expect((await repo.confirmar('123')).confirmado, isTrue);
      expect((await repo.pular('123')).posicao, 5);
    });

    test('confirmar fora da fila propaga o 404', () async {
      final api = FakeApi({'POST /dias-coca/pessoa/9/confirmar': const ApiException(404, 'x')});
      expect(DiaCocaRepository(api).confirmar('9'), throwsA(isA<ApiException>().having((e) => e.naoEncontrado, 'naoEncontrado', isTrue)));
    });

    test('dia fechado vem com posicao null', () async {
      final api = FakeApi({'GET /dias-coca/por-data': [diaJson(data: '2026-12-11T00:00:00.000Z', status: 2, posicao: null)]});
      final dia = (await DiaCocaRepository(api).getByData()).single;
      expect(dia.posicao, isNull);
      expect(dia.statusDiaCoca, EnumStatusDiaCoca.passado);
    });
  });
}
