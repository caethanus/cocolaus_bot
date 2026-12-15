import 'package:cocolaus_bot/shared/entity/base_entity_interface.dart';
import 'package:cocolaus_bot/shared/repository/base_repository_interface.dart';
import 'package:cocolaus_bot/shared/service/base_read_service.dart';
import 'package:cocolaus_bot/shared/service/base_service_interface.dart';

class BaseService<E extends IBaseEntity, R extends IBaseRepository<E>> extends BaseReadService<E, R> implements IBaseService<E> {
  BaseService(super.repository);

  @override
  Future<void> save(E e) => repository.save(e);

  @override
  Future<void> update(E e) => repository.update(e);

  @override
  Future<void> delete(String id) => repository.delete(id);
}
