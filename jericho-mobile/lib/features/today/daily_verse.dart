import 'dart:ui' show Locale;

import '../bible/data/bible_repository.dart';
import '../meditate/data/meditation.dart';

/// Le verset du jour : de la liste des 365, ou celui du combat en cours (choisi par le serveur).
class DailyVerse {
  const DailyVerse({
    required this.bookId,
    required this.chapter,
    required this.verseStart,
    required this.verseEnd,
    required this.text,
    this.combatTitle,
  });

  final int bookId;
  final int chapter;
  final int verseStart;
  final int verseEnd;
  final String text;

  /// Renseigné quand le verset vient du combat en cours.
  final String? combatTitle;

  String get span => verseEnd == verseStart ? '$verseStart' : '$verseStart-$verseEnd';

  String reference(BibleRepository bible, Locale locale) => '${bible.book(bookId).name(locale)} $chapter:$span';

  MeditationStart get meditationStart => MeditationStart(
        bookId: bookId,
        chapter: chapter,
        verseStart: verseStart,
        verseEnd: verseEnd == verseStart ? null : verseEnd,
      );

  Map<String, Object?> toJson() => {
        'book_id': bookId,
        'chapter': chapter,
        'verse_start': verseStart,
        'verse_end': verseEnd,
        'text': text,
        'combat_title': combatTitle,
      };

  /// Réponse de GET /combats/verse-of-the-day/ (ou copie locale).
  static DailyVerse? fromApi(Map<String, dynamic> j) {
    final v = (j['verse'] as Map?)?.cast<String, dynamic>() ?? j;
    final book = v['book_id'], chapter = v['chapter'], start = v['verse_start'], text = v['text'];
    if (book is! int || chapter is! int || start is! int || text is! String || text.isEmpty) return null;
    return DailyVerse(
      bookId: book,
      chapter: chapter,
      verseStart: start,
      verseEnd: v['verse_end'] as int? ?? start,
      text: text,
      combatTitle: ((j['combat'] as Map?)?['title'] as String?) ?? j['combat_title'] as String?,
    );
  }
}
