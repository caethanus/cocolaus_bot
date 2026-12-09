import 'package:cocolaus_bot/shared/api/bot_api_interface.dart';
import 'package:cocolaus_bot/shared/entity/base_entity.dart';
import 'package:cocolaus_bot/shared/entity/base_entity_interface.dart';
import 'package:cocolaus_bot/shared/repository/base_repository_interface.dart';

abstract class BaseRepository<E extends IBaseEntity> implements IBaseRepository<E> {
  final IApi _api;

  BaseRepository(this._api);

  static const criadoEm = 'criado_em';

  String get tableName;

  String get idColumnName => 'id_$tableName';

  String get endpoint;

  Map<String, dynamic> toMap(E entity);

  E fromMap(Map<String, dynamic> map);

  BaseEntity baseFromMap(Map<String, dynamic> map) => BaseEntity(id: map[idColumnName], criadoEm: map[criadoEm] != null ? DateTime.parse(map[criadoEm]) : null,);

  @override
  Future<void> save(E entity) async {

    entity.base.criadoEm ??= DateTime.now();

    final values = toMap(entity);

    final columns = values.keys.join(', ');
    final placeholders = List.filled(values.length, '?').join(', ');
  }

  @override
  Future<void> delete(String id) async {

  }

  @override
  Future<List<E>> get() async {
    final entities = await _api.get(uri: endpoint);

    if (entities is List<Map<String, dynamic>>) {
      return entities.map((e, value) => fromMap(e)).toList();
    } else {
      return [];
    }
  }
}
