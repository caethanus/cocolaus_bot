import 'dart:io';

import 'package:cocolaus_bot/modules/dia_coca/repository/dia_coca_repository.dart';
import 'package:cocolaus_bot/modules/pessoa/repository/pessoa_repository.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

class BotDatabase {
  static const _diaCocaIndexSql = '''
  CREATE UNIQUE INDEX IF NOT EXISTS idx_dias_coca_data
  ON dias_coca(data)
  WHERE data IS NOT NULL;
  ''';

  // Datas em horário local (Brasil), igual ao cron e ao getProximo.
  static const _diaCocaTriggerSql = '''
  CREATE TRIGGER trg_dia_coca_insert
  AFTER INSERT ON dias_coca
  BEGIN
      UPDATE dias_coca
      SET data = (
          WITH RECURSIVE sextas(data) AS (
              SELECT date(
                  'now', 'localtime',
                  '+' || (
                      (5 - CAST(strftime('%w', 'now', 'localtime') AS INTEGER) + 7) % 7
                  ) || ' days'
              )

              UNION ALL

              SELECT date(data, '+7 days')
              FROM sextas
              WHERE data < date('now', 'localtime', '+365 days')
          )
          SELECT sextas.data
          FROM sextas
          WHERE NOT EXISTS (
              SELECT 1
              FROM dias_coca
              WHERE dias_coca.data = sextas.data
                AND dias_coca.id_dias_coca != NEW.id_dias_coca
          )
          ORDER BY sextas.data
          LIMIT 1
      )
      WHERE id_dias_coca = NEW.id_dias_coca;
  END;
  ''';

  final Database connection;

  BotDatabase() : connection = _openDatabase() {
    migrate();
  }

  static String get _dbPath => p.join(Directory.current.path, 'db', 'cocolaus.db');

  static Database _openDatabase() {
    final directory = Directory(p.dirname(_dbPath));

    if (!directory.existsSync()) {
      directory.createSync(recursive: true);
    }

    final database = sqlite3.open(_dbPath);

    database.execute('PRAGMA foreign_keys = ON;');

    return database;
  }

  void close() => connection.close();

  void migrate() {
    final result = connection.select('PRAGMA user_version;');

    var currentVersion = result.first['user_version'] as int;

    if (currentVersion < 2) {
      _backupBeforeMigration(currentVersion);
    }

    if (currentVersion < 1) {
      PessoaRepository().create(connection);
      DiaCocaRepository().create(connection);

      // Índice/trigger são criados apenas na v2, após reconstrução do schema legado e deduplicação.

      connection.execute('PRAGMA user_version = 1;');
      currentVersion = 1;
    }

    if (currentVersion < 2) {
      connection.execute('BEGIN;');

      try {
        if (_hasLegacyDiaCocaSchema()) {
          _rebuildLegacyDiaCocaTable();
        }

        DiaCocaRepository().create(connection);
        _deduplicateDiasCocaData();
        _createDiaCocaIndexAndTrigger();

        connection.execute('PRAGMA user_version = 2;');
        connection.execute('COMMIT;');
      } catch (_) {
        _rollbackIfActive();
        rethrow;
      }

      currentVersion = 2;
    }
  }

  void _backupBeforeMigration(int versao) {
    final existe = connection.select("SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'dias_coca';").isNotEmpty;

    if (!existe) return;

    final destino = p.join(p.dirname(_dbPath), 'cocolaus.db.bak-v$versao');

    if (File(destino).existsSync()) {
      print('Backup já existe, mantido: $destino');
      return;
    }

    File(_dbPath).copySync(destino);
    print('Backup do banco criado em: $destino');
  }

  // Reverte a transação aberta sem mascarar o erro original.
  void _rollbackIfActive() {
    if (connection.autocommit) return;

    try {
      connection.execute('ROLLBACK;');
    } catch (erro) {
      print('Falha ao executar ROLLBACK da migração: $erro');
    }
  }

  // Mantém uma linha por data (menor criado_em, depois menor rowid) e zera `data` das demais.
  void _deduplicateDiasCocaData() {
    connection.execute('''
    UPDATE dias_coca SET data = NULL
    WHERE data IS NOT NULL
      AND rowid NOT IN (
        SELECT (
          SELECT k.rowid
          FROM dias_coca k
          WHERE k.data = d.data
          ORDER BY k.criado_em IS NULL, k.criado_em, k.rowid
          LIMIT 1
        )
        FROM dias_coca d
        WHERE d.data IS NOT NULL
      );
    ''');

    final ajustadas = connection.updatedRows;

    if (ajustadas > 0) {
      print('Migração v2: $ajustadas registro(s) de dias_coca com data duplicada tiveram data zerada.');
    }
  }

  void _createDiaCocaIndexAndTrigger() {
    connection.execute(_diaCocaIndexSql);
    connection.execute('DROP TRIGGER IF EXISTS trg_dia_coca_insert;');
    connection.execute(_diaCocaTriggerSql);
  }

  bool _hasLegacyDiaCocaSchema() {
    final columns = connection.select('PRAGMA table_info(dias_coca);').map((row) => row['name'] as String).toSet();

    return columns.contains('id_pessoa_semana') && !columns.contains('nome_pessoa');
  }

  void _rebuildLegacyDiaCocaTable() {
    connection.execute('DROP TRIGGER IF EXISTS trg_dia_coca_insert;');
    connection.execute('DROP INDEX IF EXISTS idx_dias_coca_data;');
    connection.execute('ALTER TABLE dias_coca RENAME TO dias_coca_legacy;');

    DiaCocaRepository().create(connection);

    connection.execute('''
    INSERT INTO dias_coca (id_dias_coca, criado_em, nome_pessoa, data, status_dia_coca)
    SELECT
        l.id_dias_coca,
        l.criado_em,
        COALESCE(
            (
                SELECT p.nome
                FROM pessoas p
                WHERE p.id_pessoas = l.id_pessoa_semana
                   OR p.id_discord = l.id_pessoa_semana
                LIMIT 1
            ),
            l.id_pessoa_semana
        ),
        l.data,
        l.status_dia_coca
    FROM dias_coca_legacy l;
    ''');

    connection.execute('DROP TABLE dias_coca_legacy;');
  }
}
