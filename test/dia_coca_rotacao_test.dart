import 'package:cocolaus_bot/modules/dia_coca/entity/dia_coca.dart';
import 'package:cocolaus_bot/modules/dia_coca/enums/enum_status_dia_coca.dart';
import 'package:cocolaus_bot/modules/dia_coca/repository/dia_coca_repository_interface.dart';
import 'package:cocolaus_bot/modules/dia_coca/service/dia_coca_service.dart';
import 'package:cocolaus_bot/shared/entity/base_entity.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

/// Repositório em memória: os testes não tocam no banco real.
class FakeRepository implements IDiaCocaRepository {
  final List<DiaCocaEntity> itens;

  FakeRepository(this.itens);

  @override
  Future<List<DiaCocaEntity>> get() async => [...itens];

  @override
  Future<void> atualizarDatas(List<DiaCocaEntity> entidades) async {}

  @override
  Future<void> deleteByNome(String nome) async => itens.removeWhere((e) => e.nomePessoa == nome);

  @override
  Future<void> save(DiaCocaEntity e) async => itens.add(e);

  @override
  Future<void> delete(String id) async {}

  @override
  void create(Database database) {}
}

DiaCocaEntity dia(String nome, DateTime? data) => DiaCocaEntity(
  base: BaseEntity(id: nome),
  nomePessoa: nome,
  data: data,
  statusDiaCoca: EnumStatusDiaCoca.pendente,
);

void main() {
  // 18/12/2026 é uma sexta-feira.
  late DateTime agora;
  late DiaCocaService service;

  setUp(() {
    agora = DateTime(2026, 12, 16, 10);
    final repository = FakeRepository([
      dia('Caio', DateTime(2027, 1, 1)),
      dia('Ana', DateTime(2026, 12, 18)),
      dia('Bia', DateTime(2026, 12, 25)),
    ]);
    service = DiaCocaService(repository, relogio: () => agora);
  });

  Future<List<String>> nomes() async => (await service.listar()).map((e) => e.nomePessoa).toList();

  Future<List<DateTime?>> datas() async => (await service.listar()).map((e) => e.data).toList();

  test('lista em ordem de data', () async {
    expect(await nomes(), ['Ana', 'Bia', 'Caio']);
  });

  test('sexta antes das 18h mantém a pessoa da vez', () async {
    agora = DateTime(2026, 12, 18, 17, 59);
    expect(await nomes(), ['Ana', 'Bia', 'Caio']);
  });

  test('sexta às 18h passa para a próxima e manda a anterior para o fim', () async {
    agora = DateTime(2026, 12, 18, 18);
    expect(await nomes(), ['Bia', 'Caio', 'Ana']);
    expect(await datas(), [DateTime(2026, 12, 25), DateTime(2027, 1, 1), DateTime(2027, 1, 8)]);
  });

  test('rodar duas vezes não pula ninguém', () async {
    agora = DateTime(2026, 12, 18, 18);
    await service.listar();
    expect(await nomes(), ['Bia', 'Caio', 'Ana']);
  });

  test('bot desligado por várias semanas avança o número certo de posições', () async {
    agora = DateTime(2027, 1, 13, 10); // passaram 4 sextas: 4 % 3 = 1
    expect(await nomes(), ['Bia', 'Caio', 'Ana']);
  });

  test('proximo e anterior giram a fila sem mudar as datas', () async {
    expect((await service.proximo())?.nomePessoa, 'Bia');
    expect(await datas(), [DateTime(2026, 12, 18), DateTime(2026, 12, 25), DateTime(2027, 1, 1)]);
    expect((await service.anterior())?.nomePessoa, 'Ana');
    expect((await service.anterior())?.nomePessoa, 'Caio');
    expect(await nomes(), ['Caio', 'Ana', 'Bia']);
  });

  test('quem não tem data vai para o fim', () async {
    await service.save(dia('Duda', null));
    expect(await nomes(), ['Ana', 'Bia', 'Caio', 'Duda']);
  });

  test('remover pelo nome fecha o buraco na agenda', () async {
    await service.removerPorNome('Ana');
    expect(await nomes(), ['Bia', 'Caio']);
    expect(await datas(), [DateTime(2026, 12, 18), DateTime(2026, 12, 25)]);
  });

  test('lista vazia', () async {
    final vazio = DiaCocaService(FakeRepository([]), relogio: () => agora);
    expect(await vazio.listar(), isEmpty);
    expect(await vazio.proximo(), isNull);
    expect(await vazio.anterior(), isNull);
  });
}
