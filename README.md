# cocolaus_bot

Bot do Discord do Cocolaus. Os dados (pessoas e fila da coca) ficam na
[cocolaus_bot_api](../cocolaus_bot_api): o bot só chama os endpoints dela.

## Configuração

O bot lê tudo de um `.env`, que não vai para o git:

```powershell
Copy-Item .env.example .env
```

| Variável | O que é |
|---|---|
| `TOKEN_BOT_DISCORD` | Token do bot no Discord |
| `PRODUCAO` | `false`: API local (`http://localhost:8080`). `true`: API de produção (`http://cocolaus_api_prod:8080`, na rede Docker) |

As duas são obrigatórias: sem o `.env`, ou com algum valor faltando ou
inválido, o bot para logo na subida com uma mensagem dizendo o que falta. As
URLs da API ficam em [`BotApi`](lib/shared/api/bot_api.dart).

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
reiniciado sem mexer na API.

```
cocolaus-prod (compose da API)          cocolaus-bot (este compose)
  cocolaus_postgres_prod                  cocolaus_bot ──► Discord (token)
  cocolaus_api_prod :8080  ◄──── rede "cocolaus" ────┘
```

1. Suba a API de produção primeiro (ver o README da `cocolaus_bot_api`). O
   compose dela cria a rede Docker `cocolaus`, que este compose usa.
2. Crie o `.env.prod` (fora do git) e coloque o token. O `PRODUCAO=true` já vem
   no modelo:

   ```powershell
   Copy-Item .env.prod.example .env.prod
   ```

3. Suba o bot:

   ```powershell
   docker compose up -d --build
   ```

O compose monta o `.env.prod` como `/app/.env` dentro do container, então o bot
lê o `.env` como fora do Docker. O arquivo não é copiado para a imagem: o token
não fica gravado nas camadas dela.

| Comando | Para quê |
|---|---|
| `docker compose logs -f bot` | Acompanhar o log |
| `docker compose up -d --build` | Atualizar depois de mudar o código |
| `docker compose down` | Parar e remover o container (a API continua no ar) |

Se o `.env.prod` não existir, o `up` falha em vez de criar uma pasta vazia no
lugar. Se a rede ainda não existir (API nunca subiu nessa máquina), ele falha
com `network cocolaus declared as external, but could not be found`.

**Rode um bot só por token.** Se outra instância estiver conectada com o mesmo
token (o bot antigo no PC, por exemplo), as duas respondem aos comandos. Pare a
antiga antes de subir o container.

## Comandos

Prefixo `!` ou menção ao bot.

| Comando | O que faz | Endpoint |
|---|---|---|
| `!registrar <nome> [@usuário]` | Cadastra (padrão: quem chamou) e mostra o dia na fila | `POST /pessoas`, `GET /dias-coca/pessoa/<idDiscord>` |
| `!remover [@usuário]` | Tira da fila (padrão: quem chamou) | `GET /pessoas/discord/<idDiscord>`, `DELETE /pessoas/<id>` |
| `!coca` | Quem traz na próxima sexta | `GET /dias-coca/fila` |
| `!fila` | Fila das próximas sextas | `GET /dias-coca/fila` |
| `!confirmar` | Confirma que você traz no seu dia | `POST /dias-coca/pessoa/<idDiscord>/confirmar` |
| `!pular` | Troca de lugar com o próximo da fila: ele traz no seu dia e você fica com o dele | `POST /dias-coca/pessoa/<idDiscord>/pular` |
| `!tome [quem]` | Pois tome | — |
| `!coffe-time` | Chama todos para o café (só no #coffe-time) | — |

O aviso de sexta (quem traz a coca hoje) é feito pela API, pelo job
`aviso-coca`, e não pelo bot.

Erros da API viram resposta no canal: cada comando trata o status que importa
para ele (por exemplo, 404 = "você não está na fila") e os demais mostram a
mensagem da API. Se ela estiver fora do ar, o comando avisa.

## Estrutura

- `lib/config/env/bot_env.dart`: lê e valida o `.env` no início do `main`.
- `lib/shared/api/`: cliente HTTP (`BotApi`, Dio), dono das URLs de dev e
  prod, e `ApiException` (mensagem + status). Os erros do Dio passam por um
  `switch` no tipo do erro.
- `lib/shared/repository/` e `lib/shared/service/`: bases de leitura
  (`BaseRead*`) e de leitura + escrita (`Base*`), no mesmo desenho da API.
  O dia da coca é só leitura: o banco cria e move os dias.
- `lib/shared/utils/data_utils.dart`: padrão de datas (`DateTime` no código,
  ISO 8601 UTC na API, formatação `dd/MM/yyyy`).
- `lib/shared/command/base_command.dart`: base das classes de comando, com o
  `responder` (trata os erros da API) e o `mencionar`.
- `lib/modules/<módulo>/`: entity, repository, service, a classe de comandos e o
  module que registra tudo no GetIt e expõe os comandos. Comandos genéricos,
  sem entidade, ficam no módulo `mensagem`.

## Testes

Ainda sem testes automatizados: a abordagem está em definição.
