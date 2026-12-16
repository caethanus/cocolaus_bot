import 'package:cocolaus_bot/config/bot/bot_config.dart';
import 'package:cocolaus_bot/config/env/bot_env.dart';
import 'package:cocolaus_bot/modules/cafe/module/cafe_module.dart';
import 'package:cocolaus_bot/modules/dia_coca/module/dia_coca_module.dart';
import 'package:cocolaus_bot/modules/mensagem/module/mensagem_module.dart';
import 'package:cocolaus_bot/modules/pessoa/module/pessoa_module.dart';
import 'package:cocolaus_bot/shared/api/bot_api.dart';
import 'package:cocolaus_bot/shared/api/bot_api_interface.dart';
import 'package:cocolaus_bot/shared/module/base_module.dart';
import 'package:get_it/get_it.dart';

Future<void> main() async {
  BotEnv.carregar();
  print('Ambiente: ${BotEnv.producao ? 'produção' : 'desenvolvimento'} | API: ${BotApi.baseUrl}');

  final getIt = GetIt.instance;

  // Registrado antes dos módulos: os repositories dependem do IApi.
  getIt.registerLazySingleton<IApi>(() => BotApi());

  List<BaseModule> modules = [PessoaModule(getIt), DiaCocaModule(getIt), CafeModule(), MensagemModule()];

  BotConfig botConfig = BotConfig(modules);

  await botConfig.init();
}
