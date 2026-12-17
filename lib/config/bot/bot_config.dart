import 'package:cocolaus_bot/shared/hub/command_hub/command_hub.dart';
import 'package:cocolaus_bot/shared/module/base_module.dart';
import 'package:cocolaus_bot/shared/utils/project_root.dart';
import 'package:path/path.dart' as p;
import 'package:dotenv/dotenv.dart';
import 'package:nyxx/nyxx.dart';
import 'package:nyxx_commands/nyxx_commands.dart';

class BotConfig {
  late final NyxxGateway client;
  final CommandsPlugin _commands = CommandsPlugin(prefix: mentionOr((_) => '!'));
  final List<BaseModule> modules;

  BotConfig(this.modules);

  Future<void> init() async {
    var env = DotEnv(includePlatformEnvironment: true)..load([p.join(projectRoot, '.env')]);

    client = await Nyxx.connectGateway(_getBotEnv(env), GatewayIntents.allUnprivileged | GatewayIntents.messageContent, options: GatewayClientOptions(plugins: [logging, cliIntegration, _commands]));
    CommandHub(_commands, modules).registerAll();

    // Sem isso, quem não tem o cargo veria só "o aplicativo não respondeu".
    _commands.onCommandError.listen((erro) async {
      if (erro is! CheckFailedException) return;

      await erro.context.respond(MessageBuilder(content: 'Você precisa do cargo Bot Maintance para usar esse comando.'), level: ResponseLevel.hint);
    });

    final botUser = await getUser();

    print('Conectado como ${botUser.username}');
  }

  String _getBotEnv(DotEnv env) {
    final token = env['TOKEN_BOT_DISCORD'];
    if (token == null) {
      throw StateError('TOKEN_BOT_DISCORD não encontrado. Crie o arquivo .env na raiz do projeto (veja .env.example) ou defina a variável de ambiente TOKEN_BOT_DISCORD.');
    }

    return token;
  }

  Future<User> getUser() async {
    return await client.user.get();
  }

  Future<NyxxGateway> getClient() async => client;
}
