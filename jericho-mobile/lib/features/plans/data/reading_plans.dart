import 'dart:ui' show Locale;

import 'package:material_ui/material_ui.dart' show IconData, Icons;

import '../../bible/data/bible_models.dart';

/// Un plan de lecture : une liste de jours, chaque jour quelques chapitres.
class ReadingPlan {
  const ReadingPlan({
    required this.id,
    required this.titleFr,
    required this.titleEn,
    required this.descriptionFr,
    required this.descriptionEn,
    required this.icon,
    required this.days,
  });

  final String id;
  final String titleFr;
  final String titleEn;
  final String descriptionFr;
  final String descriptionEn;
  final IconData icon;
  final List<List<ChapterRef>> days;

  String title(Locale l) => l.languageCode == 'fr' ? titleFr : titleEn;
  String description(Locale l) => l.languageCode == 'fr' ? descriptionFr : descriptionEn;
  int get chapterCount => days.fold(0, (n, d) => n + d.length);
}

/// Tous les chapitres des livres [from] à [to] (inclus).
List<ChapterRef> chaptersOf(List<Book> books, int from, [int? to]) => [
      for (final b in books.where((b) => b.id >= from && b.id <= (to ?? from)))
        for (var c = 1; c <= b.chapterCount; c++) (bookId: b.id, chapter: c),
    ];

/// Répartit les chapitres le plus régulièrement possible sur [days] jours.
List<List<ChapterRef>> splitIntoDays(List<ChapterRef> chapters, int days) => [
      for (var i = 0; i < days; i++)
        chapters.sublist(i * chapters.length ~/ days, (i + 1) * chapters.length ~/ days),
    ];

/// « Matthieu 1–3 », « Marc 16 · Luc 1–2 ».
String readingLabelFor(List<ChapterRef> day, Book Function(int) book, Locale locale) {
  final parts = <String>[];
  var i = 0;
  while (i < day.length) {
    var j = i;
    while (j + 1 < day.length && day[j + 1].bookId == day[i].bookId && day[j + 1].chapter == day[j].chapter + 1) {
      j++;
    }
    final name = book(day[i].bookId).name(locale);
    parts.add(i == j ? '$name ${day[i].chapter}' : '$name ${day[i].chapter}–${day[j].chapter}');
    i = j + 1;
  }
  return parts.join(' · ');
}

// Passages choisis pour le combat spirituel (livre, chapitre).
const _warfare = <ChapterRef>[
  (bookId: 6, chapter: 1), (bookId: 6, chapter: 6), (bookId: 2, chapter: 14),
  (bookId: 7, chapter: 7), (bookId: 9, chapter: 17), (bookId: 14, chapter: 20),
  (bookId: 19, chapter: 18), (bookId: 19, chapter: 27), (bookId: 19, chapter: 91),
  (bookId: 23, chapter: 40), (bookId: 23, chapter: 54), (bookId: 27, chapter: 10),
  (bookId: 41, chapter: 11), (bookId: 42, chapter: 10), (bookId: 44, chapter: 16),
  (bookId: 45, chapter: 8), (bookId: 47, chapter: 10), (bookId: 49, chapter: 6),
  (bookId: 59, chapter: 4), (bookId: 60, chapter: 5), (bookId: 66, chapter: 12),
];

List<ReadingPlan> buildCatalog(List<Book> books) => [
      ReadingPlan(
        id: 'warfare21',
        titleFr: 'Combat spirituel en 21 jours',
        titleEn: 'Spiritual battle in 21 days',
        descriptionFr: 'De Jéricho à l\'armure de Dieu : les grands textes de victoire.',
        descriptionEn: 'From Jericho to the armour of God: the great victory passages.',
        icon: Icons.shield_outlined,
        days: [for (final c in _warfare) [c]],
      ),
      ReadingPlan(
        id: 'gospels30',
        titleFr: 'Les Évangiles en 30 jours',
        titleEn: 'The Gospels in 30 days',
        descriptionFr: 'Marche avec Jésus, de Matthieu à Jean.',
        descriptionEn: 'Walk with Jesus, from Matthew to John.',
        icon: Icons.wb_twilight_rounded,
        days: splitIntoDays(chaptersOf(books, 40, 43), 30),
      ),
      ReadingPlan(
        id: 'psalms30',
        titleFr: 'Les Psaumes en 30 jours',
        titleEn: 'The Psalms in 30 days',
        descriptionFr: 'Cinq psaumes par jour pour prier avec les mots de David.',
        descriptionEn: 'Five psalms a day to pray with the words of David.',
        icon: Icons.music_note_rounded,
        days: splitIntoDays(chaptersOf(books, 19), 30),
      ),
      ReadingPlan(
        id: 'proverbs31',
        titleFr: 'Proverbes en 31 jours',
        titleEn: 'Proverbs in 31 days',
        descriptionFr: 'Un chapitre de sagesse par jour.',
        descriptionEn: 'One chapter of wisdom a day.',
        icon: Icons.lightbulb_outline_rounded,
        days: splitIntoDays(chaptersOf(books, 20), 31),
      ),
      ReadingPlan(
        id: 'acts28',
        titleFr: 'Les Actes en 28 jours',
        titleEn: 'Acts in 28 days',
        descriptionFr: 'La puissance du Saint-Esprit dans l\'Église naissante.',
        descriptionEn: 'The power of the Holy Spirit in the early Church.',
        icon: Icons.local_fire_department_outlined,
        days: splitIntoDays(chaptersOf(books, 44), 28),
      ),
      ReadingPlan(
        id: 'nt90',
        titleFr: 'Le Nouveau Testament en 90 jours',
        titleEn: 'The New Testament in 90 days',
        descriptionFr: 'Trois chapitres par jour, de Matthieu à l\'Apocalypse.',
        descriptionEn: 'Three chapters a day, from Matthew to Revelation.',
        icon: Icons.auto_stories_outlined,
        days: splitIntoDays(chaptersOf(books, 40, 66), 90),
      ),
      ReadingPlan(
        id: 'bible365',
        titleFr: 'La Bible en un an',
        titleEn: 'The Bible in a year',
        descriptionFr: 'Toute la Parole, de la Genèse à l\'Apocalypse, en 365 jours.',
        descriptionEn: 'The whole Word, from Genesis to Revelation, in 365 days.',
        icon: Icons.menu_book_rounded,
        days: splitIntoDays(chaptersOf(books, 1, 66), 365),
      ),
    ];
