import 'package:cocolaus_bot/modules/pessoa/entity/pessoa_entity.dart';
import 'package:cocolaus_bot/shared/service/base_service_interface.dart';

abstract class IPessoaService extends IBaseService<PessoaEntity> {
  Future<PessoaEntity> getByDiscord(String idDiscord);

  /// Remove (exclusão lógica) a pessoa com esse id do Discord e devolve quem
  /// foi removido. 404 da API se ela não estiver cadastrada.
  Future<PessoaEntity> removerPorDiscord(String idDiscord);
}
