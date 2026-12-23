import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import 'bible_models.dart';

/// Accès en lecture seule à la Bible embarquée (aucun réseau nécessaire).
///
/// La base est livrée dans les assets ; au premier lancement (ou quand
/// [_dbVersion] change) elle est copiée dans le dossier de l'app, car SQLite
/// ne peut pas ouvrir directement un fichier d'asset.
class BibleRepository {
  BibleRepository._(this._db, this._books, this.translation);

  /// Une Bible par langue (domaine public), construites par tool/build_bible_db.py.
  static const _bibles = {
    'fr': (asset: 'assets/bible/bible_fr_lsg1910.db', file: 'bible_fr_lsg1910', translation: 'LSG1910'),
    'en': (asset: 'assets/bible/bible_en_web.db', file: 'bible_en_web', translation: 'WEB'),
  };

  /// Traduction ouverte : LSG1910 (Louis Segond 1910) ou WEB (World English Bible).
  final String translation;
  /// À augmenter à chaque reconstruction des bases (tool/build_bible_db.py) :
  /// la copie déjà installée sur le téléphone est alors remplacée.
  static const _dbVersion = 2;

  final Database _db;
  final List<Book> _books;

  List<Book> get books => _books;

  Book book(int id) => _books[id - 1];

  static Future<BibleRepository> open([String language = 'fr']) async {
    final bible = _bibles[language] ?? _bibles['fr']!;
    final dir = await getApplicationSupportDirectory();
    final file = File(p.join(dir.path, '${bible.file}_v$_dbVersion.db'));
    if (!file.existsSync()) {
      final data = await rootBundle.load(bible.asset);
      final tmp = File('${file.path}.tmp');
      await tmp.writeAsBytes(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes), flush: true);
      await tmp.rename(file.path);
      // Nettoie les anciennes versions de la base.
      for (final old in dir.listSync().whereType<File>()) {
        final name = p.basename(old.path);
        // Anciennes versions de cette langue (et l'ancienne traduction française, APEE).
        final prefix = 'bible_${language == 'en' ? 'en' : 'fr'}_';
        if (name.startsWith(prefix) && name.endsWith('.db') && old.path != file.path) old.deleteSync();
      }
    }
    var db = sqlite3.open(file.path, mode: OpenMode.readOnly);
    // Copie incomplète (ancienne construction restée sous le même nom) : on la remplace.
    if (db.select("SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'verse_map'").isEmpty) {
      db.close();
      file.deleteSync();
      return open(language);
    }
    final books = db
        .select('SELECT id, name_fr, name_en, testament, chapter_count FROM books ORDER BY id')
        .map((r) => Book(
              id: r['id'] as int,
              nameFr: r['name_fr'] as String,
              nameEn: r['name_en'] as String,
              isNewTestament: r['testament'] == 'NT',
              chapterCount: r['chapter_count'] as int,
            ))
        .toList(growable: false);
    return BibleRepository._(db, books, bible.translation);
  }

  List<Verse> chapter(int bookId, int chapter) => _db
      .select(
        'SELECT verse, text FROM verses WHERE book_id = ? AND chapter = ? ORDER BY verse',
        [bookId, chapter],
      )
      .map((r) => Verse(bookId: bookId, chapter: chapter, number: r['verse'] as int, text: r['text'] as String))
      .toList(growable: false);

  /// Numéros d'une autre traduction ([source]) -> numéros de celle-ci, là où ils diffèrent.
  Map<VerseRef, VerseRef> mapFrom(String source) => {
        for (final r in _db.select(
            'SELECT book_id, chapter, verse, new_chapter, new_verse FROM verse_map WHERE source = ?', [source]))
          (bookId: r['book_id'] as int, chapter: r['chapter'] as int, verse: r['verse'] as int): (
            bookId: r['book_id'] as int,
            chapter: r['new_chapter'] as int,
            verse: r['new_verse'] as int,
          ),
      };

  late final Map<VerseRef, VerseRef> _fromLsg = translation == 'LSG1910' ? const {} : mapFrom('LSG1910');

  /// Une référence notée en numérotation Segond (versets du jour), dans cette traduction.
  VerseRef fromLsg(VerseRef ref) => _fromLsg[ref] ?? ref;

  late final Map<VerseRef, VerseRef> _toLsg = {for (final e in _fromLsg.entries) e.value: e.key};

  /// Numéro Segond d'un verset de la traduction ouverte (celui que garde le compte).
  VerseRef toLsg(VerseRef ref) => _toLsg[ref] ?? ref;

  Verse? verse(VerseRef ref) {
    final rows = _db.select(
      'SELECT text FROM verses WHERE book_id = ? AND chapter = ? AND verse = ?',
      [ref.bookId, ref.chapter, ref.verse],
    );
    if (rows.isEmpty) return null;
    return Verse(bookId: ref.bookId, chapter: ref.chapter, number: ref.verse, text: rows.first['text'] as String);
  }

  /// Recherche plein texte, insensible aux accents (« eternel » trouve « Éternel »).
  /// Chaque mot est cherché comme préfixe : « mura » trouve « muraille ».
  List<Verse> search(String query, {int limit = 200}) {
    final terms = RegExp(r"[\p{L}\p{N}]+", unicode: true)
        .allMatches(query)
        .map((m) => '"${m.group(0)}"*')
        .toList();
    if (terms.isEmpty) return const [];
    return _db
        .select(
          '''
          SELECT v.book_id, v.chapter, v.verse, v.text
          FROM verses_fts f JOIN verses v ON v.id = f.rowid
          WHERE verses_fts MATCH ?
          ORDER BY rank
          LIMIT ?
          ''',
          [terms.join(' '), limit],
        )
        .map((r) => Verse(
              bookId: r['book_id'] as int,
              chapter: r['chapter'] as int,
              number: r['verse'] as int,
              text: r['text'] as String,
            ))
        .toList(growable: false);
  }
}
