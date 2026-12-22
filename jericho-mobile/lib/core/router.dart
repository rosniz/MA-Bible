import 'package:go_router/go_router.dart';

import '../features/bible/presentation/bible_screen.dart';
import '../features/bible/presentation/search_screen.dart';
import '../features/placeholder/coming_soon_screen.dart';
import '../features/today/today_screen.dart';
import 'widgets/nav_shell.dart';

GoRouter buildRouter() => GoRouter(
      initialLocation: '/today',
      routes: [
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
              GoRoute(path: '/me', builder: (_, _) => const ComingSoonScreen(section: Section.me)),
            ]),
          ],
        ),
        // Plein écran, au-dessus de la barre d'onglets.
        GoRoute(path: '/bible/search', builder: (_, _) => const BibleSearchScreen()),
      ],
    );
