import 'package:cocolaus_bot/config/env/bot_env.dart';
import 'package:cocolaus_bot/shared/hub/command_hub/command_hub.dart';
import 'package:cocolaus_bot/shared/module/base_module.dart';
import 'package:nyxx/nyxx.dart';
import 'package:nyxx_commands/nyxx_commands.dart';

class BotConfig {
  late final NyxxGateway client;
  final CommandsPlugin _commands = CommandsPlugin(prefix: mentionOr((_) => '!'));
  final List<BaseModule> modules;
  final String _token = BotEnv.tokenDiscord;

  BotConfig(this.modules);

  Future<void> init() async {
    client = await Nyxx.connectGateway(_token, GatewayIntents.allUnprivileged | GatewayIntents.messageContent, options: GatewayClientOptions(plugins: [logging, cliIntegration, _commands]));
    CommandHub(_commands, modules).registerAll();

    final botUser = await getUser();

    print('Conectado como ${botUser.username}');
  }

  Future<User> getUser() async {
    return await client.user.get();
  }

  Future<NyxxGateway> getClient() async => client;
}
