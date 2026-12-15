import 'package:cocolaus_bot/config/bot/bot_config.dart';
import 'package:cocolaus_bot/config/env/bot_env.dart';
import 'package:cocolaus_bot/modules/cafe/module/cafe_module.dart';
import 'package:cocolaus_bot/modules/dia_coca/module/dia_coca_module.dart';
import 'package:cocolaus_bot/modules/pessoa/module/pessoa_module.dart';
import 'package:cocolaus_bot/shared/api/bot_api.dart';
import 'package:cocolaus_bot/shared/api/bot_api_interface.dart';
import 'package:cocolaus_bot/shared/cron/cron_job.dart';
import 'package:cocolaus_bot/shared/module/base_module.dart';
import 'package:get_it/get_it.dart';

Future<void> main() async {
  final getIt = GetIt.instance;

  final env = BotEnv.carregar();
  print('Ambiente: ${env.ambiente.name} | API: ${env.urlApi}');

  // Registrados antes dos módulos: os repositories dependem do IApi.
  getIt.registerSingleton<BotEnv>(env);
  getIt.registerLazySingleton<IApi>(() => BotApi(env.urlApi));

  List<BaseModule> modules = [PessoaModule(getIt), DiaCocaModule(getIt), CafeModule()];

  BotConfig botConfig = BotConfig(modules, token: env.tokenDiscord);

  await botConfig.init();

  CronJob cronJob = CronJob();

  cronJob.executeJobs(await botConfig.getClient());
}
