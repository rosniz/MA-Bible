import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'user_store.dart';

/// Ouvert dans `main()` avant le lancement de l'app, puis injecté via
/// `ProviderScope(overrides: [userStoreProvider.overrideWithValue(store)])`.
final userStoreProvider = Provider<UserStore>(
  (ref) => throw StateError('userStoreProvider doit être fourni par ProviderScope'),
);
