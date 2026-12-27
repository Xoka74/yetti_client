import 'dart:io';

import 'package:sqlite3/sqlite3.dart';

const _seedVersionKey = 'seed_version';
const _seedVersion = '1';

const _schema = '''
CREATE TABLE IF NOT EXISTS meta (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS collections (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS requests (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  url TEXT NOT NULL,
  collection_id TEXT NOT NULL,
  method TEXT NOT NULL,
  body TEXT,
  query_params TEXT NOT NULL,
  headers TEXT NOT NULL,
  follow_redirects INTEGER NOT NULL,
  max_redirects INTEGER NOT NULL,
  timeout_ms INTEGER,
  FOREIGN KEY (collection_id) REFERENCES collections (id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS requests_collection_id_idx ON requests (collection_id);
''';

/// Opens (creating it if needed) the Yetti SQLite database at [path],
/// applies the schema and seeds the initial sample data on first run.
Future<Database> openYettiDatabase(String path) async {
  final file = File(path);
  await file.parent.create(recursive: true);

  final db = sqlite3.open(path);
  db.execute('PRAGMA journal_mode = WAL;');
  db.execute('PRAGMA foreign_keys = ON;');
  db.execute(_schema);
  _seedIfNeeded(db);

  return db;
}

/// Inserts the initial sample collection and request exactly once, so that
/// deleting the samples later is not undone on the next start.
void _seedIfNeeded(Database db) {
  final seeded = db.select('SELECT value FROM meta WHERE key = ?', [_seedVersionKey]);
  if (seeded.isNotEmpty) return;

  db.execute('INSERT OR IGNORE INTO collections (id, name) VALUES (?, ?)', ['1', 'sample']);
  db.execute(
    '''
    INSERT OR IGNORE INTO requests
      (id, name, url, collection_id, method, body, query_params, headers,
       follow_redirects, max_redirects, timeout_ms)
    VALUES (?, ?, ?, ?, ?, NULL, '{}', '{}', 1, 5, NULL)
    ''',
    ['1', 'sample', 'https://google.com', '1', 'GET'],
  );
  db.execute('INSERT OR REPLACE INTO meta (key, value) VALUES (?, ?)', [_seedVersionKey, _seedVersion]);
}
