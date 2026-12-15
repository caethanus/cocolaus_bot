import 'package:cocolaus_bot/modules/dia_coca/service/dia_coca_service_interface.dart';
import 'package:cocolaus_bot/shared/command/responder.dart';
import 'package:cocolaus_bot/shared/extensions/date_time_extension.dart';
import 'package:get_it/get_it.dart';
import 'package:nyxx_commands/nyxx_commands.dart';

class DiaCocaCommand {
  static const _foraDaFila = 'Você não está na fila da coca. Use !registrar para entrar.';

  static IDiaCocaService get _service => GetIt.instance<IDiaCocaService>();

  static ChatCommand showCocaDay = ChatCommand('coca', 'mostra quem traz a coca na sexta da semana', (ChatContext context) async {
    await responder(context, () async {
      final dia = await _service.proximo();
      if (dia == null) return 'Sem registros.';

      final confirmado = dia.confirmado ? ' (já confirmou ✅)' : '';
      return '${mencionar(dia.pessoa.idDiscord)} você quem traz a coca bro, sexta ${dia.data.formatoData}, se liga!$confirmado';
    });
  });

  static ChatCommand fila = ChatCommand('fila', 'mostra a fila de quem traz a coca nas próximas sextas', (ChatContext context) async {
    await responder(context, () async {
      final fila = await _service.fila();
      if (fila.isEmpty) return 'Ninguém na fila da coca.';

      final linhas = fila.map((d) => '${d.posicao}. ${d.data.formatoDiaMes} - ${d.pessoa.nome}${d.confirmado ? ' ✅' : ''}');
      return '**Fila da coca**\n${linhas.join('\n')}';
    });
  });

  static ChatCommand confirmar = ChatCommand('confirmar', 'confirma que você traz a coca no seu dia', (ChatContext context) async {
    await responder(context, () async {
      final dia = await _service.confirmar(context.user.id.toString());

      return 'Valeu ${mencionar(dia.pessoa.idDiscord)}! Coca confirmada para a sexta ${dia.data.formatoData}.';
    }, mensagensErro: {404: _foraDaFila});
  });

  static ChatCommand pular = ChatCommand('pular', 'pula a sua vez: a fila anda e você vai para o fim', (ChatContext context) async {
    await responder(context, () async {
      final dia = await _service.pular(context.user.id.toString());

      return 'Beleza, você foi para o fim da fila. Seu novo dia é a sexta ${dia.data.formatoData}.';
    }, mensagensErro: {404: _foraDaFila});
  });
}
