import 'package:cocolaus_bot/shared/entity/base_entity_interface.dart';
import 'package:cocolaus_bot/shared/service/base_read_service_interface.dart';

abstract class IBaseService<E extends IBaseEntity> extends IBaseReadService<E> {
  Future<void> save(E e);

  Future<void> update(E e);

  Future<void> delete(String id);
}
