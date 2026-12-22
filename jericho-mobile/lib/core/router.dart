import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/bible/presentation/bible_screen.dart';
import '../features/bible/presentation/search_screen.dart';
import '../features/me/me_screen.dart';
import '../features/onboarding/onboarding_screens.dart';
import '../features/onboarding/onboarding_state.dart';
import '../features/placeholder/coming_soon_screen.dart';
import '../features/today/today_screen.dart';
import 'widgets/nav_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/today',
    // Premier lancement : on passe par l'accueil tant qu'il n'est pas terminé.
    redirect: (context, state) {
      final done = ref.read(onboardingDoneProvider);
      final inWelcome = state.matchedLocation.startsWith('/welcome');
      if (!done && !inWelcome) return '/welcome';
      return null;
    },
    routes: [
      GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
      GoRoute(
        path: '/welcome/profile',
        builder: (_, state) => ProfileStepScreen(editMode: state.uri.queryParameters['edit'] == '1'),
      ),
      GoRoute(
        path: '/welcome/account',
        builder: (_, state) => AccountStepScreen(loginMode: state.uri.queryParameters['mode'] == 'login'),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => NavShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/today', builder: (_, _) => const TodayScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/bible', builder: (_, _) => const BibleScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/meditate', builder: (_, _) => const ComingSoonScreen(section: Section.meditate)),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/combats', builder: (_, _) => const ComingSoonScreen(section: Section.combats)),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/me', builder: (_, _) => const MeScreen()),
          ]),
        ],
      ),
      // Plein écran, au-dessus de la barre d'onglets.
      GoRoute(path: '/bible/search', builder: (_, _) => const BibleSearchScreen()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
