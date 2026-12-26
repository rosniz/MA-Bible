import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/bible/presentation/bible_home_screen.dart';
import '../features/bible/presentation/bible_screen.dart';
import '../features/bible/presentation/search_screen.dart';
import '../features/combats/presentation/combat_day_screen.dart';
import '../features/combats/presentation/combat_screen.dart';
import '../features/combats/presentation/combats_screen.dart';
import '../features/combats/data/combat_models.dart';
import '../features/combats/presentation/new_combat_screen.dart';
import '../features/devotions/devotion_models.dart';
import '../features/devotions/presentation/devotion_session_screen.dart';
import '../features/devotions/presentation/devotions_screen.dart';
import '../features/devotions/presentation/my_songs_screen.dart';
import '../features/support/support_screen.dart';
import '../features/devotions/presentation/worship_screen.dart';
import '../features/kids/kids_data.dart';
import '../features/kids/presentation/kids_badges_screen.dart';
import '../features/kids/presentation/kids_story_screen.dart';
import '../features/kids/presentation/kids_verse_game_screen.dart';
import '../features/me/me_screen.dart';
import '../features/meditate/data/meditation.dart';
import '../features/meditate/presentation/meditate_screen.dart';
import '../features/meditate/presentation/meditation_chat_screen.dart';
import '../features/plans/presentation/plan_day_screen.dart';
import '../features/plans/presentation/plan_screen.dart';
import '../features/plans/presentation/plans_screen.dart';
import '../features/bible/presentation/my_verses_screen.dart';
import '../features/combats/presentation/victory_screen.dart';
import '../features/prayer/prayer_screen.dart';
import '../features/onboarding/onboarding_screens.dart';
import '../features/onboarding/onboarding_state.dart';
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
      // Mode enfant : pas de méditation ni de combats.
      final loc = state.matchedLocation;
      if (ref.read(kidsModeProvider) && (loc.startsWith('/meditat') || loc.startsWith('/combat'))) {
        return '/today';
      }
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
      GoRoute(
        path: '/welcome/forgot',
        builder: (_, state) => ForgotPasswordScreen(email: state.uri.queryParameters['email'] ?? ''),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => NavShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/today', builder: (_, _) => const TodayScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/bible',
                builder: (_, _) => const BibleHomeScreen(),
                routes: [GoRoute(path: 'read', builder: (_, _) => const BibleScreen())],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/meditate', builder: (_, _) => const MeditateScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/combats', builder: (_, _) => const CombatsScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/me', builder: (_, _) => const MeScreen())],
          ),
        ],
      ),
      // Plein écran, au-dessus de la barre d'onglets.
      GoRoute(path: '/bible/search', builder: (_, _) => const BibleSearchScreen()),
      GoRoute(
        path: '/combat/new',
        builder: (_, state) => NewCombatScreen(
          initialCategory: switch (state.uri.queryParameters['category']) {
            final key? => CombatCategory.parse(key),
            null => null,
          },
        ),
      ),
      GoRoute(path: '/plans', builder: (_, _) => const PlansScreen()),
      GoRoute(path: '/devotions', builder: (_, _) => const DevotionsScreen()),
      GoRoute(
        path: '/devotion/:slot',
        builder: (_, state) => DevotionSessionScreen(
          slot: DevotionSlot.values.asNameMap()[state.pathParameters['slot']] ?? DevotionSlot.morning,
        ),
      ),
      GoRoute(
        path: '/worship',
        builder: (_, _) => const WorshipScreen(),
        routes: [
          GoRoute(
            path: 'song/:id',
            builder: (_, state) => WorshipSongScreen(songId: state.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(path: '/my-songs', builder: (_, _) => const MySongsScreen()),
      GoRoute(path: '/support', builder: (_, _) => const SupportScreen()),
      GoRoute(
        path: '/kids/story/:id',
        builder: (_, state) => KidsStoryScreen(storyId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/kids/verse/:id',
        builder: (_, state) => KidsVerseGameScreen(storyId: state.pathParameters['id']!),
      ),
      GoRoute(path: '/kids/badges', builder: (_, _) => const KidsBadgesScreen()),
      GoRoute(path: '/my-verses', builder: (_, _) => const MyVersesScreen()),
      GoRoute(
        path: '/plan/:id',
        builder: (_, state) => PlanScreen(planId: state.pathParameters['id']!),
        routes: [
          GoRoute(
            path: 'day/:day',
            builder: (_, state) => PlanDayScreen(
              planId: state.pathParameters['id']!,
              day: int.tryParse(state.pathParameters['day']!) ?? 0,
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/meditation/new',
        builder: (_, state) => MeditationChatScreen(start: MeditationStart.fromQuery(state.uri.queryParameters)),
      ),
      GoRoute(
        path: '/meditation/:id',
        builder: (_, state) => MeditationChatScreen(sessionId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/combat/:id',
        builder: (_, state) => CombatScreen(combatId: int.parse(state.pathParameters['id']!)),
        routes: [
          GoRoute(
            path: 'victory',
            builder: (_, state) => VictoryScreen(
              combatId: int.parse(state.pathParameters['id']!),
              fromDetail: state.uri.queryParameters['from'] == 'detail',
            ),
          ),
          GoRoute(
            path: 'day/:day',
            builder: (_, state) => CombatDayScreen(
              combatId: int.parse(state.pathParameters['id']!),
              day: int.parse(state.pathParameters['day']!),
            ),
            routes: [
              GoRoute(
                path: 'pray',
                builder: (_, state) => PrayerScreen(
                  combatId: int.parse(state.pathParameters['id']!),
                  day: int.parse(state.pathParameters['day']!),
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
