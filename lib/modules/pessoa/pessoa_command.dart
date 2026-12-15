import 'package:cocolaus_bot/modules/dia_coca/service/dia_coca_service_interface.dart';
import 'package:cocolaus_bot/modules/pessoa/entity/pessoa_entity.dart';
import 'package:cocolaus_bot/modules/pessoa/service/pessoa_service_interface.dart';
import 'package:cocolaus_bot/shared/command/responder.dart';
import 'package:cocolaus_bot/shared/entity/base_entity.dart';
import 'package:cocolaus_bot/shared/extensions/date_time_extension.dart';
import 'package:get_it/get_it.dart';
import 'package:nyxx/nyxx.dart';
import 'package:nyxx_commands/nyxx_commands.dart';

class PessoaCommand {
  static ChatCommand registerUser = ChatCommand('registrar', 'Cadastra no banco do bot um dos guys para trazer a coquinha da semana.', (ChatContext context, @Description('Nome do usuário') String username, [@Description('Usuário cadastrado') User? discordUser]) async {
    final idDiscord = discordUser?.id.toString() ?? context.user.id.toString();

    await responder(context, () async {
      await GetIt.instance<IPessoaService>().save(PessoaEntity(base: BaseEntity.novo(), nome: username, idDiscord: idDiscord));

      // O banco já colocou a pessoa no fim da fila: mostra o dia dela.
      final dia = await GetIt.instance<IDiaCocaService>().diaDaPessoa(idDiscord);
      final quando = dia == null ? '' : ' Vai trazer a coca na sexta ${dia.data.formatoData} (posição ${dia.posicao} na fila).';

      return '$username cadastrado com sucesso!$quando';
    }, mensagensErro: {409: '$username já está cadastrado na fila da coca.'});
  });

  static ChatCommand unregisterUser = ChatCommand('remover', 'Remove algum usuário da lista de coca. OBS: Será necessário cadastrar novamente', (ChatContext context, [@Description('Usuário para remover (padrão: você)') User? discordUser]) async {
    final usuario = discordUser ?? context.user;

    await responder(context, () async {
      final removida = await GetIt.instance<IPessoaService>().removerPorDiscord(usuario.id.toString());

      return removida == null ? '${usuario.username} não está cadastrado na fila da coca.' : 'Usuário ${removida.nome} removido com sucesso.';
    });
  });

  static ChatCommand takeIt = ChatCommand('tome', 'Mostra uma mensagem especial para um determinado usuario, ou para todos.', (ChatContext context, [@Description('Quem') String? user]) async {
    String mensagem;

    if (user != null) {
      mensagem = '$user pois tomeeeee';
    } else {
      mensagem = 'pois tomeeeee';
    }

    await context.respond(MessageBuilder(content: mensagem));
  });
}
