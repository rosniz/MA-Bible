import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/bible_models.dart';
import 'data/bible_repository.dart';

final bibleRepositoryProvider = FutureProvider<BibleRepository>((ref) => BibleRepository.open());

final chapterVersesProvider = FutureProvider.family<List<Verse>, ChapterRef>((ref, c) async {
  final repo = await ref.watch(bibleRepositoryProvider.future);
  return repo.chapter(c.bookId, c.chapter);
});

final searchResultsProvider = FutureProvider.family<List<Verse>, String>((ref, query) async {
  final repo = await ref.watch(bibleRepositoryProvider.future);
  return repo.search(query);
});

/// Livre et chapitre ouverts dans le lecteur.
// TODO(persistance) : sauvegarder la position dans la base utilisateur locale.
final readerPositionProvider = NotifierProvider<ReaderPosition, ChapterRef>(ReaderPosition.new);

class ReaderPosition extends Notifier<ChapterRef> {
  @override
  ChapterRef build() => (bookId: 1, chapter: 1);

  void open(int bookId, int chapter) => state = (bookId: bookId, chapter: chapter);

  /// Passe au chapitre suivant, en enchaînant sur le livre suivant si besoin.
  void next(List<Book> books) {
    final book = books[state.bookId - 1];
    if (state.chapter < book.chapterCount) {
      state = (bookId: state.bookId, chapter: state.chapter + 1);
    } else if (state.bookId < books.length) {
      state = (bookId: state.bookId + 1, chapter: 1);
    }
  }

  void previous(List<Book> books) {
    if (state.chapter > 1) {
      state = (bookId: state.bookId, chapter: state.chapter - 1);
    } else if (state.bookId > 1) {
      final prev = books[state.bookId - 2];
      state = (bookId: prev.id, chapter: prev.chapterCount);
    }
  }
}

/// Taille du texte biblique (facteur appliqué à la taille de base).
final readerTextScaleProvider = NotifierProvider<ReaderTextScale, double>(ReaderTextScale.new);

class ReaderTextScale extends Notifier<double> {
  static const steps = [0.85, 1.0, 1.15, 1.3, 1.5];

  @override
  double build() => 1.0;

  void cycle() => state = steps[(steps.indexOf(state) + 1) % steps.length];
}

enum HighlightColor { gold, blue, rose, green }

/// Surlignages de l'utilisateur.
// TODO(persistance) : base utilisateur locale + synchronisation avec l'API.
final highlightsProvider = NotifierProvider<Highlights, Map<VerseRef, HighlightColor>>(Highlights.new);

class Highlights extends Notifier<Map<VerseRef, HighlightColor>> {
  @override
  Map<VerseRef, HighlightColor> build() => const {};

  void set(Iterable<VerseRef> refs, HighlightColor? color) {
    final next = Map.of(state);
    for (final r in refs) {
      color == null ? next.remove(r) : next[r] = color;
    }
    state = next;
  }
}
