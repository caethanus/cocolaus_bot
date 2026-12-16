import 'package:cocolaus_bot/modules/pessoa/entity/pessoa_entity.dart';
import 'package:cocolaus_bot/shared/repository/base_repository_interface.dart';

abstract class IPessoaRepository extends IBaseRepository<PessoaEntity> {
  /// Pessoa ativa com esse id do Discord. A API responde 404 se não existir.
  Future<PessoaEntity> getByDiscord(String idDiscord);
}
