import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jericho/core/storage/user_store.dart';
import 'package:jericho/core/storage/user_store_provider.dart';
import 'package:jericho/features/kids/kids_data.dart';
import 'package:jericho/features/kids/presentation/kids_verse_game_screen.dart';

void main() {
  late UserStore store;
  late ProviderContainer container;

  setUp(() {
    store = UserStore.inMemory();
    container = ProviderContainer(overrides: [userStoreProvider.overrideWithValue(store)]);
  });
  tearDown(() => container.dispose());

  test('code parent : seule une empreinte salée est gardée, et le bon code ouvre', () {
    final kids = container.read(kidsModeProvider.notifier);
    expect(container.read(kidsModeProvider), isFalse);
    kids.enable('2580');
    expect(container.read(kidsModeProvider), isTrue);
    expect(store.getSetting('kids.pin'), isNot(contains('2580')));
    expect(kids.checkPin('2580'), isTrue);
    expect(kids.checkPin('0000'), isFalse);

    // Relu au démarrage suivant.
    final again = ProviderContainer(overrides: [userStoreProvider.overrideWithValue(store)]);
    expect(again.read(kidsModeProvider), isTrue);
    again.dispose();

    kids.disable();
    expect(container.read(kidsModeProvider), isFalse);
    expect(store.getSetting('kids.pin'), isNull);
  });

  test('les étoiles ne se gagnent qu une fois par jour et par action', () {
    final rewards = container.read(kidsRewardsProvider.notifier);
    expect(rewards.storyHeard('noah'), 3);
    expect(rewards.storyHeard('noah'), 0);
    expect(rewards.storyHeard('david'), 3);
    expect(rewards.prayed(), 2);
    expect(rewards.prayed(), 0);
    expect(rewards.verseLearned('noah'), 5);
    expect(rewards.verseLearned('noah'), 1);
    expect(rewards.verseLearned('noah'), 0);

    final s = container.read(kidsRewardsProvider);
    expect(s.stars, 14);
    expect(s.stories, {'noah', 'david'});
    expect(s.verses, {'noah'});
    expect(s.streak(DateTime.now()), 1);
    expect(s.badges(DateTime.now(), 20), {KidsBadge.firstStory, KidsBadge.firstVerse});

    // Sauvegardé.
    final again = ProviderContainer(overrides: [userStoreProvider.overrideWithValue(store)]);
    expect(again.read(kidsRewardsProvider).stars, 14);
    again.dispose();
  });

  test('série de jours : aujourd hui ou hier compte, un trou la casse', () {
    final today = DateTime(2026, 12, 26);
    String d(int back) => kidsDay(today.subtract(Duration(days: back)));
    expect(KidsRewardsState(days: {d(0), d(1), d(2)}).streak(today), 3);
    expect(KidsRewardsState(days: {d(1), d(2)}).streak(today), 2);
    expect(KidsRewardsState(days: {d(0), d(2)}).streak(today), 1);
    expect(const KidsRewardsState().streak(today), 0);
    final week = KidsRewardsState(days: {for (var i = 0; i < 7; i++) d(i)}, stars: 120);
    expect(
      week.badges(today, 20),
      containsAll({KidsBadge.streak3, KidsBadge.streak7, KidsBadge.stars50, KidsBadge.stars100}),
    );
  });

  test('jeu du verset : on cache le mot le plus long, sans la ponctuation', () {
    final words = 'Quand je suis dans la crainte, en toi je me confie.'.split(' ');
    expect(cleanWord(words[hiddenWordIndex(words)]), 'crainte');
    expect(cleanWord('confie.'), 'confie');
    expect(cleanWord("l'Éternel,"), "l'Éternel");
  });
}
