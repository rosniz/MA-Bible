import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../../core/widgets/dawn_scene.dart';
import '../../../l10n/app_localizations.dart';
import '../../share/share_card.dart';
import '../../bible/bible_providers.dart';
import '../combat_providers.dart';
import '../data/combat_models.dart';
import 'wall_widget.dart';

/// Le jour du combat : la Parole, la méditation, la prière en cinq temps,
/// la déclaration et l'action. Chaque étape se coche ; quand tout est fait,
/// une pierre de la muraille tombe.
class CombatDayScreen extends ConsumerWidget {
  const CombatDayScreen({super.key, required this.combatId, required this.day});

  final int combatId;
  final int day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final key = (combatId: combatId, day: day);
    final async = ref.watch(combatDayProvider(key));
    final combat = ref.watch(combatProvider(combatId));
    final editable = combat?.isActive ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          combat == null ? l10n.dayN(day) : l10n.dayOf(day, combat.durationDays),
          style: inter(16, weight: FontWeight.w600),
        ),
      ),
      body: switch (async) {
        AsyncData(:final value) => _DayContent(combatId: combatId, day: value, editable: editable),
        AsyncError() => _Message(
          icon: Icons.cloud_off_rounded,
          text: l10n.loadError,
          action: l10n.retry,
          onTap: () => ref.invalidate(combatDayProvider(key)),
        ),
        _ => _Message(icon: Icons.local_fire_department_rounded, text: l10n.preparingPrayer, loading: true),
      },
    );
  }
}

class _DayContent extends ConsumerWidget {
  const _DayContent({required this.combatId, required this.day, required this.editable});

  final int combatId;
  final CombatDay day;
  final bool editable;

  Future<void> _toggle(BuildContext context, WidgetRef ref, DayStep step) async {
    final l10n = L10n.of(context);
    HapticFeedback.lightImpact();
    try {
      final completed = await ref
          .read(combatDayProvider((combatId: combatId, day: day.day)).notifier)
          .setStep(step, !(day.steps[step] ?? false));
      if (completed && context.mounted) {
        HapticFeedback.heavyImpact();
        final combat = ref.read(combatProvider(combatId));
        await showDialog<void>(
          context: context,
          builder: (_) => _StoneFellDialog(
            stones: combat?.durationDays ?? 7,
            fallen: (combat?.daysCompleted ?? 0) + 1,
            seed: combatId,
          ),
        );
      }
    } catch (_) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.networkError)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final locale = Localizations.localeOf(context);
    final repo = ref.watch(bibleRepositoryProvider).value;
    final v = day.verse;
    final reference = v == null ? '' : '${repo?.book(v.bookId).name(locale) ?? ''} ${v.chapter}:${v.span}'.trim();

    Widget check(DayStep step) => editable
        ? _StepButton(done: day.steps[step] ?? false, onTap: () => _toggle(context, ref, step))
        : const SizedBox.shrink();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 48),
      children: [
        _StepsProgress(steps: day.steps),
        const SizedBox(height: 18),
        Bleed(child: DawnPageHeader(title: day.theme)),
        if (day.isFallback) ...[
          const SizedBox(height: 12),
          Text(l10n.fallbackNotice, style: inter(13, color: JColors.textMuted, height: 1.45)),
        ],
        const SizedBox(height: 24),

        // 1. La Parole
        if (v != null)
          _Section(
            label: l10n.stepVerse,
            highlighted: true,
            done: day.steps[DayStep.verse] ?? false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('« ${v.text} »', style: fraunces(20, weight: FontWeight.w500, height: 1.5)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(reference, style: inter(14, color: JColors.textMuted)),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        ref.read(readerPositionProvider.notifier).open(v.bookId, v.chapter);
                        context.go('/bible/read');
                      },
                      icon: const Icon(Icons.menu_book_outlined, size: 18),
                      label: Text(l10n.openInBible),
                    ),
                  ],
                ),
                check(DayStep.verse),
              ],
            ),
          ),

        // 2. La méditation
        _Section(
          label: l10n.meditation,
          done: day.steps[DayStep.meditation] ?? false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(day.meditation, style: inter(16, height: 1.65)),
              check(DayStep.meditation),
            ],
          ),
        ),

        // 3. La prière
        _Section(
          label: l10n.prayer,
          done: day.steps[DayStep.prayer] ?? false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OutlinedButton.icon(
                onPressed: () => context.push('/combat/$combatId/day/${day.day}/pray'),
                icon: const Icon(Icons.nightlight_round),
                label: Text(l10n.prayEyesClosed),
              ),
              const SizedBox(height: 16),
              for (final part in PrayerPart.values)
                if ((day.prayer[part] ?? '').isNotEmpty) ...[
                  Text(
                    _partLabel(l10n, part).toUpperCase(),
                    style: inter(11, weight: FontWeight.w600, letterSpacing: 1.4, color: JColors.textMuted),
                  ),
                  const SizedBox(height: 6),
                  Text(day.prayer[part]!, style: fraunces(18, weight: FontWeight.w400, height: 1.6)),
                  const SizedBox(height: 18),
                ],
              check(DayStep.prayer),
            ],
          ),
        ),

        // Déclaration
        if (day.declaration.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: JColors.amberSurface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: JColors.amberBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.declaration.toUpperCase(),
                        style: inter(11, weight: FontWeight.w600, letterSpacing: 1.4, color: JColors.amber),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.share,
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.ios_share_rounded, size: 20, color: JColors.amber),
                      onPressed: () => showShareSheet(
                        context,
                        ShareContent(
                          eyebrow: l10n.shareEyebrowDeclaration,
                          body: day.declaration,
                          reference: day.theme,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(day.declaration, style: fraunces(21, height: 1.4)),
              ],
            ),
          ),

        // 4. L'action
        if (day.action.isNotEmpty)
          _Section(
            label: l10n.todayAction,
            done: day.steps[DayStep.action] ?? false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(day.action, style: inter(16, height: 1.6)),
                check(DayStep.action),
              ],
            ),
          ),
      ],
    );
  }
}

