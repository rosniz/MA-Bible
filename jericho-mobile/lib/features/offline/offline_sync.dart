import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/language.dart';
import '../../core/storage/user_store_provider.dart';
import '../auth/auth_controller.dart';
import '../combats/combat_providers.dart';
import '../devotions/devotion_models.dart';
import '../devotions/devotion_repository.dart';
import '../devotions/devotion_settings.dart';
import '../prayer/prayer_audio.dart';

/// Quand télécharger à l'avance la prière lue du jour (quelques Mo).
enum OfflineDownload { wifi, always, never }

final offlineDownloadProvider = NotifierProvider<OfflineDownloadSetting, OfflineDownload>(OfflineDownloadSetting.new);

class OfflineDownloadSetting extends Notifier<OfflineDownload> {
  static const _key = 'offline.download';

  @override
  OfflineDownload build() =>
      OfflineDownload.values.asNameMap()[ref.read(userStoreProvider).getSetting(_key)] ?? OfflineDownload.wifi;

  void set(OfflineDownload value) {
    ref.read(userStoreProvider).setSetting(_key, value.name);
    state = value;
    if (value != OfflineDownload.never) ref.read(offlineSyncProvider.notifier).schedule(force: true);
  }
}

/// Place occupée par les prières enregistrées (en octets).
final offlineStorageProvider = FutureProvider<int>((ref) async {
  final audio = ref.watch(prayerAudioRepositoryProvider);
  final devotions = await ref.watch(devotionRepositoryProvider).totalBytes();
  return devotions + (audio == null ? 0 : await audio.totalBytes());
});

final offlineSyncProvider = NotifierProvider<OfflineSync, DateTime?>(OfflineSync.new);

/// Garde l'app utilisable sans réseau :
/// - envoie les étapes cochées hors ligne dès que la connexion revient ;
/// - prépare le jour en cours de chaque combat (texte, et prière lue selon le réglage),
///   pour qu'il s'ouvre même s'il n'a jamais été consulté avec du réseau.
///
/// L'état est l'heure de la dernière préparation réussie.
class OfflineSync extends Notifier<DateTime?> {
  static const _minInterval = Duration(minutes: 30);

  final _connectivity = Connectivity();
  Timer? _debounce;
  bool _running = false;
  DateTime? _lastPrefetch;

  @override
  DateTime? build() {
    ref.listen(authControllerProvider, (_, user) {
      if (user != null) schedule(force: true);
    });
    schedule(force: true);
    final lifecycle = AppLifecycleListener(onResume: schedule);
    final sub = _connectivity.onConnectivityChanged.listen((r) {
      if (_online(r)) schedule(force: true);
    });
    ref.onDispose(() {
      _debounce?.cancel();
      lifecycle.dispose();
      sub.cancel();
    });
    return null;
  }

  static bool _online(List<ConnectivityResult> r) => r.any((c) => c != ConnectivityResult.none);

  /// [force] : préparer même si la dernière préparation est récente (réseau revenu, compte ouvert).
  void schedule({bool force = false}) {
    if (force) _lastPrefetch = null;
    _debounce?.cancel();
    _debounce = Timer(const Duration(seconds: 3), _run);
  }

  Future<void> _run() async {
    if (_running) return;
    _running = true;
    try {
      final net = await _connectivity.checkConnectivity();
      if (!_online(net)) return;
      await _prefetchDevotions(net);
      final repo = ref.read(combatRepositoryProvider);
      if (repo == null) return;

      if (repo.hasPendingSteps) {
        final sent = await repo.flushPendingSteps();
        if (sent.isNotEmpty) {
          ref.invalidate(combatDayProvider);
          await ref.read(combatsProvider.notifier).refresh();
        }
      }

      final last = _lastPrefetch;
      if (last != null && DateTime.now().difference(last) < _minInterval) return;
      final combats = await repo.combats();
      _lastPrefetch = DateTime.now();

      final mode = ref.read(offlineDownloadProvider);
      final wifi = net.contains(ConnectivityResult.wifi) || net.contains(ConnectivityResult.ethernet);
      final withAudio = mode == OfflineDownload.always || (mode == OfflineDownload.wifi && wifi);
      final audio = ref.read(prayerAudioRepositoryProvider);
      final voice = ref.read(prayerVoiceProvider);

      for (final c in combats.where((c) => c.isActive && c.currentDay <= c.durationDays)) {
        // Le serveur prépare le jour au premier accès : on le fait maintenant, réseau présent.
        if (repo.cachedDay(c.id, c.currentDay) == null) await repo.day(c.id, c.currentDay);
        if (withAudio && audio != null && await audio.cached(c.id, c.currentDay, voice) == null) {
          await audio.fetch(c.id, c.currentDay, voice);
        }
      }
      ref.invalidate(offlineStorageProvider);
      state = DateTime.now();
    } catch (e) {
      // Réseau perdu en route ou serveur indisponible : on réessaiera au prochain réveil.
      debugPrint('offline sync: $e');
    } finally {
      _running = false;
    }
  }

  DateTime? _lastDevotions;

  bool _withAudio(List<ConnectivityResult> net) {
    final mode = ref.read(offlineDownloadProvider);
    final wifi = net.contains(ConnectivityResult.wifi) || net.contains(ConnectivityResult.ethernet);
    return mode == OfflineDownload.always || (mode == OfflineDownload.wifi && wifi);
  }

  /// Prépare les rendez-vous du jour (et celui du lendemain matin, le soir), avec ou sans compte.
  Future<void> _prefetchDevotions(List<ConnectivityResult> net) async {
    final last = _lastDevotions;
    if (last != null && DateTime.now().difference(last) < _minInterval) return;
    _lastDevotions = DateTime.now();
    try {
      final repo = ref.read(devotionRepositoryProvider);
      final now = DateTime.now();
      final lang = ref.read(appLocaleProvider).languageCode == 'en' ? 'en' : 'fr';
      final length = ref.read(devotionLengthProvider);
      final voice = ref.read(prayerVoiceProvider);
      final withAudio = _withAudio(net);
      await repo.prune(now);
      final wanted = [
        (now, DevotionSlot.morning),
        (now, DevotionSlot.evening),
        if (now.hour >= 18) (now.add(const Duration(days: 1)), DevotionSlot.morning),
      ];
      for (final (day, slot) in wanted) {
        if (day == now && slot == DevotionSlot.morning && now.hour >= 15) continue; // matin passé
        final d = await repo.fetch(day, slot, lang, length);
        if (withAudio && !d.isFallback && await repo.cachedAudio(day, slot, lang, length, voice) == null) {
          await repo.audio(day, slot, lang, length, voice);
        }
      }
    } catch (e) {
      debugPrint('offline devotions: $e');
    }
  }

  /// Supprime les prières enregistrées, sauf celles du jour en cours des combats actifs.
  Future<void> freeSpace() async {
    final audio = ref.read(prayerAudioRepositoryProvider);
    if (audio == null) return;
    final combats = ref.read(combatsProvider).value ?? const [];
    await audio.clear(keep: {for (final c in combats.where((c) => c.isActive)) (c.id, c.currentDay)});
    ref.invalidate(offlineStorageProvider);
  }
}
