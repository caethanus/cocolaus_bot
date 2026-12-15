import 'package:cocolaus_bot/shared/entity/base_entity_interface.dart';
import 'package:cocolaus_bot/shared/repository/base_read_repository_interface.dart';
import 'package:cocolaus_bot/shared/service/base_read_service_interface.dart';

class BaseReadService<E extends IBaseEntity, R extends IBaseReadRepository<E>> implements IBaseReadService<E> {
  final R repository;

  BaseReadService(this.repository);

  @override
  Future<List<E>> getAll() => repository.getAll();

  @override
  Future<E?> getById(String id) => repository.getById(id);
}
