import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jericho/core/storage/user_store.dart';
import 'package:jericho/core/storage/user_store_provider.dart';
import 'package:jericho/features/bible/bible_providers.dart';
import 'package:jericho/features/bible/data/bible_models.dart';

const _books = [
  Book(id: 1, nameFr: 'Genèse', nameEn: 'Genesis', isNewTestament: false, chapterCount: 50),
  Book(id: 2, nameFr: 'Exode', nameEn: 'Exodus', isNewTestament: false, chapterCount: 40),
];

void main() {
  test('la navigation enchaîne les chapitres et les livres', () {
    final container = ProviderContainer(overrides: [userStoreProvider.overrideWithValue(UserStore.inMemory())]);
    addTearDown(container.dispose);
    final pos = container.read(readerPositionProvider.notifier);

    expect(container.read(readerPositionProvider), (bookId: 1, chapter: 1));
    pos.previous(_books); // déjà au début : ne bouge pas
    expect(container.read(readerPositionProvider), (bookId: 1, chapter: 1));

    pos.open(1, 50);
    pos.next(_books); // dernier chapitre de Genèse → Exode 1
    expect(container.read(readerPositionProvider), (bookId: 2, chapter: 1));
    pos.previous(_books); // retour à Genèse 50
    expect(container.read(readerPositionProvider), (bookId: 1, chapter: 50));

    pos.open(2, 40);
    pos.next(_books); // fin de la Bible : ne bouge pas
    expect(container.read(readerPositionProvider), (bookId: 2, chapter: 40));
  });

  test('le surlignage s\'ajoute et se retire', () {
    final container = ProviderContainer(overrides: [userStoreProvider.overrideWithValue(UserStore.inMemory())]);
    addTearDown(container.dispose);
    final h = container.read(highlightsProvider.notifier);
    const v = (bookId: 6, chapter: 6, verse: 20);

    h.set([v], HighlightColor.gold);
    expect(container.read(highlightsProvider)[v], HighlightColor.gold);
    h.set([v], null);
    expect(container.read(highlightsProvider).containsKey(v), isFalse);
  });
}
