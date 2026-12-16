import 'package:cocolaus_bot/shared/entity/base_entity_interface.dart';
import 'package:cocolaus_bot/shared/repository/base_read_repository.dart';
import 'package:cocolaus_bot/shared/repository/base_repository_interface.dart';

/// Leitura + escrita (`POST`, `PUT` e `DELETE`), para recursos que a API deixa
/// o bot alterar. Recursos controlados pelo banco estendem só a leitura.
abstract class BaseRepository<E extends IBaseEntity> extends BaseReadRepository<E> implements IBaseRepository<E> {
  BaseRepository(super.api);

  /// Corpo JSON enviado no `POST`/`PUT`, com o `base` declarado em cada repositório.
  Map<String, dynamic> toMap(E entity);

  @override
  Future<void> save(E entity) async => await api.post(endpoint, data: toMap(entity));

  @override
  Future<void> update(E entity) async => await api.put(endpoint, data: toMap(entity));

  @override
  Future<void> delete(String id) async => await api.delete('$endpoint/$id');
}
