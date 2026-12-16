import 'package:cocolaus_bot/modules/dia_coca/entity/dia_coca.dart';
import 'package:cocolaus_bot/modules/dia_coca/repository/dia_coca_repository_interface.dart';
import 'package:cocolaus_bot/modules/dia_coca/service/dia_coca_service_interface.dart';
import 'package:cocolaus_bot/shared/service/base_read_service.dart';

/// O aviso de sexta é feito pela API (job `aviso-coca`), não pelo bot.
class DiaCocaService extends BaseReadService<DiaCocaEntity, IDiaCocaRepository> implements IDiaCocaService {
  DiaCocaService(super.repository);

  @override
  Future<List<DiaCocaEntity>> getByData() => repository.getByData();

  @override
  Future<List<DiaCocaEntity>> fila() => repository.fila();

  @override
  Future<DiaCocaEntity?> proximo() async => (await repository.fila()).firstOrNull;

  @override
  Future<DiaCocaEntity> diaDaPessoa(String idDiscord) => repository.diaDaPessoa(idDiscord);

  @override
  Future<DiaCocaEntity> confirmar(String idDiscord) => repository.confirmar(idDiscord);

  @override
  Future<DiaCocaEntity> pular(String idDiscord) => repository.pular(idDiscord);
}
