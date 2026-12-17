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
  PessoaService(super.repository);

  @override
  Future<void> save(PessoaEntity e) async {
    final diaCocaService = GetIt.instance<IDiaCocaService>();

    await diaCocaService.save(DiaCocaEntity(base: BaseEntity.novo(), nomePessoa: e.nome, data: null, statusDiaCoca: EnumStatusDiaCoca.pendente));

    await super.save(e);
  }

  /// Quem é removido também sai da fila da coca.
  @override
  Future<void> delete(String id) async {
    final diaCocaService = GetIt.instance<IDiaCocaService>();

    for (final pessoa in (await get()).where((p) => p.idDiscord == id)) {
      await diaCocaService.removerPorNome(pessoa.nome);
    }

    await super.delete(id);
  }
}
