# O pubspec exige Dart >= 3.12.2 (o .fvmrc usa Flutter 3.50.1 / Dart 3.14).
FROM dart:3.14 AS build

WORKDIR /app
COPY pubspec.* ./
RUN dart pub get

COPY . .
RUN dart pub get --offline
RUN dart compile exe bin/main.dart -o bin/bot

FROM scratch
# /runtime traz as libs do sistema e os certificados (conexão TLS com o Discord).
COPY --from=build /runtime/ /
# Fuso de Brasília: o cron de sexta às 9h e o "hoje" do aviso usam a hora local.
COPY --from=build /usr/share/zoneinfo/America/Sao_Paulo /etc/localtime
COPY --from=build /usr/share/zoneinfo/America/Sao_Paulo /usr/share/zoneinfo/America/Sao_Paulo
ENV TZ=America/Sao_Paulo
WORKDIR /app
COPY --from=build /app/bin/bot /app/
# Token e URL da API vêm do docker-compose.yml (.env.prod).
ENV APP_ENV=prod
CMD ["./bot"]
