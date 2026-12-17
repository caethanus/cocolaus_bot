import 'package:cocolaus_bot/modules/dia_coca/entity/dia_coca.dart';
import 'package:cocolaus_bot/shared/checks/bot_maintenance_check.dart';
import 'package:cocolaus_bot/modules/dia_coca/service/dia_coca_service_interface.dart';
import 'package:get_it/get_it.dart';
import 'package:nyxx/nyxx.dart';
import 'package:nyxx_commands/nyxx_commands.dart';

class DiaCocaCommand {
  static ChatCommand showCocaDay = ChatCommand('coca', 'mostra quem traz a coca na sexta da semana', (ChatContext context) async {
    final diaCocaService = GetIt.instance<IDiaCocaService>();

    final fila = await diaCocaService.listar();

    await context.respond(MessageBuilder(content: _mensagemDaVez(fila.firstOrNull)));
  });

  static ChatCommand nextPerson = ChatCommand('proximo', 'passa a vez para a próxima pessoa da lista da coca', (ChatContext context) async {
    final diaCocaService = GetIt.instance<IDiaCocaService>();

    await context.respond(MessageBuilder(content: _mensagemDaVez(await diaCocaService.proximo())));
  }, checks: [botMaintenanceCheck]);

  static ChatCommand previousPerson = ChatCommand('anterior', 'volta a vez para a pessoa anterior da lista da coca', (ChatContext context) async {
    final diaCocaService = GetIt.instance<IDiaCocaService>();

    await context.respond(MessageBuilder(content: _mensagemDaVez(await diaCocaService.anterior())));
  }, checks: [botMaintenanceCheck]);

  static ChatCommand listPeople = ChatCommand('listar', 'mostra a lista da coca inteira', (ChatContext context) async {
    final diaCocaService = GetIt.instance<IDiaCocaService>();

    final fila = await diaCocaService.listar();
    final linhas = [for (var i = 0; i < fila.length; i++) '${i + 1}. ${fila[i].nomePessoa} - ${_diaMes(fila[i].data!)}'];

    await context.respond(MessageBuilder(content: linhas.isEmpty ? 'Sem registros.' : linhas.join('\n')));
  });

  static String _mensagemDaVez(DiaCocaEntity? daVez) => daVez == null ? 'Sem registros.' : '${daVez.nomePessoa} você quem traz a coca bro, se liga! (${_diaMes(daVez.data!)})';

  static String _diaMes(DateTime data) => '${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}';
}
