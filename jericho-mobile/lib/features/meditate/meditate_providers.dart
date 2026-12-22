import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_controller.dart';
import 'data/meditation.dart';

final meditationRepositoryProvider = Provider<MeditationRepository?>((ref) {
  if (ref.watch(authControllerProvider) == null) return null;
  return MeditationRepository(ref.watch(apiClientProvider));
});

/// Les méditations récentes (vide sans compte).
final meditationsProvider = FutureProvider<List<MeditationSummary>>((ref) async {
  final repo = ref.watch(meditationRepositoryProvider);
  if (repo == null) return const [];
  return repo.list();
});
