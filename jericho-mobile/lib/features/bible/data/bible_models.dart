import 'dart:ui' show Locale;

class Book {
  const Book({
    required this.id,
    required this.nameFr,
    required this.nameEn,
    required this.isNewTestament,
    required this.chapterCount,
  });

  final int id;
  final String nameFr;
  final String nameEn;
  final bool isNewTestament;
  final int chapterCount;

  String name(Locale locale) => locale.languageCode == 'fr' ? nameFr : nameEn;
}

class Verse {
  const Verse({required this.bookId, required this.chapter, required this.number, required this.text});

  final int bookId;
  final int chapter;
  final int number;
  final String text;

  VerseRef get ref => (bookId: bookId, chapter: chapter, verse: number);
}

/// Référence d'un verset ; un record a l'égalité par valeur (utile comme clé).
typedef VerseRef = ({int bookId, int chapter, int verse});

/// Position de lecture : un livre et un chapitre.
typedef ChapterRef = ({int bookId, int chapter});
