import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jericho/core/storage/user_store.dart';
import 'package:jericho/core/storage/user_store_provider.dart';
import 'package:jericho/features/bible/bible_providers.dart';

void main() {
  const v1 = (bookId: 6, chapter: 6, verse: 20);
  const v2 = (bookId: 43, chapter: 3, verse: 16);

  test('le schéma est créé et versionné', () {
    final store = UserStore.inMemory();
    expect(store.schemaVersion, 3);
  });

  test('les données survivent à un redémarrage de l\'app', () {
    final store = UserStore.inMemory();
    ProviderContainer make() => ProviderContainer(overrides: [userStoreProvider.overrideWithValue(store)]);

    final first = make();
    first.read(readerPositionProvider.notifier).open(6, 6);
    first.read(readerTextScaleProvider.notifier).cycle();
    first.read(highlightsProvider.notifier).set([v1, v2], HighlightColor.rose);
    first.read(notesProvider.notifier).set(v1, '  Les murailles tombent.  ');
    first.read(favoritesProvider.notifier).toggle([v2]);
    first.dispose();

    // Nouveau conteneur = nouvelle ouverture de l'app, même base.
    final second = make();
    addTearDown(second.dispose);
    expect(second.read(readerPositionProvider), (bookId: 6, chapter: 6));
    expect(second.read(readerTextScaleProvider), 1.15);
    expect(second.read(highlightsProvider), {v1: HighlightColor.rose, v2: HighlightColor.rose});
    expect(second.read(notesProvider)[v1], 'Les murailles tombent.');
    expect(second.read(favoritesProvider), {v2});

    // Suppressions
    second.read(highlightsProvider.notifier).set([v1], null);
    second.read(notesProvider.notifier).set(v1, '   ');
    second.read(favoritesProvider.notifier).toggle([v2]);
    expect(store.highlights().keys, [v2]);
    expect(store.notes(), isEmpty);
    expect(store.favorites(), isEmpty);
  });

  test('favoris : une sélection mixte est ajoutée en entier', () {
    final store = UserStore.inMemory();
    final c = ProviderContainer(overrides: [userStoreProvider.overrideWithValue(store)]);
    addTearDown(c.dispose);
    c.read(favoritesProvider.notifier).toggle([v1]);
    c.read(favoritesProvider.notifier).toggle([v1, v2]); // v2 manquant → tout ajouter
    expect(c.read(favoritesProvider), {v1, v2});
  });

  test('changement de traduction : surlignages, notes et favoris suivent les nouveaux numéros', () {
    final store = UserStore.inMemory();
    const old46 = (bookId: 19, chapter: 46, verse: 1), new46 = (bookId: 19, chapter: 46, verse: 2);
    const old23 = (bookId: 19, chapter: 23, verse: 1); // inchangé
    store.setHighlights([old46, old23], 'gold');
    store.setNote(old46, 'Mon refuge');
    store.setFavorite(old46, true);
    store.remapVerses({old46: new46});
    expect(store.highlights(), {new46: 'gold', old23: 'gold'});
    expect(store.notes(), {new46: 'Mon refuge'});
    expect(store.favorites(), {new46});
  });

  test('les changements sont notés pour le compte, puis oubliés une fois envoyés', () {
    final store = UserStore.inMemory();
    store.setHighlights([v1], 'gold');
    store.setNote(v2, 'Dieu a tant aimé');
    store.setFavorite(v2, true);
    store.setFavorite(v2, false);
    final pending = {for (final c in store.pendingChanges()) (c.kind, c.ref): c.value};
    expect(pending, {('highlight', v1): 'gold', ('note', v2): 'Dieu a tant aimé', ('favorite', v2): null});

    store.clearSent(store.pendingChanges());
    expect(store.pendingChanges(), isEmpty);
    expect(store.allAnnotations().map((c) => c.kind).toSet(), {'highlight', 'note'});
  });

  test('les changements du compte s\'appliquent sans repartir, sauf si le téléphone est plus récent', () {
    final store = UserStore.inMemory();
    store.applyRemote([
      (kind: 'highlight', ref: v1, value: 'blue', changedAt: 10),
      (kind: 'favorite', ref: v1, value: '', changedAt: 10),
      (kind: 'note', ref: v2, value: 'du compte', changedAt: 10),
    ]);
    expect(store.highlights(), {v1: 'blue'});
    expect(store.favorites(), {v1});
    expect(store.notes(), {v2: 'du compte'});
    expect(store.pendingChanges(), isEmpty);

    store.setNote(v2, 'écrit sur le téléphone'); // plus récent, pas encore envoyé
    store.applyRemote([
      (kind: 'note', ref: v2, value: 'ancien', changedAt: 20),
      (kind: 'favorite', ref: v1, value: null, changedAt: 20),
    ]);
    expect(store.notes(), {v2: 'écrit sur le téléphone'});
    expect(store.favorites(), isEmpty);
  });

  test('chapitres lus : gardés, envoyés au compte au verset 1, et reçus d\'un autre appareil', () {
    final store = UserStore.inMemory();
    store.setChapterRead((bookId: 43, chapter: 3), true);
    expect(store.readChapters(), {(bookId: 43, chapter: 3)});
    final pending = store.pendingChanges().single;
    expect((pending.kind, pending.ref.verse, pending.value), ('read', 1, ''));

    store.applyRemote([
      (kind: 'read', ref: (bookId: 1, chapter: 1, verse: 1), value: '', changedAt: 5),
    ]);
    expect(store.readChapters(), {(bookId: 43, chapter: 3), (bookId: 1, chapter: 1)});
    expect(store.allAnnotations().where((c) => c.kind == 'read').length, 2);

    store.setChapterRead((bookId: 43, chapter: 3), false);
    expect(store.readChapters(), {(bookId: 1, chapter: 1)});
  });
}
