import 'package:cocolaus_bot/modules/pessoa/entity/pessoa_entity.dart';
import 'package:cocolaus_bot/modules/pessoa/repository/pessoa_repository_interface.dart';
import 'package:cocolaus_bot/shared/repository/base_repository.dart';

/// `/pessoas` da API: CRUD completo. O cadastro já coloca a pessoa no fim da
/// fila da coca (trigger do banco) e a exclusão tira ela da fila.
class PessoaRepository extends BaseRepository<PessoaEntity> implements IPessoaRepository {
  PessoaRepository(super.api);

  @override
  String get endpoint => '/pessoas';

  @override
  PessoaEntity fromMap(Map<String, dynamic> map) => PessoaEntity(
        base: baseFromMap(Map<String, dynamic>.from(map['base'] as Map)),
        nome: map['nome'] as String,
        idDiscord: map['idDiscord'] as String,
      );

  @override
  Map<String, dynamic> toMap(PessoaEntity entity) => {
        'base': baseToMap(entity.base),
        'nome': entity.nome,
        'idDiscord': entity.idDiscord,
      };

  /// A API não tem busca por id do Discord: filtra a lista de ativas.
  @override
  Future<PessoaEntity?> getByDiscord(String idDiscord) async => (await getAll()).where((p) => p.idDiscord == idDiscord).firstOrNull;
}
