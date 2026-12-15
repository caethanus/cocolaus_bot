import 'package:cocolaus_bot/modules/pessoa/entity/pessoa_entity.dart';
import 'package:cocolaus_bot/shared/service/base_service_interface.dart';

abstract class IPessoaService extends IBaseService<PessoaEntity> {
  Future<PessoaEntity?> getByDiscord(String idDiscord);

  /// Remove (exclusão lógica) a pessoa com esse id do Discord. Devolve a
  /// pessoa removida, ou `null` se ela não estava cadastrada.
  Future<PessoaEntity?> removerPorDiscord(String idDiscord);
}
