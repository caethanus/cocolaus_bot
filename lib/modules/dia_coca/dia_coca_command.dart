import 'package:cocolaus_bot/modules/dia_coca/service/dia_coca_service_interface.dart';
import 'package:cocolaus_bot/shared/command/base_command.dart';
import 'package:cocolaus_bot/shared/utils/data_utils.dart';
import 'package:get_it/get_it.dart';
import 'package:nyxx_commands/nyxx_commands.dart';

class DiaCocaCommand extends BaseCommand {
  static const _foraDaFila = 'Você não está na fila da coca. Use !registrar para entrar.';

  IDiaCocaService get _service => GetIt.instance<IDiaCocaService>();

  @override
  late final List<ChatCommand> commands = [coca, fila, listar, confirmar, pular];

  late final ChatCommand coca = ChatCommand('coca', 'mostra quem traz a coca na sexta da semana', (ChatContext context) async {
    await responder(context, () async {
      final dia = await _service.proximo();
      if (dia == null) return 'Sem registros.';

      final confirmado = dia.confirmado ? ' (já confirmou ✅)' : '';
      return '${mencionar(dia.pessoa.idDiscord)} você quem traz a coca bro, sexta ${DataUtils.formatarData(dia.data)}, se liga!$confirmado';
    });
  });

  late final ChatCommand fila = ChatCommand('fila', 'mostra a fila de quem traz a coca nas próximas sextas', _mostrarFila);

  /// Mesma lista do [fila], com o nome que o pessoal já usa.
  late final ChatCommand listar = ChatCommand('listar', 'mostra a lista da coca inteira', _mostrarFila);

  Future<void> _mostrarFila(ChatContext context) async {
    await responder(context, () async {
      final fila = await _service.fila();
      if (fila.isEmpty) return 'Ninguém na fila da coca.';

      final linhas = fila.map((d) => '${d.posicao}. ${DataUtils.formatarDiaMes(d.data)} - ${d.pessoa.nome}${d.confirmado ? ' ✅' : ''}');
      return '**Fila da coca**\n${linhas.join('\n')}';
    });
  }

  late final ChatCommand confirmar = ChatCommand('confirmar', 'confirma que você traz a coca no seu dia', (ChatContext context) async {
    await responder(context, () async {
      final dia = await _service.confirmar(context.user.id.toString());

      return 'Valeu ${mencionar(dia.pessoa.idDiscord)}! Coca confirmada para a sexta ${DataUtils.formatarData(dia.data)}.';
    }, mensagensErro: {404: _foraDaFila});
  });

  late final ChatCommand pular = ChatCommand('pular', 'pula a sua vez: você troca de lugar com o próximo da fila', (ChatContext context) async {
    await responder(context, () async {
      final idDiscord = context.user.id.toString();

      final diaAnterior = await _service.diaDaPessoa(idDiscord);
      final novoDia = await _service.pular(idDiscord);

      // Quem ficou com o dia que era da pessoa (o próximo da fila).
      final substituto = (await _service.fila()).where((d) => d.data == diaAnterior.data).firstOrNull;
      final novaData = DataUtils.formatarData(novoDia.data);

      if (substituto == null) {
        return 'Beleza! Não tem ninguém depois de você na fila, então sua vez foi para a sexta $novaData.';
      }
      return 'Beleza! ${substituto.pessoa.nome} traz na sexta ${DataUtils.formatarData(diaAnterior.data)} e você ficou com a sexta $novaData.';
    }, mensagensErro: {404: _foraDaFila});
  });
}
