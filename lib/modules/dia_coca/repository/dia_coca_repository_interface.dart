import 'package:cocolaus_bot/modules/dia_coca/entity/dia_coca.dart';
import 'package:cocolaus_bot/shared/repository/base_read_repository_interface.dart';

/// Os dias são criados e movidos pelo banco: o bot só lê e manda comandos.
abstract class IDiaCocaRepository extends IBaseReadRepository<DiaCocaEntity> {
  /// Todos os dias (inclusive fechados), em ordem de data.
  Future<List<DiaCocaEntity>> getByData();

  /// Fila em aberto; o primeiro é quem traz na próxima sexta.
  Future<List<DiaCocaEntity>> fila();

  /// Dia em aberto da pessoa, ou `null` se ela não está na fila.
  Future<DiaCocaEntity?> diaDaPessoa(String idDiscord);

  /// A pessoa confirma que traz. Lança `ApiException` 404 se ela não está na fila.
  Future<DiaCocaEntity> confirmar(String idDiscord);

  /// A pessoa pula a vez e vai para o fim da fila. Devolve o novo dia dela.
  Future<DiaCocaEntity> pular(String idDiscord);
}
