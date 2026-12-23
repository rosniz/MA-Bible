import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:jericho/features/bible/data/bible_models.dart';
import 'package:jericho/features/plans/data/reading_plans.dart';
import 'package:jericho/features/plans/plan_providers.dart';

// Nombre de chapitres des 66 livres.
const _counts = [
  50, 40, 27, 36, 34, 24, 21, 4, 31, 24, 22, 25, 29, 36, 10, 13, 10, 42, 150, 31, 12, 8, 66, 52, 5, 48, 12, 14, 3, 9, 1, 4,
  7, 3, 3, 3, 2, 14, 4, 28, 16, 24, 21, 28, 16, 16, 13, 6, 6, 4, 4, 5, 3, 6, 4, 3, 1, 13, 5, 5, 3, 5, 1, 1, 1, 22,
];
final books = [
  for (var i = 0; i < 66; i++)
    Book(id: i + 1, nameFr: 'Livre${i + 1}', nameEn: 'Book${i + 1}', isNewTestament: i >= 39, chapterCount: _counts[i]),
];

void main() {
  test('chaque plan couvre ses chapitres sans trou ni doublon, et aucun jour vide', () {
    for (final plan in buildCatalog(books)) {
      final all = [for (final d in plan.days) ...d];
      expect(all.toSet().length, all.length, reason: plan.id);
      expect(plan.days.every((d) => d.isNotEmpty), isTrue, reason: plan.id);
    }
    final catalog = {for (final p in buildCatalog(books)) p.id: p};
    expect(catalog['bible365']!.chapterCount, 1189);
    expect(catalog['bible365']!.days.length, 365);
    expect(catalog['gospels30']!.chapterCount, 89);
    expect(catalog['psalms30']!.days.first.length, 5);
    expect(catalog['warfare21']!.days.length, 21);
  });

  test('libellé de lecture : plages et changement de livre', () {
    Book book(int id) => books[id - 1];
    const fr = Locale('fr');
    expect(readingLabelFor([(bookId: 40, chapter: 1), (bookId: 40, chapter: 2), (bookId: 40, chapter: 3)], book, fr),
        'Livre40 1–3');
    expect(readingLabelFor([(bookId: 41, chapter: 16), (bookId: 42, chapter: 1), (bookId: 42, chapter: 2)], book, fr),
        'Livre41 16 · Livre42 1–2');
    expect(readingLabelFor([(bookId: 19, chapter: 91)], book, fr), 'Livre19 91');
  });

  test('prochain jour : le premier non lu, null quand tout est lu', () {
    final p = PlanProgress(startedOn: DateTime(2026), done: {1, 2, 4});
    expect(p.nextDay(5), 3);
    expect(PlanProgress(startedOn: DateTime(2026), done: {1, 2, 3}).nextDay(3), isNull);
    final back = PlanProgress.fromJson(p.toJson().cast<String, dynamic>());
    expect(back.done, {1, 2, 4});
  });
}
