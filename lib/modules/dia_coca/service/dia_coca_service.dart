import 'package:cocolaus_bot/modules/dia_coca/entity/dia_coca.dart';
import 'package:cocolaus_bot/modules/dia_coca/repository/dia_coca_repository_interface.dart';
import 'package:cocolaus_bot/modules/dia_coca/service/dia_coca_service_interface.dart';
import 'package:cocolaus_bot/shared/command/responder.dart';
import 'package:cocolaus_bot/shared/enums/enum_canais_exclusivos.dart';
import 'package:cocolaus_bot/shared/extensions/date_time_extension.dart';
import 'package:cocolaus_bot/shared/service/base_read_service.dart';
import 'package:nyxx/nyxx.dart';

class DiaCocaService extends BaseReadService<DiaCocaEntity, IDiaCocaRepository> implements IDiaCocaService {
  DiaCocaService(super.repository);

  @override
  Future<List<DiaCocaEntity>> getByData() => repository.getByData();

  @override
  Future<List<DiaCocaEntity>> fila() => repository.fila();

  @override
  Future<DiaCocaEntity?> proximo() async => (await repository.fila()).firstOrNull;

  @override
  Future<DiaCocaEntity?> diaDaPessoa(String idDiscord) => repository.diaDaPessoa(idDiscord);

  @override
  Future<DiaCocaEntity> confirmar(String idDiscord) => repository.confirmar(idDiscord);

  @override
  Future<DiaCocaEntity> pular(String idDiscord) => repository.pular(idDiscord);

  @override
  Future<void> avisarTrazerCoca({required NyxxGateway client, String idCanalDiscord = ''}) async {
    final idCanal = idCanalDiscord.isEmpty ? EnumCanaisExclusivos.geral.id : idCanalDiscord;

    final channel = await client.channels.fetch(Snowflake.parse(idCanal));

    if (channel is! TextChannel) {
      throw StateError('O canal $idCanal não é um canal de texto.');
    }

    final dia = await proximo();

    final String mensagem;
    if (dia == null) {
      mensagem = 'Ninguém na fila da coca! Usem !registrar para entrar.';
    } else if (dia.data.mesmoDia(DateTime.now())) {
      mensagem = '${mencionar(dia.pessoa.idDiscord)}, você trará a coca hoje!';
    } else {
      // Não deveria acontecer numa sexta: a fila anda no sábado pelo job da API.
      mensagem = 'Hoje não tem coca na fila. A próxima é de ${dia.pessoa.nome}, na sexta ${dia.data.formatoData}.';
    }

    await channel.sendMessage(MessageBuilder(content: mensagem));
  }
}
