import 'dart:math' as math;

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
    } else {
      body = RefreshIndicator(
        onRefresh: () => ref.read(combatsProvider.notifier).refresh(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            if (offline) _OfflineBanner(text: l10n.offlineCopy),
            // Aucun combat encore : l'invitation, avant le bouton.
            if (active.isEmpty && victories.isEmpty) ...[
              Text(l10n.combatsEmptyTitle, style: fraunces(22, height: 1.25)),
              const SizedBox(height: 8),
              Text(l10n.combatsEmptyBody, style: inter(14, color: JColors.textMuted, height: 1.5)),
              const SizedBox(height: 18),
            ],
            if (active.length < 3) ...[
              FilledButton.icon(
                onPressed: () => context.push('/combat/new'),
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.startNewCombat),
              ),
              const SizedBox(height: 24),
            ],
            if (active.isNotEmpty) ...[
              Text(l10n.activeCombatsCount(active.length), style: fraunces(22)),
              const SizedBox(height: 12),
              for (final c in active) ...[_CombatRow(combat: c), const SizedBox(height: 10)],
              const SizedBox(height: 14),
            ],
            Row(
              children: [
                Expanded(child: Text(l10n.discoverCombats, style: fraunces(22))),
                TextButton(
                  onPressed: () => context.push('/combat/new'),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.seeAll,
                        style: inter(14, weight: FontWeight.w600, color: JColors.amber),
                      ),
                      const Icon(Icons.chevron_right_rounded, size: 18, color: JColors.amber),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, cat) in const [
                    CombatCategory.deliverance,
                    CombatCategory.provision,
                    CombatCategory.direction,
                    CombatCategory.healing,
                  ].indexed) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: _DiscoverTile(
                        category: cat,
                        onTap: () => context.push('/combat/new?category=${cat.name}'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (victories.isNotEmpty) ...[
              const SizedBox(height: 28),
              Text(l10n.victories, style: fraunces(22)),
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

/// Ligne d'un combat en cours : icône, titre, jour, badge et mini-muraille.
class _CombatRow extends StatelessWidget {
  const _CombatRow({required this.combat});

  final Combat combat;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final c = combat;
    return Material(
      color: JColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: JColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => context.push('/combat/${c.id}'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(color: JColors.surfaceHigh, borderRadius: BorderRadius.circular(14)),
                child: Icon(c.category.icon, color: JColors.amber, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            c.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: fraunces(18, weight: FontWeight.w600, height: 1.2),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _StatusBadge(done: c.todayDone),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(l10n.dayOf(c.currentDay, c.durationDays), style: inter(13, color: JColors.textMuted)),
                    const SizedBox(height: 8),
                    MiniWall(stones: c.durationDays, fallen: c.daysCompleted),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: JColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: JColors.offlineGreen.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: JColors.offlineGreen.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          done
              ? const Icon(Icons.check_rounded, size: 12, color: JColors.offlineGreen)
              : Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(color: JColors.offlineGreen, shape: BoxShape.circle),
                ),
          const SizedBox(width: 5),
          Text(
            done ? l10n.done : l10n.statusActive,
            style: inter(11, weight: FontWeight.w600, color: JColors.offlineGreen),
          ),
        ],
      ),
    );
  }
}

/// Muraille miniature : une pierre par jour, dorée quand le jour est accompli.
class MiniWall extends StatelessWidget {
  const MiniWall({super.key, required this.stones, required this.fallen, this.height = 22});

  final int stones;
  final int fallen;
  final double height;

  @override
  Widget build(BuildContext context) => Semantics(
    label: L10n.of(context).stonesFallen(fallen),
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _MiniWallPainter(stones: stones, fallen: fallen),
      ),
    ),
  );
}

class _MiniWallPainter extends CustomPainter {
  _MiniWallPainter({required this.stones, required this.fallen});

  final int stones;
  final int fallen;

  @override
  void paint(Canvas canvas, Size size) {
    if (stones <= 0) return;
    const rows = 2;
    const gap = 2.0;
    final cols = (stones / rows).ceil();
    final brickH = (size.height - gap) / rows;
    final brickW = math.min(40.0, (size.width - gap * (cols - 1)) / cols);
    final gold = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFD36B), JColors.amber],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    final stone = Paint()..color = const Color(0xFF4A4566);
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = const Color(0xFF5E5880);
    // Les jours accomplis se lisent de gauche à droite, colonne par colonne.
    for (var i = 0; i < stones; i++) {
      final col = i ~/ rows;
      final row = i % rows;
      final x = col * (brickW + gap) + (row.isOdd ? brickW * 0.25 : 0);
      final y = row * (brickH + gap);
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, math.max(2, brickW * (row.isOdd ? 0.75 : 1)), brickH),
        const Radius.circular(2.5),
      );
      if (i < fallen) {
        canvas.drawRRect(rect, gold);
      } else {
        canvas.drawRRect(rect, stone);
        canvas.drawRRect(rect, outline);
      }
    }
  }

  @override
  bool shouldRepaint(_MiniWallPainter old) => old.stones != stones || old.fallen != fallen;
}

/// Catégorie à découvrir : ouvre la création d'un combat déjà orientée.
class _DiscoverTile extends StatelessWidget {
  const _DiscoverTile({required this.category, required this.onTap});

  final CombatCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: JColors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: JColors.border),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Column(
          children: [
            Icon(category.icon, color: JColors.amber, size: 28),
            const SizedBox(height: 8),
            Text(
              category.label(L10n.of(context)),
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: inter(11.5, weight: FontWeight.w500, height: 1.2),
            ),
          ],
        ),
      ),
    ),
  );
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
      onTap: () => context.push('/combat/${combat.id}/victory'),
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
