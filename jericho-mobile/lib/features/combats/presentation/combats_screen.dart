import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../../core/widgets/dawn_scene.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/auth_controller.dart';
import '../combat_providers.dart';
import '../data/combat_models.dart';
import 'wall_widget.dart';

/// Onglet Combats : les combats en cours, puis les victoires.
class CombatsScreen extends ConsumerWidget {
  const CombatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final signedIn = ref.watch(authControllerProvider) != null;
    final combats = ref.watch(combatsProvider);
    final offline = ref.watch(combatsOfflineProvider);
    final list = combats.value ?? const <Combat>[];
    final active = list.where((c) => c.isActive).toList();
    final victories = list.where((c) => c.status == CombatStatus.victory).toList();

    Widget body;
    if (!signedIn) {
      body = _Intro(
        title: l10n.combatsSignInTitle,
        text: l10n.combatsSignInBody,
        action: l10n.createAccount,
        onTap: () => context.push('/welcome/account'),
        secondary: l10n.login,
        onSecondary: () => context.push('/welcome/account?mode=login'),
      );
    } else if (combats.isLoading && combats.value == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (combats.hasError && combats.value == null) {
      body = _Intro(title: l10n.loadError, text: '', action: l10n.retry, onTap: () => ref.invalidate(combatsProvider));
    } else if (active.isEmpty && victories.isEmpty) {
      body = _Intro(
        title: l10n.combatsEmptyTitle,
        text: l10n.combatsEmptyBody,
        action: l10n.startCombat,
        onTap: () => context.push('/combat/new'),
      );
    } else {
      body = RefreshIndicator(
        onRefresh: () => ref.read(combatsProvider.notifier).refresh(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            if (offline) _OfflineBanner(text: l10n.offlineCopy),
            for (final c in active) ...[CombatCard(combat: c), const SizedBox(height: 14)],
            if (active.length < 3)
              OutlinedButton.icon(
                onPressed: () => context.push('/combat/new'),
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.startCombat),
              ),
            if (victories.isNotEmpty) ...[
              const SizedBox(height: 28),
              Text(
                l10n.victories.toUpperCase(),
                style: inter(11, weight: FontWeight.w600, letterSpacing: 1.4, color: JColors.amber),
              ),
              const SizedBox(height: 10),
              for (final c in victories) _VictoryTile(combat: c),
            ],
            const SizedBox(height: 24),
            DawnCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('“', style: fraunces(40, height: 0.9, color: JColors.amber)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.combatsQuote, style: fraunces(17, height: 1.4).copyWith(fontStyle: FontStyle.italic)),
                        const SizedBox(height: 10),
                        Text(l10n.combatsQuoteRef, style: inter(13, color: JColors.textMuted)),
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

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DawnPageHeader(eyebrow: l10n.navCombats, title: l10n.combatsHeroTitle, subtitle: l10n.combatsHeroSubtitle),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

/// Carte d'un combat en cours, réutilisée sur l'écran Aujourd'hui.
class CombatCard extends StatelessWidget {
  const CombatCard({super.key, required this.combat, this.compact = false});

  final Combat combat;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final c = combat;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/combat/${c.id}'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(c.category.icon, size: 16, color: JColors.amber),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      c.category.label(l10n).toUpperCase(),
                      overflow: TextOverflow.ellipsis,
                      style: inter(11, weight: FontWeight.w600, letterSpacing: 1.4, color: JColors.amber),
                    ),
                  ),
                  Text(l10n.dayOf(c.currentDay, c.durationDays), style: inter(13, color: JColors.textMuted)),
                ],
              ),
              const SizedBox(height: 10),
              Text(c.title, style: fraunces(compact ? 19 : 22, height: 1.25)),
              const SizedBox(height: 8),
              JerichoWall(stones: c.durationDays, fallen: c.daysCompleted, seed: c.id, height: compact ? 90 : 120),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      c.streak > 1
                          ? '${l10n.stonesFallen(c.daysCompleted)} · ${l10n.streakDays(c.streak)}'
                          : l10n.stonesFallen(c.daysCompleted),
                      style: inter(13, color: JColors.textMuted),
                    ),
                  ),
                  if (c.todayDone)
                    Row(
                      children: [
                        const Icon(Icons.check_circle_rounded, size: 18, color: JColors.offlineGreen),
                        const SizedBox(width: 6),
                        Text(
                          l10n.done,
                          style: inter(14, weight: FontWeight.w600, color: JColors.offlineGreen),
                        ),
                      ],
                    )
                  else
                    FilledButton(
                      onPressed: () => context.push('/combat/${c.id}/day/${c.currentDay}'),
                      // Taille compacte : le thème rend les boutons pleine largeur.
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 42),
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                      ),
                      child: Text(l10n.prayToday),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VictoryTile extends StatelessWidget {
  const _VictoryTile({required this.combat});

  final Combat combat;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final date = combat.victoryAt == null
        ? ''
        : DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format(combat.victoryAt!);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: () => context.push('/combat/${combat.id}'),
      leading: Container(
        width: 44,
        height: 44,
        decoration: const BoxDecoration(color: JColors.amberSurface, shape: BoxShape.circle),
        child: const Icon(Icons.emoji_events_rounded, color: JColors.amber, size: 22),
      ),
      title: Text(combat.title, style: inter(15, weight: FontWeight.w600)),
      subtitle: Text(l10n.victoryOn(date), style: inter(13, color: JColors.textMuted)),
      trailing: const Icon(Icons.chevron_right_rounded, color: JColors.textMuted),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({
    required this.title,
    required this.text,
    required this.action,
    required this.onTap,
    this.secondary,
    this.onSecondary,
  });

  final String title;
  final String text;
  final String action;
  final VoidCallback onTap;
  final String? secondary;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
    children: [
      const JerichoWall(stones: 21, fallen: 6, seed: 3, height: 160),
      const SizedBox(height: 28),
      Text(title, textAlign: TextAlign.center, style: fraunces(24, height: 1.3)),
      if (text.isNotEmpty) ...[
        const SizedBox(height: 12),
        Text(
          text,
          textAlign: TextAlign.center,
          style: inter(15, color: JColors.textMuted, height: 1.5),
        ),
      ],
      const SizedBox(height: 28),
      FilledButton(onPressed: onTap, child: Text(action)),
      if (secondary != null) ...[
        const SizedBox(height: 8),
        TextButton(onPressed: onSecondary, child: Text(secondary!)),
      ],
    ],
  );
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        const Icon(Icons.cloud_off_rounded, size: 16, color: JColors.textMuted),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: inter(13, color: JColors.textMuted)),
        ),
      ],
    ),
  );
}
