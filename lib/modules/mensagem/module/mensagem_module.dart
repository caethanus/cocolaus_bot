import 'package:cocolaus_bot/modules/mensagem/mensagem_command.dart';
import 'package:cocolaus_bot/modules/mensagem/module/mensagem_module_interface.dart';
import 'package:cocolaus_bot/shared/module/base_module.dart';
import 'package:nyxx_commands/nyxx_commands.dart';

class MensagemModule extends BaseModule implements IMensagemModule {
  final _command = MensagemCommand();

  @override
  List<ChatCommand> get commands => _command.commands;

  /// Sem dependências: os comandos de mensagem não usam a API.
  @override
  void registerModule() {}
}
