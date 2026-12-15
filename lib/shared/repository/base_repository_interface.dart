import 'package:cocolaus_bot/shared/entity/base_entity_interface.dart';
import 'package:cocolaus_bot/shared/repository/base_read_repository_interface.dart';

abstract class IBaseRepository<E extends IBaseEntity> extends IBaseReadRepository<E> {
  Future<void> save(E e);

  Future<void> update(E e);

  Future<void> delete(String id);
}
