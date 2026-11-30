import 'package:cocolaus_bot/modules/dia_coca/entity/dia_coca.dart';
import 'package:cocolaus_bot/modules/dia_coca/enums/enum_status_dia_coca.dart';
import 'package:cocolaus_bot/modules/dia_coca/service/dia_coca_service_interface.dart';
import 'package:cocolaus_bot/modules/pessoa/entity/pessoa_entity.dart';
import 'package:cocolaus_bot/modules/pessoa/repository/pessoa_repository_interface.dart';
import 'package:cocolaus_bot/modules/pessoa/service/pessoa_service_interface.dart';
import 'package:cocolaus_bot/shared/entity/base_entity.dart';
import 'package:cocolaus_bot/shared/service/base_service.dart';
import 'package:get_it/get_it.dart';

class PessoaService extends BaseService<PessoaEntity, IPessoaRepository> implements IPessoaService {
  final IPessoaRepository _pessoaRepository;

  PessoaService(this._pessoaRepository) : super(_pessoaRepository);

  @override
  Future<void> save(PessoaEntity e) async {
    final diaCocaService = GetIt.instance<IDiaCocaService>();

    await super.save(e);

    try {
      await diaCocaService.save(DiaCocaEntity(base: BaseEntity.novo(), nomePessoa: e.nome, data: null, statusDiaCoca: EnumStatusDiaCoca.pendente));
    } catch (erro, pilha) {
      // Desfaz apenas a linha inserida acima (pela PK). Falha no rollback não pode mascarar o erro original.
      try {
        await super.delete(e.base.id);
      } catch (erroRollback) {
        print('Falha ao desfazer cadastro da pessoa ${e.base.id}: $erroRollback');
      }
      Error.throwWithStackTrace(erro, pilha);
    }
  }

  @override
  Future<void> deleteByDiscordId(String idDiscord) => _pessoaRepository.deleteByDiscordId(idDiscord);
}
