import 'package:cocolaus_bot/shared/api/api_exception.dart';
import 'package:nyxx/nyxx.dart';
import 'package:nyxx_commands/nyxx_commands.dart';

/// Base das classes de comando. Cada módulo tem a sua e devolve os comandos
/// dela no `commands` do módulo, que o `CommandHub` registra.
abstract class BaseCommand {
  List<ChatCommand> get commands;

  /// Executa o comando e responde no canal com a mensagem que ele gerar.
  ///
  /// Erros da API viram resposta em vez de o comando ficar mudo:
  /// [mensagensErro] troca a mensagem por status HTTP (ex.: `{404: '...'}`); os
  /// demais usam a mensagem da `ApiException`.
  Future<void> responder(ChatContext context, Future<String> Function() gerarMensagem, {Map<int, String> mensagensErro = const {}}) async {
    String mensagem;

    try {
      mensagem = await gerarMensagem();
    } on ApiException catch (e) {
      print('[${context.command.name}] $e');
      mensagem = mensagensErro[e.statusCode] ?? e.message;
    } catch (e, s) {
      print('[${context.command.name}] Erro inesperado: $e\n$s');
      mensagem = 'Deu ruim aqui, tenta de novo daqui a pouco.';
    }

    await context.respond(MessageBuilder(content: mensagem));
  }

  /// Menção do Discord para um id (`<@id>`).
  String mencionar(String idDiscord) => '<@$idDiscord>';
}
