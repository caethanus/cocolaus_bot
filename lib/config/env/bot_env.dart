import 'dart:io';

import 'package:dotenv/dotenv.dart';

/// Lê e valida o `.env` na inicialização do bot. [carregar] é chamado uma vez,
/// no início do `main`; depois os valores ficam disponíveis pelos getters.
///
/// No Docker, o compose monta o `.env.prod` como `/app/.env`.
abstract final class BotEnv {
  static const obrigatorias = ['TOKEN_BOT_DISCORD', 'PRODUCAO'];

  static DotEnv? _env;

  static void carregar({String arquivo = '.env'}) {
    if (!File(arquivo).existsSync()) {
      throw StateError('Arquivo $arquivo não encontrado. Copie o .env.example para $arquivo e preencha.');
    }

    final env = DotEnv(quiet: true)..load([arquivo]);

    final faltando = obrigatorias.where((nome) => (env[nome] ?? '').trim().isEmpty).toList();
    if (faltando.isNotEmpty) {
      throw StateError('Variáveis obrigatórias não definidas no $arquivo: ${faltando.join(', ')}');
    }

    final producao = env['PRODUCAO']!.trim().toLowerCase();
    if (producao != 'true' && producao != 'false') {
      throw StateError('PRODUCAO deve ser true ou false, veio "$producao".');
    }

    _env = env;
  }

  static String get tokenDiscord => _ler('TOKEN_BOT_DISCORD');

  static bool get producao => _ler('PRODUCAO').toLowerCase() == 'true';

  static String _ler(String nome) {
    final env = _env ?? (throw StateError('BotEnv.carregar() precisa ser chamado no início do main.'));
    return env[nome]!.trim();
  }
}
