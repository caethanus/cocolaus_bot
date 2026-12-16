import 'package:cocolaus_bot/modules/cafe/cafe_command.dart';
import 'package:cocolaus_bot/modules/cafe/module/cafe_module_interface.dart';
import 'package:cocolaus_bot/shared/module/base_module.dart';
import 'package:nyxx_commands/nyxx_commands.dart';

class CafeModule extends BaseModule implements ICafeModule {
  final _command = CafeCommand();

  @override
  List<ChatCommand> get commands => _command.commands;

  /// Sem dependências: o comando de café não usa a API.
  @override
  void registerModule() {}
}
