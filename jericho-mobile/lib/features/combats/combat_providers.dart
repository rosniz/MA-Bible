import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/user_store_provider.dart';
import '../auth/auth_controller.dart';
import 'data/combat_models.dart';
import 'data/combat_repository.dart';

/// Dépôt des combats de l'utilisateur connecté (null sans compte).
final combatRepositoryProvider = Provider<CombatRepository?>((ref) {
  final user = ref.watch(authControllerProvider);
  if (user == null) return null;
  return CombatRepository(ref.watch(apiClientProvider), ref.watch(userStoreProvider), user.id);
});

/// Vrai quand une erreur vient du réseau (pas de réponse du serveur).
bool isNetworkError(Object e) => e is DioException && e.response == null;

/// Les combats, avec repli sur la copie locale quand le réseau manque.
final combatsProvider = AsyncNotifierProvider<CombatsController, List<Combat>>(CombatsController.new);

/// Vrai quand la liste affichée vient de la copie locale.
final combatsOfflineProvider = NotifierProvider<OfflineFlag, bool>(OfflineFlag.new);

class OfflineFlag extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

class CombatsController extends AsyncNotifier<List<Combat>> {
  CombatRepository? get _repo => ref.read(combatRepositoryProvider);

  @override
  Future<List<Combat>> build() async {
    final repo = ref.watch(combatRepositoryProvider);
    if (repo == null) return const [];
    try {
      final list = await repo.combats();
      ref.read(combatsOfflineProvider.notifier).set(false);
      return list;
    } catch (e) {
      final cached = repo.cachedCombats();
      if (cached != null && isNetworkError(e)) {
        ref.read(combatsOfflineProvider.notifier).set(true);
        return cached;
      }
      rethrow;
    }
  }

  /// Recharge sans effacer l'affichage courant.
  Future<void> refresh() async {
    final repo = _repo;
    if (repo == null) return;
    try {
      state = AsyncData(await repo.combats());
      ref.read(combatsOfflineProvider.notifier).set(false);
    } catch (e) {
      // Sans réseau, on montre la copie locale (étapes cochées hors ligne comprises).
      final cached = repo.cachedCombats();
      if (cached != null && isNetworkError(e)) state = AsyncData(cached);
    }
  }

  Future<Combat> create({
    required CombatCategory category,
    required String title,
    required String intention,
    required int durationDays,
    required String profile,
    required String language,
  }) async {
    final combat = await _repo!.create(
      category: category,
      title: title,
      intention: intention,
      durationDays: durationDays,
      profile: profile,
      language: language,
    );
    state = AsyncData([combat, ...?state.value]);
    return combat;
  }

  Future<void> victory(int id, String testimony) async => _replace(await _repo!.victory(id, testimony));

  Future<void> abandon(int id) async => _replace(await _repo!.abandon(id));

  void _replace(Combat combat) {
    state = AsyncData([for (final c in state.value ?? const <Combat>[]) c.id == combat.id ? combat : c]);
  }
}

final combatProvider = Provider.family<Combat?, int>((ref, id) {
  final list = ref.watch(combatsProvider).value ?? const [];
  for (final c in list) {
    if (c.id == id) return c;
  }
  return null;
});

/// Le combat en cours mis en avant sur l'accueil (le plus récent).
final currentCombatProvider = Provider<Combat?>((ref) {
  final list = ref.watch(combatsProvider).value ?? const [];
  for (final c in list) {
    if (c.isActive) return c;
  }
  return null;
});

typedef DayKey = ({int combatId, int day});

/// Contenu d'un jour. La copie locale s'affiche aussitôt si elle existe.
final combatDayProvider = AsyncNotifierProvider.family<CombatDayController, CombatDay, DayKey>(CombatDayController.new);

class CombatDayController extends AsyncNotifier<CombatDay> {
  CombatDayController(this.key);

  final DayKey key;

  CombatRepository get _repo => ref.read(combatRepositoryProvider)!;

  @override
  Future<CombatDay> build() async {
    final repo = ref.watch(combatRepositoryProvider);
    if (repo == null) throw StateError('signed out');
    final cached = repo.cachedDay(key.combatId, key.day);
    if (cached != null) {
      // Affichage immédiat, puis mise à jour discrète des étapes.
      Future.microtask(() async {
        try {
          state = AsyncData(await repo.day(key.combatId, key.day));
        } catch (_) {}
      });
      return cached;
    }
    return repo.day(key.combatId, key.day);
  }

  /// Coche une étape. Renvoie vrai si le jour vient d'être accompli.
  Future<bool> setStep(DayStep step, bool done) async {
    final before = state.value;
    final updated = await _repo.setStep(key.combatId, key.day, step, done);
    state = AsyncData(updated);
    final justCompleted = updated.completed && !(before?.completed ?? false);
    if (updated.completed != (before?.completed ?? false)) {
      ref.read(combatsProvider.notifier).refresh();
    }
    return justCompleted;
  }
}

final journalProvider = AsyncNotifierProvider.family<JournalController, List<JournalEntry>, int>(JournalController.new);

class JournalController extends AsyncNotifier<List<JournalEntry>> {
  JournalController(this.combatId);

  final int combatId;

  CombatRepository get _repo => ref.read(combatRepositoryProvider)!;

  @override
  Future<List<JournalEntry>> build() {
    final repo = ref.watch(combatRepositoryProvider);
    if (repo == null) return Future.value(const []);
    return repo.journal(combatId);
  }

  Future<void> add(JournalKind kind, String text, {int? day}) async {
    final entry = await _repo.addJournal(combatId, kind: kind, text: text, day: day);
    state = AsyncData([entry, ...?state.value]);
  }

  Future<void> remove(int entryId) async {
    await _repo.deleteJournal(combatId, entryId);
    state = AsyncData([
      for (final e in state.value ?? const <JournalEntry>[])
        if (e.id != entryId) e,
    ]);
  }
}
