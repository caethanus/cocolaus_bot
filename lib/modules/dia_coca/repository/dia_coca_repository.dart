import 'package:cocolaus_bot/modules/dia_coca/entity/dia_coca.dart';
import 'package:cocolaus_bot/modules/dia_coca/enums/enum_status_dia_coca.dart';
import 'package:cocolaus_bot/modules/dia_coca/repository/dia_coca_repository_interface.dart';
import 'package:cocolaus_bot/modules/pessoa/repository/pessoa_repository.dart';
import 'package:cocolaus_bot/shared/repository/base_read_repository.dart';

/// `/dias-coca` da API (só leitura e comandos).
class DiaCocaRepository extends BaseReadRepository<DiaCocaEntity> implements IDiaCocaRepository {
  DiaCocaRepository(super.api);

  /// Reaproveita o `fromMap` da pessoa, que vem completa dentro do dia.
  late final PessoaRepository _pessoa = PessoaRepository(api);

  @override
  String get endpoint => '/dias-coca';

  @override
  DiaCocaEntity fromMap(Map<String, dynamic> map) => DiaCocaEntity(
        base: baseFromMap(Map<String, dynamic>.from(map['base'] as Map)),
        data: DateTime.parse(map['data'] as String),
        statusDiaCoca: EnumStatusDiaCoca.fromId(map['status'] as int),
        posicao: map['posicao'] as int?,
        pessoa: _pessoa.fromMap(Map<String, dynamic>.from(map['pessoa'] as Map)),
      );

  @override
  Future<List<DiaCocaEntity>> getByData() async => listaFromJson(await api.get(rota(['por-data'])));

  @override
  Future<List<DiaCocaEntity>> fila() async => listaFromJson(await api.get(rota(['fila'])));

  @override
  Future<DiaCocaEntity?> diaDaPessoa(String idDiscord) => buscarOuNulo(rota(['pessoa', idDiscord]));

  @override
  Future<DiaCocaEntity> confirmar(String idDiscord) async => umFromJson(await api.post(rota(['pessoa', idDiscord, 'confirmar'])));

  @override
  Future<DiaCocaEntity> pular(String idDiscord) async => umFromJson(await api.post(rota(['pessoa', idDiscord, 'pular'])));
}
