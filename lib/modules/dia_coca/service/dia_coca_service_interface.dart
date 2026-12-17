import 'package:cocolaus_bot/modules/dia_coca/entity/dia_coca.dart';
import 'package:cocolaus_bot/shared/service/base_service_interface.dart';
import 'package:nyxx/nyxx.dart';

abstract class IDiaCocaService extends IBaseService<DiaCocaEntity> {
  Future<void> avisarTrazerCoca({required NyxxGateway client});

  /// Fila da coca, começando por quem traz na próxima sexta.
  Future<List<DiaCocaEntity>> listar();

  /// Passa a vez para a próxima pessoa e devolve quem ficou com ela.
  Future<DiaCocaEntity?> proximo();

  /// Volta a vez para a pessoa anterior e devolve quem ficou com ela.
  Future<DiaCocaEntity?> anterior();

  Future<void> removerPorNome(String nome);
}
