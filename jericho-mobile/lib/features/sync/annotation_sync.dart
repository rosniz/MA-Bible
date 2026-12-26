import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/user_store.dart';
import '../../core/storage/user_store_provider.dart';
import '../auth/auth_controller.dart';
import '../bible/bible_providers.dart';
import '../bible/data/bible_repository.dart';

/// Garde surlignages, notes et favoris en commun entre les appareils du compte.
///
/// Le téléphone reste la source de travail (tout marche hors ligne) ; on envoie
/// ce qui a changé et on reçoit ce qui a changé ailleurs. Sur le serveur, les
/// versets sont numérotés comme dans la Segond 1910.
final annotationSyncProvider = NotifierProvider<AnnotationSync, bool>(AnnotationSync.new);

class AnnotationSync extends Notifier<bool> {
  Timer? _debounce;
  bool _running = false;
  bool _again = false;

  /// Vrai pendant une synchronisation.
  @override
  bool build() {
    ref.onDispose(() => _debounce?.cancel());
    // À la connexion (et au démarrage si déjà connecté), on synchronise.
    ref.listen(authControllerProvider, (before, after) {
      if (after != null && before?.id != after.id) schedule(const Duration(milliseconds: 300));
    }, fireImmediately: true);
    return false;
  }

  /// Synchronise bientôt : les changements rapprochés partent ensemble.
  void schedule([Duration delay = const Duration(seconds: 4)]) {
    if (ref.read(authControllerProvider) == null) return;
    _debounce?.cancel();
    _debounce = Timer(delay, () => unawaited(sync()));
  }

  String _cursorKey(int userId) => 'sync.annotations.cursor.$userId';

  Future<void> sync() async {
    final user = ref.read(authControllerProvider);
    if (user == null) return;
    if (_running) {
      _again = true;
      return;
    }
    _running = true;
    state = true;
    try {
      final store = ref.read(userStoreProvider);
      final bible = await ref.read(bibleRepositoryProvider.future);
      final cursor = store.getSetting(_cursorKey(user.id));
      // Première fois pour ce compte : on envoie tout ce que le téléphone contient.
      final changes = cursor == null ? [...store.allAnnotations(), ...store.pendingChanges()] : store.pendingChanges();
      final res = await ref
          .read(apiClientProvider)
          .post<Map<String, dynamic>>(
            '/bible/annotations/sync/',
            data: {
              'since': cursor,
              'changes': [for (final c in changes) _toJson(c, bible)],
            },
          );
      final data = res.data!;
      store.clearSent(changes);
      store.applyRemote([for (final i in (data['items'] as List).cast<Map<String, dynamic>>()) _fromJson(i, bible)]);
      store.setSetting(_cursorKey(user.id), data['cursor'] as String);
      ref
        ..invalidate(highlightsProvider)
        ..invalidate(notesProvider)
        ..invalidate(favoritesProvider)
        ..invalidate(readChaptersProvider);
    } on DioException {
      // Hors ligne ou serveur indisponible : les changements attendent la prochaine fois.
    } finally {
      _running = false;
      state = false;
      if (_again) {
        _again = false;
        schedule(const Duration(seconds: 1));
      }
    }
  }

  static Map<String, dynamic> _toJson(AnnotationChange c, BibleRepository bible) {
    final r = bible.toLsg(c.ref);
    return {
      'kind': c.kind,
      'book_id': r.bookId,
      'chapter': r.chapter,
      'verse': r.verse,
      'value': c.value ?? '',
      'deleted': c.value == null,
      'changed_at': c.changedAt,
    };
  }

  static AnnotationChange _fromJson(Map<String, dynamic> j, BibleRepository bible) => (
    kind: j['kind'] as String,
    ref: bible.fromLsg((bookId: j['book_id'] as int, chapter: j['chapter'] as int, verse: j['verse'] as int)),
    value: (j['deleted'] as bool) ? null : j['value'] as String,
    changedAt: j['changed_at'] as int,
  );
}
