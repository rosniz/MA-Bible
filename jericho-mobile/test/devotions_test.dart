import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jericho/core/storage/user_store.dart';
import 'package:jericho/core/storage/user_store_provider.dart';
import 'package:jericho/features/devotions/devotion_models.dart';
import 'package:jericho/features/devotions/devotion_settings.dart';
import 'package:jericho/features/devotions/presentation/devotion_session_screen.dart';
import 'package:jericho/features/devotions/worship.dart';

void main() {
  test('déroulé du matin et du soir', () {
    final morning = devotionPlan(DevotionSlot.morning, DevotionLength.full, const {
      'adoration',
      'verse',
      'meditation',
      'prayer',
      'declaration',
    });
    expect(morning.map((s) => s.step), [
      DevotionStep.praise,
      DevotionStep.adoration,
      DevotionStep.verse,
      DevotionStep.meditation,
      DevotionStep.prayer,
      DevotionStep.declaration,
    ]);
    expect(morning.first.lead, 180);

    final short = devotionPlan(DevotionSlot.morning, DevotionLength.short, const {'adoration', 'verse', 'prayer'});
    expect(short.first.lead, 90);
    expect(short.map((s) => s.step), isNot(contains(DevotionStep.meditation)));

    final evening = devotionPlan(DevotionSlot.evening, DevotionLength.full, const {});
    expect(evening.first.step, DevotionStep.adoration);
    expect(evening.first.part, 'adoration');
    expect(evening.last.step, DevotionStep.rest);
    expect(evening.firstWhere((s) => s.step == DevotionStep.examen).after, 120);
  });

  test('le contenu du serveur est lu', () {
    final d = Devotion.fromJson({
      'date': '2026-12-28',
      'slot': 'evening',
      'length': 'short',
      'title': 'Dans ta paix',
      'theme': 'Déposer ses inquiétudes',
      'adoration': 'Seigneur.',
      'gratitude': 'Merci.',
      'examen': ['Où as-tu vu Dieu ?', 'Que déposes-tu ?'],
      'verse': {'reference': 'Philippiens 4:6-7', 'text': 'Ne vous inquiétez de rien.'},
      'prayer': 'Amen.',
      'blessing': 'Dors en paix.',
    });
    expect(d.slot, DevotionSlot.evening);
    expect(d.textOf('examen'), 'Où as-tu vu Dieu ?\n\nQue déposes-tu ?');
    expect(d.textOf('verse'), 'Ne vous inquiétez de rien.');
    expect(devotionTheme(DevotionSlot.morning, DateTime(2026, 12, 28), 'fr'), 'Confier sa semaine à Dieu');
  });

  test('le chant du jour change chaque jour et respecte le moment', () {
    final songs = [
      for (final (id, m) in [('a', 'morning'), ('b', 'morning'), ('c', 'evening')])
        WorshipSong.fromJson({
          'id': id,
          'kind': 'hymn',
          'category': 'praise',
          'moments': [m],
          'track': 'louange',
          'title': id,
          'stanzas': [
            ['x'],
          ],
        }, 'fr'),
    ];
    final d1 = songOfTheDay(songs, DevotionSlot.morning, DateTime(2026, 12, 28))!;
    final d2 = songOfTheDay(songs, DevotionSlot.morning, DateTime(2026, 12, 29))!;
    expect({d1.id, d2.id}, {'a', 'b'});
    expect(songOfTheDay(songs, DevotionSlot.evening, DateTime(2026, 12, 28))!.id, 'c');
  });

  test('historique et réglages gardés', () {
    final store = UserStore.inMemory();
    final c = ProviderContainer(overrides: [userStoreProvider.overrideWithValue(store)]);
    final day = DateTime(2026, 12, 28);
    c.read(devotionHistoryProvider.notifier).markDone(day, DevotionSlot.morning);
    c.read(devotionLengthProvider.notifier).set(DevotionLength.short);
    c.read(devotionRemindersProvider.notifier).set(DevotionSlot.evening, (hour: 21, minute: 30));
    c.dispose();

    final again = ProviderContainer(overrides: [userStoreProvider.overrideWithValue(store)]);
    expect(again.read(devotionHistoryProvider.notifier).isDone(day, DevotionSlot.morning), isTrue);
    expect(again.read(devotionHistoryProvider.notifier).isDone(day, DevotionSlot.evening), isFalse);
    expect(again.read(devotionLengthProvider), DevotionLength.short);
    expect(again.read(devotionRemindersProvider).evening, (hour: 21, minute: 30));
    expect(again.read(devotionRemindersProvider).morning, isNull);
    expect(slotFor(DateTime(2026, 1, 1, 14, 59)), DevotionSlot.morning);
    expect(slotFor(DateTime(2026, 1, 1, 15)), DevotionSlot.evening);
    again.dispose();
  });
}
