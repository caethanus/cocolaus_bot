import 'package:cocolaus_bot/shared/api/bot_api_interface.dart';
import 'package:cocolaus_bot/shared/entity/base_entity.dart';
import 'package:cocolaus_bot/shared/entity/base_entity_interface.dart';
import 'package:cocolaus_bot/shared/repository/base_read_repository_interface.dart';
import 'package:cocolaus_bot/shared/utils/data_utils.dart';

/// Leitura de um recurso da API (`GET <endpoint>` e `GET <endpoint>/<id>`).
/// Erros da API (404 inclusive) chegam como `ApiException`, com o status.
abstract class BaseReadRepository<E extends IBaseEntity> implements IBaseReadRepository<E> {
  final IApi api;

  BaseReadRepository(this.api);

  /// Rota do recurso na API. Ex.: `/pessoas`.
  String get endpoint;

  E fromMap(Map<String, dynamic> map);

  BaseEntity baseFromMap(Map<String, dynamic> map) => BaseEntity(
        id: map['id'] as String,
        criadoEm: DataUtils.paraDateTime(map['criadoEm']),
        atualizadoEm: DataUtils.paraDateTime(map['atualizadoEm']),
        deletadoEm: DataUtils.paraDateTime(map['deletadoEm']),
      );

  E umFromJson(dynamic json) => fromMap(Map<String, dynamic>.from(json as Map));

  List<E> listaFromJson(dynamic json) => (json as List).map(umFromJson).toList();

  @override
  Future<List<E>> getAll() async => listaFromJson(await api.get(endpoint));

  @override
  Future<E> getById(String id) async => umFromJson(await api.get('$endpoint/$id'));
}