String _partLabel(L10n l10n, PrayerPart p) => switch (p) {
  PrayerPart.praise => l10n.prayerPraise,
  PrayerPart.repentance => l10n.prayerRepentance,
  PrayerPart.proclamation => l10n.prayerProclamation,
  PrayerPart.warfare => l10n.prayerWarfare,
  PrayerPart.thanksgiving => l10n.prayerThanksgiving,
};

/// Quatre segments en haut de l'écran : l'avancement des étapes du jour.
class _StepsProgress extends StatelessWidget {
  const _StepsProgress({required this.steps});

  final Map<DayStep, bool> steps;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final s in DayStep.values)
        Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: 4,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: (steps[s] ?? false) ? JColors.amber : JColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
    ],
  );
}

class _Section extends StatelessWidget {
  const _Section({required this.label, required this.done, required this.child, this.highlighted = false});

  final String label;
  final bool done;
  final Widget child;

  /// Section mise en avant (la Parole) : carte dorée avec la scène de l'aube.
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label.toUpperCase(),
                style: inter(11, weight: FontWeight.w600, letterSpacing: 1.4, color: JColors.amber),
              ),
            ),
            AnimatedOpacity(
              opacity: done ? 1 : 0,
              duration: const Duration(milliseconds: 250),
              child: const Icon(Icons.check_circle_rounded, size: 18, color: JColors.offlineGreen),
            ),
          ],
        ),
        const SizedBox(height: 14),
        child,
      ],
    );
    if (highlighted) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: DawnCard(padding: const EdgeInsets.fromLTRB(20, 18, 20, 14), child: content),
      );
    }
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(padding: const EdgeInsets.fromLTRB(20, 18, 20, 14), child: content),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.done, required this.onTap});

  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Align(
      alignment: Alignment.centerRight,
      child: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: done
            ? TextButton.icon(
                onPressed: onTap,
                icon: const Icon(Icons.check_rounded, color: JColors.offlineGreen, size: 18),
                label: Text(
                  l10n.done,
                  style: inter(14, weight: FontWeight.w600, color: JColors.offlineGreen),
                ),
              )
            : FilledButton.tonal(
                onPressed: onTap,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 42),
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  backgroundColor: JColors.surfaceHigh,
                  foregroundColor: JColors.text,
                ),
                child: Text(l10n.markDone),
              ),
      ),
    );
  }
}

class _StoneFellDialog extends StatefulWidget {
  const _StoneFellDialog({required this.stones, required this.fallen, required this.seed});

  final int stones;
  final int fallen;
  final int seed;

  @override
  State<_StoneFellDialog> createState() => _StoneFellDialogState();
}

class _StoneFellDialogState extends State<_StoneFellDialog> {
  late int _shown = widget.fallen - 1;

  @override
  void initState() {
    super.initState();
    // On laisse la muraille s'afficher avant de faire tomber la pierre du jour.
    Future.delayed(const Duration(milliseconds: 450), () {
      if (mounted) setState(() => _shown = widget.fallen);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            JerichoWall(stones: widget.stones, fallen: _shown, seed: widget.seed, height: 140),
            const SizedBox(height: 20),
            Text(l10n.stoneFell, textAlign: TextAlign.center, style: fraunces(24)),
            const SizedBox(height: 6),
            Text(l10n.stonesFallen(widget.fallen), style: inter(14, color: JColors.textMuted)),
            const SizedBox(height: 12),
            TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.continueLabel)),
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.action, this.onTap, this.loading = false});

  final IconData icon;
  final String text;
  final String? action;
  final VoidCallback? onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 40, color: JColors.amber),
          const SizedBox(height: 16),
          Text(
            text,
            textAlign: TextAlign.center,
            style: fraunces(20, weight: FontWeight.w500),
          ),
          if (loading) ...[const SizedBox(height: 20), const SizedBox(width: 120, child: LinearProgressIndicator())],
          if (action != null) ...[const SizedBox(height: 20), FilledButton(onPressed: onTap, child: Text(action!))],
        ],
      ),
    ),
  );
}
