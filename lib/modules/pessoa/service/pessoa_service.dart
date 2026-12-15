import 'package:cocolaus_bot/modules/pessoa/entity/pessoa_entity.dart';
import 'package:cocolaus_bot/modules/pessoa/repository/pessoa_repository_interface.dart';
import 'package:cocolaus_bot/modules/pessoa/service/pessoa_service_interface.dart';
import 'package:cocolaus_bot/shared/service/base_service.dart';

class PessoaService extends BaseService<PessoaEntity, IPessoaRepository> implements IPessoaService {
  PessoaService(super.repository);

  @override
  Future<PessoaEntity?> getByDiscord(String idDiscord) => repository.getByDiscord(idDiscord);

  @override
  Future<PessoaEntity?> removerPorDiscord(String idDiscord) async {
    final pessoa = await repository.getByDiscord(idDiscord);
    if (pessoa == null) return null;

    await repository.delete(pessoa.base.id);
    return pessoa;
  }
}
