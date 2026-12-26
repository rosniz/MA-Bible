import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/language.dart';
import '../../core/storage/user_store_provider.dart';
import 'data/bible_models.dart';
import '../sync/annotation_sync.dart';
import 'data/bible_repository.dart';

final bibleRepositoryProvider = FutureProvider<BibleRepository>((ref) async {
  final repo = await BibleRepository.open(ref.watch(appLocaleProvider).languageCode);
  // Changement de Bible (APEE -> Segond, ou changement de langue) : surlignages, notes et
  // favoris suivent la numérotation de la nouvelle traduction.
  final store = ref.read(userStoreProvider);
  const key = 'bible.translation';
  final previous = store.getSetting(key) ?? 'APEE';
  if (previous != repo.translation) {
    store.remapVerses(repo.mapFrom(previous));
    store.setSetting(key, repo.translation);
  }
  return repo;
});

final chapterVersesProvider = FutureProvider.family<List<Verse>, ChapterRef>((ref, c) async {
  final repo = await ref.watch(bibleRepositoryProvider.future);
  return repo.chapter(c.bookId, c.chapter);
});

final searchResultsProvider = FutureProvider.family<List<Verse>, String>((ref, query) async {
  final repo = await ref.watch(bibleRepositoryProvider.future);
  return repo.search(query);
});

/// Livre et chapitre ouverts dans le lecteur (mémorisés entre deux ouvertures).
final readerPositionProvider = NotifierProvider<ReaderPosition, ChapterRef>(ReaderPosition.new);

class ReaderPosition extends Notifier<ChapterRef> {
  static const _key = 'reader.position';

  @override
  ChapterRef build() {
    final saved = ref.read(userStoreProvider).getSetting(_key)?.split(':');
    final book = int.tryParse(saved?.first ?? '');
    final chapter = int.tryParse(saved?.last ?? '');
    if (book == null || chapter == null || book < 1 || book > 66 || chapter < 1) return (bookId: 1, chapter: 1);
    return (bookId: book, chapter: chapter);
  }

  void _go(ChapterRef value) {
    state = value;
    ref.read(userStoreProvider).setSetting(_key, '${value.bookId}:${value.chapter}');
  }

  void open(int bookId, int chapter) => _go((bookId: bookId, chapter: chapter));

  /// Passe au chapitre suivant, en enchaînant sur le livre suivant si besoin.
  void next(List<Book> books) {
    final book = books[state.bookId - 1];
    if (state.chapter < book.chapterCount) {
      _go((bookId: state.bookId, chapter: state.chapter + 1));
    } else if (state.bookId < books.length) {
      _go((bookId: state.bookId + 1, chapter: 1));
    }
  }

  void previous(List<Book> books) {
    if (state.chapter > 1) {
      _go((bookId: state.bookId, chapter: state.chapter - 1));
    } else if (state.bookId > 1) {
      final prev = books[state.bookId - 2];
      _go((bookId: prev.id, chapter: prev.chapterCount));
    }
  }
}

/// Taille du texte biblique (facteur appliqué à la taille de base).
final readerTextScaleProvider = NotifierProvider<ReaderTextScale, double>(ReaderTextScale.new);

class ReaderTextScale extends Notifier<double> {
  static const steps = [0.85, 1.0, 1.15, 1.3, 1.5];

  static const _key = 'reader.textScale';

  @override
  double build() {
    final saved = double.tryParse(ref.read(userStoreProvider).getSetting(_key) ?? '');
    return steps.contains(saved) ? saved! : 1.0;
  }

  void cycle() {
    state = steps[(steps.indexOf(state) + 1) % steps.length];
    ref.read(userStoreProvider).setSetting(_key, '$state');
  }

  void set(double scale) {
    if (!steps.contains(scale)) return;
    state = scale;
    ref.read(userStoreProvider).setSetting(_key, '$state');
  }
}

enum HighlightColor { gold, blue, rose, green }

/// Surlignages de l'utilisateur, enregistrés sur le téléphone.
// Chaque changement part aussi vers le compte (annotation_sync.dart).
final highlightsProvider = NotifierProvider<Highlights, Map<VerseRef, HighlightColor>>(Highlights.new);

class Highlights extends Notifier<Map<VerseRef, HighlightColor>> {
  @override
  Map<VerseRef, HighlightColor> build() => {
    for (final e in ref.read(userStoreProvider).highlights().entries)
      e.key: ?HighlightColor.values.asNameMap()[e.value],
  };

  void set(Iterable<VerseRef> refs, HighlightColor? color) {
    final list = refs.toList();
    ref.read(userStoreProvider).setHighlights(list, color?.name);
    final next = Map.of(state);
    for (final r in list) {
      color == null ? next.remove(r) : next[r] = color;
    }
    state = next;
    ref.read(annotationSyncProvider.notifier).schedule();
  }
}

/// Notes personnelles attachées à un verset.
final notesProvider = NotifierProvider<Notes, Map<VerseRef, String>>(Notes.new);

class Notes extends Notifier<Map<VerseRef, String>> {
  @override
  Map<VerseRef, String> build() => ref.read(userStoreProvider).notes();

  void set(VerseRef verse, String? body) {
    ref.read(userStoreProvider).setNote(verse, body);
    final next = Map.of(state);
    final text = body?.trim() ?? '';
    text.isEmpty ? next.remove(verse) : next[verse] = text;
    state = next;
    ref.read(annotationSyncProvider.notifier).schedule();
  }
}

/// Versets favoris.
final favoritesProvider = NotifierProvider<Favorites, Set<VerseRef>>(Favorites.new);

class Favorites extends Notifier<Set<VerseRef>> {
  @override
  Set<VerseRef> build() => ref.read(userStoreProvider).favorites();

  /// Si tous les versets sont déjà favoris, les retire ; sinon les ajoute.
  void toggle(Iterable<VerseRef> verses) {
    final list = verses.toList();
    final add = !list.every(state.contains);
    final store = ref.read(userStoreProvider);
    for (final v in list) {
      store.setFavorite(v, add);
    }
    state = add ? {...state, ...list} : state.difference(list.toSet());
    ref.read(annotationSyncProvider.notifier).schedule();
  }
}

/// Chapitres lus : marqués en arrivant au bout d'un chapitre, à la fin de la lecture
/// à voix haute, ou à la main. Partagés avec le compte comme les favoris.
final readChaptersProvider = NotifierProvider<ReadChapters, Set<ChapterRef>>(ReadChapters.new);

class ReadChapters extends Notifier<Set<ChapterRef>> {
  @override
  Set<ChapterRef> build() => ref.read(userStoreProvider).readChapters();

  void set(ChapterRef c, bool read) {
    if (state.contains(c) == read) return;
    ref.read(userStoreProvider).setChapterRead(c, read);
    state = read ? {...state, c} : ({...state}..remove(c));
    ref.read(annotationSyncProvider.notifier).schedule();
  }

  void toggle(ChapterRef c) => set(c, !state.contains(c));
}
