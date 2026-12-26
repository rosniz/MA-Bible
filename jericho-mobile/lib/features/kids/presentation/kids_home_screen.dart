import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/auth_controller.dart';
import '../kids_data.dart';

/// Accueil du mode enfant : l'histoire du jour, le verset à apprendre, les étoiles
/// et toutes les histoires.
class KidsHomeScreen extends ConsumerWidget {
  const KidsHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final storiesAsync = ref.watch(kidsStoriesProvider);
    final rewards = ref.watch(kidsRewardsProvider);
    // Seulement le premier prénom, pour que le bonjour tienne sur une ligne.
    final name = (ref.watch(authControllerProvider)?.firstName ?? '').trim().split(RegExp(r'\s+')).first;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: storiesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('${l10n.errorGeneric}\n$e', textAlign: TextAlign.center)),
          data: (stories) {
            final today = storyOfTheDay(stories, DateTime.now());
            // Le verset à apprendre : celui de l'histoire du jour, sinon le premier pas encore appris.
            final verseStory = rewards.verses.contains(today.id)
                ? stories.firstWhere((s) => !rewards.verses.contains(s.id), orElse: () => today)
                : today;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name.isEmpty ? l10n.kidsHello : l10n.kidsHelloName(name),
                            style: fraunces(28),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(l10n.kidsSubtitle, style: inter(14, color: JColors.textMuted)),
                        ],
                      ),
                    ),
                    _StarsPill(stars: rewards.stars, onTap: () => context.push('/kids/badges')),
                  ],
                ),
                const SizedBox(height: 18),
                _StoryOfTheDay(story: today, heard: rewards.stories.contains(today.id)),
                const SizedBox(height: 14),
                _VerseCard(story: verseStory, learned: rewards.verses.contains(verseStory.id)),
                const SizedBox(height: 14),
                _StreakCard(streak: rewards.streak(DateTime.now()), onTap: () => context.push('/kids/badges')),
                const SizedBox(height: 22),
                Text(l10n.kidsAllStories, style: fraunces(22)),
                const SizedBox(height: 4),
                Text(
                  l10n.kidsStoriesHeard(rewards.stories.length, stories.length),
                  style: inter(13, color: JColors.textMuted),
                ),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 200,
                    mainAxisExtent: 132,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                  ),
                  itemCount: stories.length,
                  itemBuilder: (context, i) =>
                      _StoryTile(story: stories[i], heard: rewards.stories.contains(stories[i].id)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StarsPill extends StatelessWidget {
  const _StarsPill({required this.stars, required this.onTap});

  final int stars;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: L10n.of(context).kidsStarsCount(stars),
      child: Material(
        color: JColors.amberSurface,
        shape: const StadiumBorder(side: BorderSide(color: JColors.amber)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: ExcludeSemantics(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star_rounded, color: JColors.amber, size: 24),
                  const SizedBox(width: 6),
                  Text(
                    '$stars',
                    style: inter(18, weight: FontWeight.w700, color: JColors.amber),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Carte en dégradé aux couleurs de l'histoire.
class KidsGradientCard extends StatelessWidget {
  const KidsGradientCard({super.key, required this.colors, required this.child, this.onTap, this.radius = 24});

  final List<Color> colors;
  final Widget child;
  final VoidCallback? onTap;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: BorderRadius.circular(radius),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors),
        ),
        child: InkWell(onTap: onTap, child: child),
      ),
    );
  }
}

class _StoryOfTheDay extends StatelessWidget {
  const _StoryOfTheDay({required this.story, required this.heard});

  final KidsStory story;
  final bool heard;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return KidsGradientCard(
      colors: story.colors,
      onTap: () => context.push('/kids/story/${story.id}'),
      child: Stack(
        children: [
          Positioned(
            right: -18,
            bottom: -18,
            child: Icon(story.iconData, size: 150, color: Colors.white.withValues(alpha: 0.18)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.auto_stories_rounded, color: Colors.white, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      l10n.kidsStoryOfTheDay,
                      style: inter(13, weight: FontWeight.w700, color: Colors.white),
                    ),
                    if (heard) ...[
                      const SizedBox(width: 8),
                      const Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                FractionallySizedBox(
                  widthFactor: 0.8,
                  alignment: Alignment.centerLeft,
                  child: Text(story.title, style: fraunces(26, color: Colors.white, height: 1.15)),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.headphones_rounded, color: story.colors.first, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        l10n.kidsListenStory,
                        style: inter(15, weight: FontWeight.w700, color: story.colors.first),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VerseCard extends StatelessWidget {
  const _VerseCard({required this.story, required this.learned});

  final KidsStory story;
  final bool learned;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Material(
      color: JColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: JColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => context.push('/kids/verse/${story.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(color: JColors.amberSurface, borderRadius: BorderRadius.circular(16)),
                child: const Icon(Icons.extension_rounded, color: JColors.amber, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.kidsVerseGame, style: fraunces(18)),
                    const SizedBox(height: 4),
                    Text(
                      '«\u00A0${story.memoryExcerpt}\u00A0»',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: inter(13, color: JColors.textMuted, height: 1.35),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              learned
                  ? const Icon(Icons.check_circle_rounded, color: JColors.amber)
                  : const Icon(Icons.chevron_right_rounded, color: JColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({required this.streak, required this.onTap});

  final int streak;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Material(
      color: JColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: JColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                Icons.local_fire_department_rounded,
                color: streak > 0 ? const Color(0xFFFF8A3D) : JColors.textMuted,
                size: 34,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(streak > 0 ? l10n.kidsStreak(streak) : l10n.kidsStreakStart, style: fraunces(17)),
                    const SizedBox(height: 2),
                    Text(l10n.kidsSeeBadges, style: inter(13, color: JColors.textMuted)),
                  ],
                ),
              ),
              const Icon(Icons.emoji_events_rounded, color: JColors.amber),
            ],
          ),
        ),
      ),
    );
  }
}

class _StoryTile extends StatelessWidget {
  const _StoryTile({required this.story, required this.heard});

  final KidsStory story;
  final bool heard;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: story.title,
      child: KidsGradientCard(
        colors: story.colors,
        radius: 20,
        onTap: () => context.push('/kids/story/${story.id}'),
        child: Stack(
          children: [
            Positioned(
              right: -10,
              bottom: -10,
              child: Icon(story.iconData, size: 78, color: Colors.white.withValues(alpha: 0.22)),
            ),
            if (heard)
              const Positioned(
                top: 10,
                right: 10,
                child: Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
              ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(story.iconData, color: Colors.white, size: 26),
                  const Spacer(),
                  ExcludeSemantics(
                    child: Text(
                      story.title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: fraunces(16, color: Colors.white, height: 1.15),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
