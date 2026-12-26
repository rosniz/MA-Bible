import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../kids_data.dart';

/// Les étoiles, les jours d'affilée et les badges gagnés (ou encore à gagner).
class KidsBadgesScreen extends ConsumerWidget {
  const KidsBadgesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final rewards = ref.watch(kidsRewardsProvider);
    final storyCount = ref.watch(kidsStoriesProvider).value?.length ?? 0;
    final now = DateTime.now();
    final earned = rewards.badges(now, storyCount);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.kidsBadgesTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Row(
            children: [
              Expanded(
                child: _Stat(
                  icon: Icons.star_rounded,
                  color: JColors.amber,
                  value: '${rewards.stars}',
                  label: l10n.kidsStarsLabel,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Stat(
                  icon: Icons.local_fire_department_rounded,
                  color: const Color(0xFFFF8A3D),
                  value: '${rewards.streak(now)}',
                  label: l10n.kidsDaysInARow(rewards.streak(now)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _Stat(
                  icon: Icons.auto_stories_rounded,
                  color: const Color(0xFF7FA8F5),
                  value: '${rewards.stories.length}/$storyCount',
                  label: l10n.kidsStoriesLabel,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Stat(
                  icon: Icons.extension_rounded,
                  color: const Color(0xFF7CC6A0),
                  value: '${rewards.verses.length}',
                  label: l10n.kidsVersesLabel,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(l10n.kidsBadgesCount(earned.length, KidsBadge.values.length), style: fraunces(22)),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 190,
              mainAxisExtent: 168,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
            ),
            itemCount: KidsBadge.values.length,
            itemBuilder: (context, i) {
              final b = KidsBadge.values[i];
              return _BadgeTile(badge: b, earned: earned.contains(b));
            },
          ),
          const SizedBox(height: 20),
          Text(l10n.kidsHowToEarn, style: inter(13, color: JColors.textMuted, height: 1.5)),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.color, required this.value, required this.label});

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: fraunces(24)),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: inter(12, color: JColors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({required this.badge, required this.earned});

  final KidsBadge badge;
  final bool earned;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final (title, body) = kidsBadgeText(l10n, badge);
    return Semantics(
      label: '$title. $body. ${earned ? l10n.kidsBadgeEarned : l10n.kidsBadgeLocked}',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: earned ? JColors.amberSurface : JColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: earned ? JColors.amber : JColors.border),
          ),
          child: Column(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: earned ? const LinearGradient(colors: [Color(0xFFFFD27A), JColors.amber]) : null,
                  color: earned ? null : JColors.surfaceHigh,
                ),
                child: Icon(
                  earned ? badge.icon : Icons.lock_rounded,
                  color: earned ? JColors.onAmber : JColors.textMuted,
                  size: 30,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: inter(14, weight: FontWeight.w700, color: earned ? JColors.text : JColors.textMuted),
              ),
              const SizedBox(height: 4),
              Text(
                body,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: inter(12, color: JColors.textMuted, height: 1.3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Titre et description d'un badge.
(String, String) kidsBadgeText(L10n l10n, KidsBadge b) => switch (b) {
  KidsBadge.firstStory => (l10n.badgeFirstStory, l10n.badgeFirstStoryBody),
  KidsBadge.fiveStories => (l10n.badgeFiveStories, l10n.badgeFiveStoriesBody),
  KidsBadge.allStories => (l10n.badgeAllStories, l10n.badgeAllStoriesBody),
  KidsBadge.firstVerse => (l10n.badgeFirstVerse, l10n.badgeFirstVerseBody),
  KidsBadge.fiveVerses => (l10n.badgeFiveVerses, l10n.badgeFiveVersesBody),
  KidsBadge.stars50 => (l10n.badgeStars50, l10n.badgeStars50Body),
  KidsBadge.stars100 => (l10n.badgeStars100, l10n.badgeStars100Body),
  KidsBadge.streak3 => (l10n.badgeStreak3, l10n.badgeStreak3Body),
  KidsBadge.streak7 => (l10n.badgeStreak7, l10n.badgeStreak7Body),
  KidsBadge.prayer7 => (l10n.badgePrayer7, l10n.badgePrayer7Body),
};
