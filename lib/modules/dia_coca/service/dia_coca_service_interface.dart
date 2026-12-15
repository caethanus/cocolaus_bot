import 'package:cocolaus_bot/modules/dia_coca/entity/dia_coca.dart';
import 'package:cocolaus_bot/shared/service/base_read_service_interface.dart';
import 'package:nyxx/nyxx.dart';

abstract class IDiaCocaService extends IBaseReadService<DiaCocaEntity> {
  Future<List<DiaCocaEntity>> getByData();

  Future<List<DiaCocaEntity>> fila();

  /// Quem traz na próxima sexta, ou `null` com a fila vazia.
  Future<DiaCocaEntity?> proximo();

  Future<DiaCocaEntity?> diaDaPessoa(String idDiscord);

  Future<DiaCocaEntity> confirmar(String idDiscord);

  Future<DiaCocaEntity> pular(String idDiscord);

  /// Avisa no canal (padrão: #geral) quem traz a coca hoje.
  Future<void> avisarTrazerCoca({required NyxxGateway client, String idCanalDiscord = ''});
}
