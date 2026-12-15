import 'package:cocolaus_bot/shared/entity/base_entity_interface.dart';

abstract class IBaseReadRepository<E extends IBaseEntity> {
  Future<List<E>> getAll();

  Future<E?> getById(String id);
}
