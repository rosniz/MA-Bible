import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../../core/widgets/dawn_scene.dart';
import '../../../l10n/app_localizations.dart';
import '../../share/share_card.dart';
import '../combat_providers.dart';
import '../data/combat_models.dart';
import 'combat_screen.dart';

/// La muraille est tombée : le combat gagné, son bilan et la suite.
class VictoryScreen extends ConsumerWidget {
  const VictoryScreen({super.key, required this.combatId, this.fromDetail = false});

  final int combatId;

  /// Ouvert depuis la fiche du combat : « Revoir ce combat » y revient.
  final bool fromDetail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final combat = ref.watch(combatProvider(combatId));
    if (combat == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: ref.watch(combatsProvider).isLoading ? const CircularProgressIndicator() : Text(l10n.loadError),
        ),
      );
    }
    final c = combat;
    // Même calcul que la fiche : les jours faits parmi ceux qui ont été ouverts.
    final openDays = c.days.where((d) => d.available && (d.completed || d.day < c.currentDay)).length;
    final engagement = openDays == 0 ? 100 : (c.daysCompleted * 100 / openDays).round().clamp(0, 100);
    final active = (ref.watch(combatsProvider).value ?? const <Combat>[]).where((x) => x.isActive).length;
    final journal = ref.watch(journalProvider(c.id)).value ?? const <JournalEntry>[];
    int count(JournalKind k) => journal.where((e) => e.kind == k).length;

    void share() => showShareSheet(
      context,
      ShareContent(
        eyebrow: l10n.shareEyebrowVictory,
        headline: l10n.victoryShareHeadline(c.durationDays),
        body: c.testimony.isNotEmpty ? c.testimony : l10n.victoryShareBody,
        reference: c.title,
        wall: (stones: c.durationDays, seed: c.id),
      ),
    );

    return Scaffold(
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
            children: [
              Bleed(
                child: SizedBox(
                  height: 360,
                  child: Stack(
                    children: [
                      const Positioned.fill(child: DawnIllustration(DawnArt.victory)),
                      // Le haut de l'image s'assombrit pour porter le titre.
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                JColors.background.withValues(alpha: 0.85),
                                JColors.background.withValues(alpha: 0),
                              ],
                              stops: const [0.3, 0.75],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        top: MediaQuery.paddingOf(context).top + 4,
                        child: Row(
                          children: [
                            IconButton(
                              tooltip: l10n.back,
                              icon: const Icon(Icons.arrow_back_rounded),
                              onPressed: () => context.pop(),
                            ),
                            const Spacer(),
                            IconButton(
                              tooltip: l10n.shareVictory,
                              icon: const Icon(Icons.share_outlined),
                              onPressed: share,
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        left: 20,
                        right: 20,
                        top: MediaQuery.paddingOf(context).top + 40,
                        child: Column(
                          children: [
                            const Icon(Icons.emoji_events_rounded, color: JColors.amber, size: 40),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.spa_outlined, color: JColors.amber, size: 30),
                                const SizedBox(width: 10),
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(l10n.victoryHeadline, style: fraunces(46).copyWith(shadows: _shadow)),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Transform.flip(
                                  flipX: true,
                                  child: const Icon(Icons.spa_outlined, color: JColors.amber, size: 30),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.victoryTitle,
                              textAlign: TextAlign.center,
                              style: inter(18, weight: FontWeight.w600, color: JColors.text).copyWith(shadows: _shadow),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                decoration: BoxDecoration(
                  color: JColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: JColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF3DAA5C)),
                          child: const Icon(Icons.check_rounded, color: Colors.white, size: 28),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l10n.combatCompleted, style: fraunces(21)),
                              Text(
                                c.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: inter(13.5, color: JColors.textMuted),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    IntrinsicHeight(
                      child: Row(
                        children: [
                          _Stat(
                            icon: Icons.calendar_month_outlined,
                            value: l10n.durationDays(c.durationDays),
                            label: l10n.statDuration,
                          ),
                          const VerticalDivider(color: JColors.border, width: 12),
                          _Stat(
                            icon: Icons.check_circle_outline_rounded,
                            value: '${c.daysCompleted} / ${c.durationDays}',
                            label: l10n.daysDone,
                          ),
                          const VerticalDivider(color: JColors.border, width: 12),
                          _Stat(icon: Icons.track_changes_rounded, value: '$engagement %', label: l10n.statEngagement),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              DawnCard(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                sceneWidth: 0.5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.format_quote_rounded, color: JColors.amber, size: 30),
                    Text(
                      '« ${l10n.victoryVerse} »',
                      style: fraunces(17, weight: FontWeight.w400, height: 1.5).copyWith(fontStyle: FontStyle.italic),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.victoryVerseRef,
                      style: inter(14, weight: FontWeight.w600, color: JColors.textMuted),
                    ),
                  ],
                ),
              ),
              if (c.testimony.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(l10n.myTestimony, style: fraunces(20)),
                const SizedBox(height: 8),
                Text('« ${c.testimony} »', style: fraunces(16, weight: FontWeight.w400, height: 1.5)),
              ],
              const SizedBox(height: 22),
              Row(
                children: [
                  const Icon(Icons.bar_chart_rounded, color: JColors.amber),
                  const SizedBox(width: 8),
                  Text(l10n.myReview, style: fraunces(21)),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: JColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: JColors.border),
                ),
                child: Column(
                  children: [
                    for (final (i, (kind, icon, title, body)) in [
                      (JournalKind.sign, Icons.eco_outlined, l10n.reviewShown, l10n.reviewShownBody),
                      (
                        JournalKind.progress,
                        Icons.favorite_border_rounded,
                        l10n.reviewAnswered,
                        l10n.reviewAnsweredBody,
                      ),
                      (JournalKind.note, Icons.assignment_outlined, l10n.reviewResolutions, l10n.reviewResolutionsBody),
                    ].indexed) ...[
                      if (i > 0) const Divider(height: 1, color: JColors.border),
                      _ReviewRow(
                        icon: icon,
                        title: title,
                        body: body,
                        count: count(kind),
                        onTap: () => showJournalSheet(context, c.id, kind: kind, title: title),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 22),
              if (active < 3) ...[
                FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
                  onPressed: () => context.push('/combat/new'),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l10n.startNewCombat),
                ),
                const SizedBox(height: 12),
              ],
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                onPressed: () => fromDetail ? context.pop() : context.pushReplacement('/combat/${c.id}'),
                icon: const Icon(Icons.replay_rounded),
                label: Text(l10n.reviewCombat),
              ),
            ],
          ),
          // Une bande sombre sous la barre d'état pour que le texte n'y passe pas.
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: MediaQuery.paddingOf(context).top,
            child: const ColoredBox(color: JColors.background),
          ),
        ],
      ),
    );
  }
}

const _shadow = [Shadow(color: Color(0xCC000000), blurRadius: 12)];

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Icon(icon, color: JColors.amber, size: 24),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(value, style: inter(17, weight: FontWeight.w700)),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(label, style: inter(12, color: JColors.textMuted)),
        ),
      ],
    ),
  );
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({
    required this.icon,
    required this.title,
    required this.body,
    required this.count,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String body;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: JColors.amberSurface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: JColors.amberBorder),
            ),
            child: Icon(icon, color: JColors.amber),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: fraunces(16.5)),
                const SizedBox(height: 2),
                Text(
                  body,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: inter(13, color: JColors.textMuted),
                ),
              ],
            ),
          ),
          if (count > 0)
            Container(
              margin: const EdgeInsets.only(left: 8),
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(color: JColors.amberSurface, borderRadius: BorderRadius.circular(10)),
              child: Text(
                '$count',
                style: inter(12, weight: FontWeight.w700, color: JColors.amber),
              ),
            ),
          const Icon(Icons.chevron_right_rounded, color: JColors.textMuted),
        ],
      ),
    ),
  );
}
