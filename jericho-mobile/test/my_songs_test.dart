import 'package:flutter_test/flutter_test.dart';
import 'package:jericho/features/devotions/devotion_models.dart';
import 'package:jericho/features/devotions/my_songs.dart';

void main() {
  test('titre lisible tiré du nom de fichier', () {
    expect(songTitleFromFile('03 - Mon_chant.mp3'), 'Mon chant');
    expect(songTitleFromFile('/x/Ta fidélité.m4a'), 'Ta fidélité');
    expect(songTitleFromFile('12.Hosanna  (live).mp3'), 'Hosanna (live)');
    expect(songTitleFromFile('2024.mp3'), '2024');
  });

  test('un chant par jour, différent matin et soir', () {
    final songs = [for (var i = 0; i < 3; i++) MySong(id: '$i', title: 'Chant $i', path: '/p/$i.mp3')];
    final day = DateTime(2026, 12, 26);
    final morning = mySongOfTheDay(songs, DevotionSlot.morning, day)!;
    final evening = mySongOfTheDay(songs, DevotionSlot.evening, day)!;
    expect(morning.id, isNot(evening.id));
    expect(mySongOfTheDay(songs, DevotionSlot.morning, day.add(const Duration(days: 1)))!.id, isNot(morning.id));
    expect(mySongOfTheDay(songs, DevotionSlot.morning, day, shift: 1)!.id, isNot(morning.id));
    expect(mySongOfTheDay(const [], DevotionSlot.morning, day), isNull);

    // Deux chants : ils alternent chaque jour, et jamais le même matin et soir.
    final two = songs.take(2).toList();
    final m1 = mySongOfTheDay(two, DevotionSlot.morning, day)!.id;
    expect(mySongOfTheDay(two, DevotionSlot.evening, day)!.id, isNot(m1));
    expect(mySongOfTheDay(two, DevotionSlot.morning, day.add(const Duration(days: 1)))!.id, isNot(m1));
  });
}
