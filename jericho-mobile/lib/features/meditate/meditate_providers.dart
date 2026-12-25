import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/user_store_provider.dart';

import '../auth/auth_controller.dart';
import 'data/meditation.dart';

final meditationRepositoryProvider = Provider<MeditationRepository?>((ref) {
  final user = ref.watch(authControllerProvider);
  if (user == null) return null;
  return MeditationRepository(ref.watch(apiClientProvider), ref.watch(userStoreProvider), user.id);
});

/// Identifiant anonyme du téléphone, créé une fois (compte les méditations gratuites).
final deviceIdProvider = Provider<String>((ref) {
  final store = ref.read(userStoreProvider);
  const key = 'device.id';
  final existing = store.getSetting(key);
  if (existing != null) return existing;
  final rnd = Random.secure();
  final id = List.generate(32, (_) => rnd.nextInt(16).toRadixString(16)).join();
  store.setSetting(key, id);
  return id;
});

/// Méditation sans compte.
final guestMeditationProvider = Provider<GuestMeditation>(
  (ref) => GuestMeditation(ref.watch(apiClientProvider), ref.watch(deviceIdProvider)),
);

/// Les méditations récentes (vide sans compte).
final meditationsProvider = FutureProvider<List<MeditationSummary>>((ref) async {
  final repo = ref.watch(meditationRepositoryProvider);
  if (repo == null) return const [];
  return repo.list();
});
