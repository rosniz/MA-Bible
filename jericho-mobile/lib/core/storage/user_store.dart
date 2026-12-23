import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../features/bible/data/bible_models.dart';

/// Données personnelles de l'utilisateur, stockées sur le téléphone
/// (surlignages, notes, favoris, réglages). Fonctionne sans réseau ;
/// la synchronisation avec l'API viendra par-dessus.
///
/// Le schéma est versionné avec `PRAGMA user_version` : chaque mise à jour
/// de l'app ajoute une migration à [_migrations] sans toucher aux données.
class UserStore {
  UserStore(this._db) {
    _db.execute('PRAGMA foreign_keys = ON');
    _db.execute('PRAGMA journal_mode = WAL');
    _migrate();
  }

  final Database _db;

  static Future<UserStore> open() async {
    final dir = await getApplicationDocumentsDirectory();
    return UserStore(sqlite3.open(p.join(dir.path, 'jericho_user.db')));
  }

  /// Base en mémoire, pour les tests.
  factory UserStore.inMemory() => UserStore(sqlite3.openInMemory());

  static const _migrations = <String>[
    // v1
    '''
    CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT NOT NULL);
    CREATE TABLE highlights (
      book_id INTEGER NOT NULL, chapter INTEGER NOT NULL, verse INTEGER NOT NULL,
      color TEXT NOT NULL,
      updated_at INTEGER NOT NULL,
      PRIMARY KEY (book_id, chapter, verse)
    );
    CREATE TABLE notes (
      book_id INTEGER NOT NULL, chapter INTEGER NOT NULL, verse INTEGER NOT NULL,
      body TEXT NOT NULL,
      updated_at INTEGER NOT NULL,
      PRIMARY KEY (book_id, chapter, verse)
    );
    CREATE TABLE favorites (
      book_id INTEGER NOT NULL, chapter INTEGER NOT NULL, verse INTEGER NOT NULL,
      created_at INTEGER NOT NULL,
      PRIMARY KEY (book_id, chapter, verse)
    );
    ''',
  ];

  int get schemaVersion => _db.select('PRAGMA user_version').first.columnAt(0) as int;

  void _migrate() {
    for (var v = schemaVersion; v < _migrations.length; v++) {
      _db.execute('BEGIN');
      try {
        _db.execute(_migrations[v]);
        _db.execute('PRAGMA user_version = ${v + 1}');
        _db.execute('COMMIT');
      } catch (_) {
        _db.execute('ROLLBACK');
        rethrow;
      }
    }
  }

  static int _now() => DateTime.now().millisecondsSinceEpoch;

  /// Déplace surlignages, notes et favoris vers de nouveaux numéros de versets
  /// (changement de traduction). Une cible déjà occupée est remplacée.
  void remapVerses(Map<VerseRef, VerseRef> map) {
    if (map.isEmpty) return;
    _db.execute('BEGIN');
    try {
      for (final table in const ['highlights', 'notes', 'favorites']) {
        final rows = _db.select('SELECT * FROM $table');
        final moving = [
          for (final r in rows)
            if (map[(bookId: r['book_id'] as int, chapter: r['chapter'] as int, verse: r['verse'] as int)]
                case final to?)
              (row: r, to: to),
        ];
        for (final m in moving) {
          _db.execute('DELETE FROM $table WHERE book_id = ? AND chapter = ? AND verse = ?',
              [m.row['book_id'], m.row['chapter'], m.row['verse']]);
        }
        for (final m in moving) {
          final cols = rows.columnNames;
          final values = [
            for (final c in cols)
              switch (c) {
                'book_id' => m.to.bookId,
                'chapter' => m.to.chapter,
                'verse' => m.to.verse,
                _ => m.row[c],
              },
          ];
          _db.execute(
            'INSERT OR REPLACE INTO $table (${cols.join(', ')}) VALUES (${List.filled(cols.length, '?').join(', ')})',
            values,
          );
        }
      }
      _db.execute('COMMIT');
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  // ── Réglages ────────────────────────────────────────────────────────────

  String? getSetting(String key) {
    final rows = _db.select('SELECT value FROM settings WHERE key = ?', [key]);
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  void setSetting(String key, String? value) {
    if (value == null) {
      _db.execute('DELETE FROM settings WHERE key = ?', [key]);
    } else {
      _db.execute(
        'INSERT INTO settings (key, value) VALUES (?, ?) ON CONFLICT(key) DO UPDATE SET value = excluded.value',
        [key, value],
      );
    }
  }

  // ── Surlignages ─────────────────────────────────────────────────────────

  Map<VerseRef, String> highlights() => {
        for (final r in _db.select('SELECT book_id, chapter, verse, color FROM highlights'))
          (bookId: r['book_id'] as int, chapter: r['chapter'] as int, verse: r['verse'] as int): r['color'] as String,
      };

  void setHighlights(Iterable<VerseRef> refs, String? color) {
    final stmt = color == null
        ? _db.prepare('DELETE FROM highlights WHERE book_id = ? AND chapter = ? AND verse = ?')
        : _db.prepare(
            'INSERT INTO highlights (book_id, chapter, verse, color, updated_at) VALUES (?, ?, ?, ?, ?) '
            'ON CONFLICT DO UPDATE SET color = excluded.color, updated_at = excluded.updated_at',
          );
    _db.execute('BEGIN');
    try {
      for (final r in refs) {
        stmt.execute(color == null ? [r.bookId, r.chapter, r.verse] : [r.bookId, r.chapter, r.verse, color, _now()]);
      }
      _db.execute('COMMIT');
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    } finally {
      stmt.close();
    }
  }

  // ── Notes ───────────────────────────────────────────────────────────────

  Map<VerseRef, String> notes() => {
        for (final r in _db.select('SELECT book_id, chapter, verse, body FROM notes'))
          (bookId: r['book_id'] as int, chapter: r['chapter'] as int, verse: r['verse'] as int): r['body'] as String,
      };

  void setNote(VerseRef ref, String? body) {
    if (body == null || body.trim().isEmpty) {
      _db.execute('DELETE FROM notes WHERE book_id = ? AND chapter = ? AND verse = ?', [ref.bookId, ref.chapter, ref.verse]);
    } else {
      _db.execute(
        'INSERT INTO notes (book_id, chapter, verse, body, updated_at) VALUES (?, ?, ?, ?, ?) '
        'ON CONFLICT DO UPDATE SET body = excluded.body, updated_at = excluded.updated_at',
        [ref.bookId, ref.chapter, ref.verse, body.trim(), _now()],
      );
    }
  }

  // ── Favoris ─────────────────────────────────────────────────────────────

  Set<VerseRef> favorites() => {
        for (final r in _db.select('SELECT book_id, chapter, verse FROM favorites ORDER BY created_at DESC'))
          (bookId: r['book_id'] as int, chapter: r['chapter'] as int, verse: r['verse'] as int),
      };

  void setFavorite(VerseRef ref, bool favorite) {
    if (favorite) {
      _db.execute(
        'INSERT OR IGNORE INTO favorites (book_id, chapter, verse, created_at) VALUES (?, ?, ?, ?)',
        [ref.bookId, ref.chapter, ref.verse, _now()],
      );
    } else {
      _db.execute('DELETE FROM favorites WHERE book_id = ? AND chapter = ? AND verse = ?', [ref.bookId, ref.chapter, ref.verse]);
    }
  }

  void close() => _db.close();
}
