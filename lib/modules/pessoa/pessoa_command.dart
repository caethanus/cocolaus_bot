import 'package:cocolaus_bot/modules/dia_coca/service/dia_coca_service_interface.dart';
import 'package:cocolaus_bot/modules/pessoa/entity/pessoa_entity.dart';
import 'package:cocolaus_bot/modules/pessoa/service/pessoa_service_interface.dart';
import 'package:cocolaus_bot/shared/checks/bot_maintenance_check.dart';
import 'package:cocolaus_bot/shared/command/base_command.dart';
import 'package:cocolaus_bot/shared/entity/base_entity.dart';
import 'package:cocolaus_bot/shared/utils/data_utils.dart';
import 'package:get_it/get_it.dart';
import 'package:nyxx/nyxx.dart';
import 'package:nyxx_commands/nyxx_commands.dart';

class PessoaCommand extends BaseCommand {
  IPessoaService get _pessoaService => GetIt.instance<IPessoaService>();

  IDiaCocaService get _diaCocaService => GetIt.instance<IDiaCocaService>();

  @override
  late final List<ChatCommand> commands = [registrar, remover];

  late final ChatCommand registrar = ChatCommand('registrar', 'Cadastra no banco do bot um dos guys para trazer a coquinha da semana.', (ChatContext context, @Description('Nome do usuário') String username, [@Description('Usuário cadastrado') User? discordUser]) async {
    final idDiscord = discordUser?.id.toString() ?? context.user.id.toString();

    await responder(context, () async {
      await _pessoaService.save(PessoaEntity(base: BaseEntity.novo(), nome: username, idDiscord: idDiscord));

      // O banco já colocou a pessoa no fim da fila: mostra o dia dela.
      final dia = await _diaCocaService.diaDaPessoa(idDiscord);

      return '$username cadastrado com sucesso! Vai trazer a coca na sexta ${DataUtils.formatarData(dia.data)} (posição ${dia.posicao} na fila).';
    }, mensagensErro: {
      409: '$username já está cadastrado na fila da coca.',
      // O POST /pessoas não responde 404: este vem da consulta do dia, depois do cadastro.
      404: '$username cadastrado com sucesso! Confira o dia dele com !fila.',
    });
  }, checks: [botMaintenanceCheck]);

  late final ChatCommand remover = ChatCommand('remover', 'Remove algum usuário da lista de coca. OBS: Será necessário cadastrar novamente', (ChatContext context, [@Description('Usuário para remover (padrão: você)') User? discordUser]) async {
    final usuario = discordUser ?? context.user;

    await responder(context, () async {
      final removida = await _pessoaService.removerPorDiscord(usuario.id.toString());

      return 'Usuário ${removida.nome} removido com sucesso.';
    }, mensagensErro: {404: '${usuario.username} não está cadastrado na fila da coca.'});
  }, checks: [botMaintenanceCheck]);
}
