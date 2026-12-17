import 'package:nyxx/nyxx.dart';
import 'package:nyxx_commands/nyxx_commands.dart';

/// Só quem tem o cargo "Bot Maintance" pode usar os comandos que mudam a lista da coca.
final AbstractCheck botMaintenanceCheck = RoleCheck.id(Snowflake.parse('1542535524575613069'), name: 'Bot Maintance');
