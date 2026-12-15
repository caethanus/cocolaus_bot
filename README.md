# cocolaus_bot

Bot do Discord do Cocolaus. Os dados (pessoas e fila da coca) ficam na
[cocolaus_bot_api](../cocolaus_bot_api): o bot só chama os endpoints dela.

## Configuração

Copie o exemplo e preencha. O `.env` não vai para o git.

```powershell
Copy-Item .env.example .env
```

| Variável | Obrigatória | O que é |
|---|---|---|
| `TOKEN_BOT_DISCORD` | sim | Token do bot no Discord |
| `APP_ENV` | não | `dev` (padrão) ou `prod`: escolhe a URL da API |
| `API_URL_DEV` | não | API em dev. Padrão: `http://localhost:8080` |
| `API_URL_PROD` | com `APP_ENV=prod` | API em produção |

Variáveis definidas no sistema têm prioridade sobre o `.env`.

## Rodando

O SDK vem do FVM (`.fvmrc`, Flutter 3.50.1 / Dart 3.14). Em dev, suba a
`cocolaus_bot_api` antes (ver o README dela).

```powershell
dart pub get
dart run bin/main.dart
```

Na subida o bot mostra o ambiente e a URL da API em uso.

## Rodando no Docker (produção)

O bot tem um container próprio, separado da API: ele pode ser atualizado e
reiniciado sem mexer na API, e só precisa do token do Discord e da URL da API.

```
cocolaus-prod (compose da API)          cocolaus-bot (este compose)
  cocolaus_postgres_prod                  cocolaus_bot ──► Discord (token)
  cocolaus_api_prod :8080  ◄──── rede "cocolaus" ────┘
```

1. Suba a API de produção primeiro (ver o README da `cocolaus_bot_api`). O
   compose dela cria a rede Docker `cocolaus`, que este compose usa.
2. Crie o `.env.prod` (fora do git) e coloque o token:

   ```powershell
   Copy-Item .env.prod.example .env.prod
   ```

   O `API_URL_PROD` já vem apontando para `http://cocolaus_api_prod:8080`, o nome
   do container da API na rede. Se a API estiver em outra máquina, use a URL dela.
3. Suba o bot:

   ```powershell
   docker compose --env-file .env.prod up -d --build
   ```

| Comando | Para quê |
|---|---|
| `docker compose logs -f bot` | Acompanhar o log |
| `docker compose up -d --build` | Atualizar depois de mudar o código |
| `docker compose down` | Parar e remover o container (a API continua no ar) |

A imagem usa o fuso de Brasília, então o aviso de sexta sai às 9h de Brasília.
Se a rede ainda não existir (API nunca subiu nessa máquina), o `up` falha com
`network cocolaus declared as external, but could not be found`.

**Rode um bot só por token.** Se outra instância estiver conectada com o mesmo
token (o bot antigo no PC, por exemplo), as duas respondem aos comandos. Pare a
antiga antes de subir o container.

## Comandos

Prefixo `!` ou menção ao bot.

| Comando | O que faz | Endpoint |
|---|---|---|
| `!registrar <nome> [@usuário]` | Cadastra (padrão: quem chamou) e mostra o dia na fila | `POST /pessoas`, `GET /dias-coca/pessoa/<idDiscord>` |
| `!remover [@usuário]` | Tira da fila (padrão: quem chamou) | `GET /pessoas`, `DELETE /pessoas/<id>` |
| `!coca` | Quem traz na próxima sexta | `GET /dias-coca/fila` |
| `!fila` | Fila das próximas sextas | `GET /dias-coca/fila` |
| `!confirmar` | Confirma que você traz no seu dia | `POST /dias-coca/pessoa/<idDiscord>/confirmar` |
| `!pular` | Pula sua vez e vai para o fim da fila | `POST /dias-coca/pessoa/<idDiscord>/pular` |
| `!tome [quem]` | Pois tome | — |
| `!coffe-time` | Chama todos para o café (só no #coffe-time) | — |

Toda sexta às 9h (horário do PC do bot) o job avisa no #geral quem traz a coca.
Se a API estiver fora do ar, os comandos respondem avisando, em vez de ficarem mudos.

## Estrutura

- `lib/config/env/bot_env.dart`: lê o `.env` e escolhe a URL da API.
- `lib/shared/api/`: cliente HTTP (`BotApi`, Dio) e `ApiException` (status + mensagem da API).
- `lib/shared/repository/` e `lib/shared/service/`: bases de leitura
  (`BaseRead*`) e de leitura + escrita (`Base*`), no mesmo desenho da API.
  O dia da coca é só leitura: o banco cria e move os dias.
- `lib/shared/command/responder.dart`: executa o comando e transforma erros da API em resposta.
- `lib/modules/<módulo>/`: entity, repository, service, comandos e o module que registra tudo no GetIt.

## Testes

```powershell
dart test
```

Cobrem a configuração de ambiente e o mapeamento do JSON da API, com uma API falsa (sem rede).
