import 'dart:io';

import 'package:dotenv/dotenv.dart';

/// Ambiente em que o bot roda. Define para qual API ele aponta.
enum Ambiente {
  dev,
  prod;

  static Ambiente fromNome(String? nome) {
    if (nome == null) return Ambiente.dev;

    return Ambiente.values.firstWhere(
      (a) => a.name == nome.toLowerCase(),
      orElse: () => throw StateError('APP_ENV inválido: "$nome". Use dev ou prod.'),
    );
  }
}

/// Configurações do bot lidas do `.env` (e das variáveis do sistema, que têm
/// prioridade).
///
/// Variáveis:
/// - `TOKEN_BOT_DISCORD` (obrigatória): token do bot no Discord.
/// - `APP_ENV`: `dev` (padrão) ou `prod`.
/// - `API_URL_DEV`: URL da API em dev. Padrão: [urlApiDevPadrao].
/// - `API_URL_PROD`: URL da API em prod. Obrigatória quando `APP_ENV=prod`.
class BotEnv {
  /// A API em dev sobe com `SERVER_PORT=8080` (padrão do `cocolaus_bot_api`).
  static const urlApiDevPadrao = 'http://localhost:8080';

  final Ambiente ambiente;

  final String tokenDiscord;

  /// URL base da API, sem barra no fim. Ex.: `http://localhost:8080`.
  final String urlApi;

  const BotEnv({required this.ambiente, required this.tokenDiscord, required this.urlApi});

  bool get producao => ambiente == Ambiente.prod;

  /// Lê as configurações. [variaveis] substitui o `.env`/sistema (útil em testes).
  factory BotEnv.carregar([Map<String, String>? variaveis]) {
    // No container não há .env: as variáveis vêm do docker compose (.env.prod).
    final DotEnv? dotEnv = variaveis == null ? DotEnv(includePlatformEnvironment: true) : null;
    if (dotEnv != null && File('.env').existsSync()) dotEnv.load();

    String? ler(String chave) {
      final valor = (variaveis != null ? variaveis[chave] : dotEnv![chave])?.trim();
      return (valor == null || valor.isEmpty) ? null : valor;
    }

    final ambiente = Ambiente.fromNome(ler('APP_ENV'));

    final token = ler('TOKEN_BOT_DISCORD') ?? (throw StateError('TOKEN_BOT_DISCORD não encontrado nas variáveis de ambiente'));

    final url = switch (ambiente) {
      Ambiente.dev => ler('API_URL_DEV') ?? urlApiDevPadrao,
      Ambiente.prod => ler('API_URL_PROD') ?? (throw StateError('API_URL_PROD é obrigatória quando APP_ENV=prod')),
    };

    return BotEnv(ambiente: ambiente, tokenDiscord: token, urlApi: _validarUrl(url));
  }

  static String _validarUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || !(uri.isScheme('http') || uri.isScheme('https')) || uri.host.isEmpty) {
      throw StateError('URL da API inválida: "$url". Exemplo: http://localhost:8080');
    }

    return url.endsWith('/') ? url.substring(0, url.length - 1) : url;
  }
}
