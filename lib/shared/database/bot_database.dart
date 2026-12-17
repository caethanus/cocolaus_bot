import 'dart:io';

import 'package:cocolaus_bot/modules/dia_coca/repository/dia_coca_repository.dart';
import 'package:cocolaus_bot/modules/pessoa/repository/pessoa_repository.dart';
import 'package:cocolaus_bot/shared/utils/project_root.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

class BotDatabase {
  final Database connection;

  BotDatabase() : connection = _openDatabase() {
    migrate();
  }

  static Database _openDatabase() {
    final directory = Directory(p.join(projectRoot, 'db'));

    if (!directory.existsSync()) {
      directory.createSync(recursive: true);
    }

    final path = p.join(directory.path, 'cocolaus.db');

    final database = sqlite3.open(path);

    database.execute('PRAGMA foreign_keys = ON;');

    return database;
  }

  void close() => connection.close();

  void migrate() {
    final result = connection.select('PRAGMA user_version;');

    final currentVersion = result.first['user_version'] as int;

    if (currentVersion < 1) {
      PessoaRepository().create(connection);
      DiaCocaRepository().create(connection);

      _criarIndicesETriggersDiaCoca();

      connection.execute('PRAGMA user_version = 1;');
    }

    if (_versaoAtual() < 2) {
      _migrarDiaCocaParaNomePessoa();

      connection.execute('PRAGMA user_version = 2;');
    }
  }

  int _versaoAtual() => connection.select('PRAGMA user_version;').first['user_version'] as int;

  void _criarIndicesETriggersDiaCoca() {
    connection.execute('''
    CREATE UNIQUE INDEX IF NOT EXISTS idx_dias_coca_data
    ON dias_coca(data)
    WHERE data IS NOT NULL;
    ''');

    connection.execute('''
    CREATE TRIGGER IF NOT EXISTS trg_dia_coca_insert
    AFTER INSERT ON dias_coca
    BEGIN
        UPDATE dias_coca
        SET data = (
            WITH RECURSIVE sextas(data) AS (
                SELECT date(
                    'now',
                    '+' || (
                        (5 - CAST(strftime('%w', 'now') AS INTEGER) + 7) % 7
                    ) || ' days'
                )

                UNION ALL

                SELECT date(data, '+7 days')
                FROM sextas
                WHERE data < date('now', '+365 days')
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
    ''');
  }

  /// Bancos criados antes do commit que trocou `id_pessoa_semana` por `nome_pessoa`
  /// ficaram com o schema antigo (user_version 0 + tabela antiga), e o CREATE TABLE IF NOT EXISTS
  /// não altera tabelas existentes. Reconstrói `dias_coca` preservando as linhas.
  void _migrarDiaCocaParaNomePessoa() {
    final colunas = connection.select('PRAGMA table_info(dias_coca);').map((r) => r['name'] as String).toList();

    if (colunas.contains('nome_pessoa')) return;

    connection.execute('BEGIN;');
    try {
      connection.execute('DROP TRIGGER IF EXISTS trg_dia_coca_insert;');
      connection.execute('DROP INDEX IF EXISTS idx_dias_coca_data;');
      connection.execute('ALTER TABLE dias_coca RENAME TO dias_coca_legado;');

      DiaCocaRepository().create(connection);

      connection.execute('''
      INSERT INTO dias_coca (id_dias_coca, criado_em, nome_pessoa, data, status_dia_coca)
      SELECT id_dias_coca, criado_em, id_pessoa_semana, data, status_dia_coca
      FROM dias_coca_legado;
      ''');

      connection.execute('DROP TABLE dias_coca_legado;');

      // Bancos antigos podem ter datas repetidas (de antes do índice único): mantém a mais antiga.
      connection.execute('''
      DELETE FROM dias_coca
      WHERE data IS NOT NULL
        AND rowid NOT IN (SELECT MIN(rowid) FROM dias_coca WHERE data IS NOT NULL GROUP BY data);
      ''');

      _criarIndicesETriggersDiaCoca();

      connection.execute('COMMIT;');
    } catch (_) {
      // O SQLite pode já ter desfeito a transação (ex.: disco cheio); não mascarar o erro original.
      if (!connection.autocommit) connection.execute('ROLLBACK;');
      rethrow;
    }
  }
}
