import 'package:cocolaus_bot/modules/dia_coca/entity/dia_coca.dart';
import 'package:cocolaus_bot/shared/repository/base_repository_interface.dart';

abstract class IDiaCocaRepository extends IBaseRepository<DiaCocaEntity> {
  /// Grava a data de cada registro em uma única transação.
  Future<void> atualizarDatas(List<DiaCocaEntity> entidades);

  Future<void> deleteByNome(String nome);
}
