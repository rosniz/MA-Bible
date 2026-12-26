import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../features/bible/data/bible_models.dart';

/// Données personnelles de l'utilisateur, stockées sur le téléphone
/// (surlignages, notes, favoris, réglages). Fonctionne sans réseau ;
/// chaque changement est aussi noté dans `sync_changes`, que la
/// synchronisation envoie au compte (voir annotation_sync.dart).
///
/// Le schéma est versionné avec `PRAGMA user_version` : chaque mise à jour
/// de l'app ajoute une migration à [_migrations] sans toucher aux données.
/// Un surlignage, une note ou un favori qui change (value null = supprimé).
typedef AnnotationChange = ({String kind, VerseRef ref, String? value, int changedAt});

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
    // v2 : changements à envoyer au compte (value NULL = supprimé).
    '''
    CREATE TABLE sync_changes (
      kind TEXT NOT NULL,
      book_id INTEGER NOT NULL, chapter INTEGER NOT NULL, verse INTEGER NOT NULL,
      value TEXT,
      changed_at INTEGER NOT NULL,
      PRIMARY KEY (kind, book_id, chapter, verse)
    );
    ''',
    // v3 : chapitres lus.
    '''
    CREATE TABLE read_chapters (
      book_id INTEGER NOT NULL, chapter INTEGER NOT NULL,
      read_at INTEGER NOT NULL,
      PRIMARY KEY (book_id, chapter)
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
      for (final table in const ['highlights', 'notes', 'favorites', 'sync_changes']) {
        final rows = _db.select('SELECT * FROM $table');
        final moving = [
          for (final r in rows)
            if (map[(bookId: r['book_id'] as int, chapter: r['chapter'] as int, verse: r['verse'] as int)]
                case final to?)
              (row: r, to: to),
        ];
        for (final m in moving) {
          _db.execute('DELETE FROM $table WHERE book_id = ? AND chapter = ? AND verse = ?', [
            m.row['book_id'],
            m.row['chapter'],
            m.row['verse'],
          ]);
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
      final now = _now();
      for (final r in refs) {
        stmt.execute(color == null ? [r.bookId, r.chapter, r.verse] : [r.bookId, r.chapter, r.verse, color, now]);
        _track('highlight', r, color, now);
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
    final text = body?.trim() ?? '';
    _track('note', ref, text.isEmpty ? null : text, _now());
    if (body == null || body.trim().isEmpty) {
      _db.execute('DELETE FROM notes WHERE book_id = ? AND chapter = ? AND verse = ?', [
        ref.bookId,
        ref.chapter,
        ref.verse,
      ]);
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
    _track('favorite', ref, favorite ? '' : null, _now());
    if (favorite) {
      _db.execute('INSERT OR IGNORE INTO favorites (book_id, chapter, verse, created_at) VALUES (?, ?, ?, ?)', [
        ref.bookId,
        ref.chapter,
        ref.verse,
        _now(),
      ]);
    } else {
      _db.execute('DELETE FROM favorites WHERE book_id = ? AND chapter = ? AND verse = ?', [
        ref.bookId,
        ref.chapter,
        ref.verse,
      ]);
    }
  }

  // ── Chapitres lus ───────────────────────────────────────────────────────
  // Pour le compte, un chapitre lu est rangé au verset 1 (kind « read »).

  Set<ChapterRef> readChapters() => {
    for (final r in _db.select('SELECT book_id, chapter FROM read_chapters'))
      (bookId: r['book_id'] as int, chapter: r['chapter'] as int),
  };

  void setChapterRead(ChapterRef c, bool read) {
    final now = _now();
    _track('read', (bookId: c.bookId, chapter: c.chapter, verse: 1), read ? '' : null, now);
    if (read) {
      _db.execute('INSERT OR IGNORE INTO read_chapters (book_id, chapter, read_at) VALUES (?, ?, ?)', [
        c.bookId,
        c.chapter,
        now,
      ]);
    } else {
      _db.execute('DELETE FROM read_chapters WHERE book_id = ? AND chapter = ?', [c.bookId, c.chapter]);
    }
  }

  // ── Synchronisation avec le compte ──────────────────────────────────────

  void _track(String kind, VerseRef r, String? value, int at) => _db.execute(
    'INSERT INTO sync_changes (kind, book_id, chapter, verse, value, changed_at) VALUES (?, ?, ?, ?, ?, ?) '
    'ON CONFLICT DO UPDATE SET value = excluded.value, changed_at = excluded.changed_at',
    [kind, r.bookId, r.chapter, r.verse, value, at],
  );

  static AnnotationChange _row(Row r, String kind, String? value, int at) => (
    kind: kind,
    ref: (bookId: r['book_id'] as int, chapter: r['chapter'] as int, verse: r['verse'] as int),
    value: value,
    changedAt: at,
  );

  /// Changements pas encore envoyés.
  List<AnnotationChange> pendingChanges() => [
    for (final r in _db.select('SELECT * FROM sync_changes'))
      _row(r, r['kind'] as String, r['value'] as String?, r['changed_at'] as int),
  ];

  /// Tout ce que le téléphone contient, pour la première synchronisation d'un compte.
  List<AnnotationChange> allAnnotations() => [
    for (final r in _db.select('SELECT * FROM highlights'))
      _row(r, 'highlight', r['color'] as String, r['updated_at'] as int),
    for (final r in _db.select('SELECT * FROM notes')) _row(r, 'note', r['body'] as String, r['updated_at'] as int),
    for (final r in _db.select('SELECT * FROM favorites')) _row(r, 'favorite', '', r['created_at'] as int),
    for (final r in _db.select('SELECT book_id, chapter, read_at FROM read_chapters'))
      (
        kind: 'read',
        ref: (bookId: r['book_id'] as int, chapter: r['chapter'] as int, verse: 1),
        value: '',
        changedAt: r['read_at'] as int,
      ),
  ];

  /// Oublie les changements envoyés (sauf s'ils ont encore changé depuis).
  void clearSent(Iterable<AnnotationChange> sent) {
    final stmt = _db.prepare(
      'DELETE FROM sync_changes WHERE kind = ? AND book_id = ? AND chapter = ? AND verse = ? AND changed_at <= ?',
    );
    try {
      for (final c in sent) {
        stmt.execute([c.kind, c.ref.bookId, c.ref.chapter, c.ref.verse, c.changedAt]);
      }
    } finally {
      stmt.close();
    }
  }

  /// Applique les changements venus du compte, sans les renvoyer. Un changement
  /// local plus récent, pas encore envoyé, est gardé.
  void applyRemote(Iterable<AnnotationChange> changes) {
    _db.execute('BEGIN');
    try {
      for (final c in changes) {
        final r = c.ref;
        final local = _db.select(
          'SELECT changed_at FROM sync_changes WHERE kind = ? AND book_id = ? AND chapter = ? AND verse = ?',
          [c.kind, r.bookId, r.chapter, r.verse],
        );
        if (local.isNotEmpty && (local.first['changed_at'] as int) > c.changedAt) continue;
        if (c.kind == 'read') {
          if (c.value == null) {
            _db.execute('DELETE FROM read_chapters WHERE book_id = ? AND chapter = ?', [r.bookId, r.chapter]);
          } else {
            _db.execute('INSERT OR IGNORE INTO read_chapters (book_id, chapter, read_at) VALUES (?, ?, ?)', [
              r.bookId,
              r.chapter,
              c.changedAt,
            ]);
          }
          continue;
        }
        final table = switch (c.kind) {
          'highlight' => 'highlights',
          'note' => 'notes',
          'favorite' => 'favorites',
          _ => null,
        };
        if (table == null) continue;
        final where = [r.bookId, r.chapter, r.verse];
        if (c.value == null) {
          _db.execute('DELETE FROM $table WHERE book_id = ? AND chapter = ? AND verse = ?', where);
        } else {
          final (column, stamp) = switch (c.kind) {
            'highlight' => ('color', 'updated_at'),
            'note' => ('body', 'updated_at'),
            _ => (null, 'created_at'),
          };
          _db.execute(
            column == null
                ? 'INSERT OR IGNORE INTO $table (book_id, chapter, verse, $stamp) VALUES (?, ?, ?, ?)'
                : 'INSERT INTO $table (book_id, chapter, verse, $column, $stamp) VALUES (?, ?, ?, ?, ?) '
                      'ON CONFLICT DO UPDATE SET $column = excluded.$column, $stamp = excluded.$stamp',
            [...where, if (column != null) c.value, c.changedAt],
          );
        }
      }
      _db.execute('COMMIT');
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  void close() => _db.close();
}
