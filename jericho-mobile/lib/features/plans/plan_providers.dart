import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/user_store_provider.dart';
import '../bible/bible_providers.dart';
import 'data/reading_plans.dart';

final plansCatalogProvider = FutureProvider<List<ReadingPlan>>((ref) async {
  final bible = await ref.watch(bibleRepositoryProvider.future);
  return buildCatalog(bible.books);
});

/// Progression dans un plan : à son rythme, le jour courant est le premier non lu.
class PlanProgress {
  const PlanProgress({required this.startedOn, this.done = const {}});

  final DateTime startedOn;
  final Set<int> done;

  /// Prochain jour à lire (1-based), ou null si le plan est terminé.
  int? nextDay(int total) {
    for (var d = 1; d <= total; d++) {
      if (!done.contains(d)) return d;
    }
    return null;
  }

  Map<String, Object> toJson() => {'started': startedOn.toIso8601String(), 'done': [...done]..sort()};

  static PlanProgress fromJson(Map<String, dynamic> j) => PlanProgress(
        startedOn: DateTime.tryParse(j['started'] as String? ?? '') ?? DateTime.now(),
        done: {for (final d in (j['done'] as List? ?? const [])) d as int},
      );
}

/// Plans commencés, par identifiant. Gardés sur le téléphone.
final planProgressProvider =
    NotifierProvider<PlanProgressController, Map<String, PlanProgress>>(PlanProgressController.new);

class PlanProgressController extends Notifier<Map<String, PlanProgress>> {
  static const _key = 'plans.progress';

  @override
  Map<String, PlanProgress> build() {
    final raw = ref.read(userStoreProvider).getSetting(_key);
    if (raw == null) return const {};
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return {for (final e in j.entries) e.key: PlanProgress.fromJson(e.value as Map<String, dynamic>)};
    } catch (_) {
      return const {};
    }
  }

  void _save(Map<String, PlanProgress> next) {
    state = next;
    ref.read(userStoreProvider).setSetting(_key, jsonEncode({for (final e in next.entries) e.key: e.value.toJson()}));
  }

  void start(String id) {
    if (state.containsKey(id)) return;
    _save({...state, id: PlanProgress(startedOn: DateTime.now())});
  }

  void stop(String id) => _save({...state}..remove(id));

  void setDone(String id, int day, bool done) {
    final p = state[id];
    if (p == null) return;
    final days = {...p.done};
    done ? days.add(day) : days.remove(day);
    _save({...state, id: PlanProgress(startedOn: p.startedOn, done: days)});
  }
}

/// Le plan en cours le plus récent qui n'est pas terminé (pour l'écran Aujourd'hui).
final currentPlanProvider = Provider<({ReadingPlan plan, int day})?>((ref) {
  final catalog = ref.watch(plansCatalogProvider).value;
  if (catalog == null) return null;
  final progress = ref.watch(planProgressProvider);
  final active = [
    for (final e in progress.entries)
      if (catalog.where((p) => p.id == e.key).firstOrNull case final plan?)
        if (e.value.nextDay(plan.days.length) case final day?) (plan: plan, day: day, started: e.value.startedOn),
  ]..sort((a, b) => b.started.compareTo(a.started));
  return active.isEmpty ? null : (plan: active.first.plan, day: active.first.day);
});
