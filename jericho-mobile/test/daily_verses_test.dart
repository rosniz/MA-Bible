import 'package:flutter_test/flutter_test.dart';
import 'package:jericho/features/today/daily_verse.dart';
import 'package:jericho/features/today/daily_verses.dart';
import 'package:jericho/features/today/today_screen.dart';

void main() {
  test('365 versets, tous différents, un par jour de l\'année', () {
    expect(dailyVerses.length, 365);
    expect(dailyVerses.toSet().length, 365);
    final year = {for (var d = 0; d < 365; d++) dailyVerseRef(DateTime(2027, 1, 1 + d))};
    expect(year.length, 365);
    expect(dailyVerseRef(DateTime(2027, 1, 1)), dailyVerses.first);
  });

  test('verset du combat lu depuis l\'API et depuis la copie locale', () {
    final api = DailyVerse.fromApi({
      'combat': {'id': 3, 'title': 'Libération', 'category': 'deliverance'},
      'day': 4,
      'source': 'day',
      'verse': {'book_id': 6, 'chapter': 6, 'verse_start': 18, 'verse_end': 20, 'reference': 'Josué 6:18-20', 'text': 'La muraille tomba.'},
    })!;
    expect(api.span, '18-20');
    expect(api.combatTitle, 'Libération');
    expect(api.meditationStart.verseEnd, 20);
    final back = DailyVerse.fromApi(api.toJson())!;
    expect((back.bookId, back.chapter, back.verseStart, back.verseEnd, back.combatTitle), (6, 6, 18, 20, 'Libération'));
    expect(DailyVerse.fromApi({'verse': {'book_id': 6}}), isNull);
  });
}
