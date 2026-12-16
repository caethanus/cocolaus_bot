import 'package:cocolaus_bot/shared/command/base_command.dart';
import 'package:nyxx/nyxx.dart';
import 'package:nyxx_commands/nyxx_commands.dart';

/// Comandos genéricos de mensagem, que não pertencem a nenhuma entidade.
class MensagemCommand extends BaseCommand {
  @override
  late final List<ChatCommand> commands = [tome];

  late final ChatCommand tome = ChatCommand('tome', 'Mostra uma mensagem especial para um determinado usuario, ou para todos.', (ChatContext context, [@Description('Quem') String? user]) async {
    String mensagem;

    if (user != null) {
      mensagem = '$user pois tomeeeee';
    } else {
      mensagem = 'pois tomeeeee';
    }

    await context.respond(MessageBuilder(content: mensagem));
  });
}
