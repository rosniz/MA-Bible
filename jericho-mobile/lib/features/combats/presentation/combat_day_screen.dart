import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../../core/widgets/speak_button.dart';
import '../../../core/widgets/dawn_scene.dart';
import '../../../l10n/app_localizations.dart';
import '../../bible/bible_providers.dart';
import '../../share/share_card.dart';
import '../combat_providers.dart';
import '../data/combat_models.dart';
import 'combat_screen.dart';
import 'combats_screen.dart';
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
    final value = async.value;

    bool canOpen(int d) =>
        combat != null && d >= 1 && d <= combat.durationDays && combat.days.any((x) => x.day == d && x.available);
    void goTo(int d) => context.pushReplacement('/combat/$combatId/day/$d');

    return SpeakScope(
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          toolbarHeight: 72,
          title: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                combat?.title ?? l10n.dayN(day),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: fraunces(18, weight: FontWeight.w600),
              ),
              if (combat != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _DayArrow(
                      icon: Icons.chevron_left_rounded,
                      tooltip: l10n.previousDay,
                      onTap: canOpen(day - 1) ? () => goTo(day - 1) : null,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(l10n.dayOf(day, combat.durationDays), style: inter(14, weight: FontWeight.w600)),
                    ),
                    _DayArrow(
                      icon: Icons.chevron_right_rounded,
                      tooltip: l10n.nextDay,
                      onTap: canOpen(day + 1) ? () => goTo(day + 1) : null,
                    ),
                  ],
                ),
            ],
          ),
          bottom: combat == null
              ? null
              : PreferredSize(
                  preferredSize: const Size.fromHeight(30),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: MiniWall(stones: combat.durationDays, fallen: combat.daysCompleted, height: 16),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          l10n.daysProgress(combat.daysCompleted, combat.durationDays),
                          style: inter(12, color: JColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
        bottomNavigationBar: value == null || !editable
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: value.completed
                      ? OutlinedButton.icon(
                          onPressed: null,
                          icon: const Icon(Icons.check_circle_rounded, color: JColors.offlineGreen),
                          label: Text(l10n.dayCompleted),
                        )
                      : FilledButton.icon(
                          onPressed: () => _completeAll(context, ref, combatId, value),
                          icon: const Icon(Icons.check_rounded),
                          label: Text(l10n.markCompleted),
                        ),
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
      ),
    );
  }
}

class _DayArrow extends StatelessWidget {
  const _DayArrow({required this.icon, required this.tooltip, required this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: InkResponse(
      onTap: onTap,
      radius: 20,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: onTap == null ? JColors.border.withValues(alpha: 0.4) : JColors.border),
        ),
        child: Icon(icon, size: 20, color: onTap == null ? JColors.textMuted.withValues(alpha: 0.4) : JColors.text),
      ),
    ),
  );
}

/// Coche ou décoche une étape ; si le jour devient complet, la pierre tombe.
Future<void> _setStep(
  BuildContext context,
  WidgetRef ref,
  int combatId,
  CombatDay day,
  DayStep step,
  bool value,
) async {
  final l10n = L10n.of(context);
  HapticFeedback.lightImpact();
  try {
    final completed = await ref
        .read(combatDayProvider((combatId: combatId, day: day.day)).notifier)
        .setStep(step, value);
    if (context.mounted) _savedOffline(context, ref);
    if (completed && context.mounted) await _stoneFell(context, ref, combatId);
  } catch (_) {
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.networkError)));
  }
}

/// Étape gardée sur le téléphone faute de réseau : on le dit, une fois par écran.
void _savedOffline(BuildContext context, WidgetRef ref) {
  if (!context.mounted || !(ref.read(combatRepositoryProvider)?.hasPendingSteps ?? false)) return;
  final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(content: Text(L10n.of(context).stepSavedOffline)));
}

/// « Marquer comme complété » : coche toutes les étapes restantes.
Future<void> _completeAll(BuildContext context, WidgetRef ref, int combatId, CombatDay day) async {
  final l10n = L10n.of(context);
  HapticFeedback.lightImpact();
  final notifier = ref.read(combatDayProvider((combatId: combatId, day: day.day)).notifier);
  try {
    var completed = false;
    for (final step in DayStep.values) {
      if (step == DayStep.verse && day.verse == null) continue;
      if (step == DayStep.action && day.action.isEmpty) continue;
      if (day.steps[step] ?? false) continue;
      completed = await notifier.setStep(step, true);
    }
    if (context.mounted) _savedOffline(context, ref);
    if (completed && context.mounted) await _stoneFell(context, ref, combatId);
  } catch (_) {
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.networkError)));
  }
}

Future<void> _stoneFell(BuildContext context, WidgetRef ref, int combatId) {
  HapticFeedback.heavyImpact();
  final combat = ref.read(combatProvider(combatId));
  return showDialog<void>(
    context: context,
    builder: (_) =>
        _StoneFellDialog(stones: combat?.durationDays ?? 7, fallen: (combat?.daysCompleted ?? 0) + 1, seed: combatId),
  );
}

class _DayContent extends ConsumerWidget {
  const _DayContent({required this.combatId, required this.day, required this.editable});

  final int combatId;
  final CombatDay day;
  final bool editable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final locale = Localizations.localeOf(context);
    final repo = ref.watch(bibleRepositoryProvider).value;
    final v = day.verse;
    final reference = v == null ? '' : '${repo?.book(v.bookId).name(locale) ?? ''} ${v.chapter}:${v.span}'.trim();
    bool done(DayStep s) => day.steps[s] ?? false;
    VoidCallback? toggle(DayStep s) => editable ? () => _setStep(context, ref, combatId, day, s, !done(s)) : null;

    void readBible() {
      ref.read(readerPositionProvider.notifier).open(v!.bookId, v.chapter);
      context.go('/bible/read');
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        Bleed(by: 16, child: DawnPageHeader(title: '${l10n.dayN(day.day)} – ${day.theme}')),
        if (day.isFallback) ...[
          Text(l10n.fallbackNotice, style: inter(13, color: JColors.textMuted, height: 1.45)),
          const SizedBox(height: 12),
        ],

        // 1. La Parole
        if (v != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: DawnCard(
              padding: const EdgeInsets.fromLTRB(16, 10, 8, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.menu_book_outlined, size: 18, color: JColors.amber),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.verseOfTheDay.toUpperCase(),
                          style: inter(12, weight: FontWeight.w700, letterSpacing: 1.4, color: JColors.amber),
                        ),
                      ),
                      _RoundIcon(
                        icon: Icons.copy_rounded,
                        tooltip: l10n.copy,
                        onTap: () async {
                          await Clipboard.setData(ClipboardData(text: '« ${v.text} » — $reference'));
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.copied)));
                          }
                        },
                      ),
                      const SizedBox(width: 6),
                      _RoundIcon(
                        icon: Icons.share_outlined,
                        tooltip: l10n.share,
                        onTap: () => showShareSheet(
                          context,
                          ShareContent(eyebrow: l10n.verseOfTheDay, body: v.text, reference: reference),
                        ),
                      ),
                      _StepCheck(done: done(DayStep.verse), onTap: toggle(DayStep.verse)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Text('« ${v.text} »', style: fraunces(19, weight: FontWeight.w600, height: 1.4)),
                  ),
                  const SizedBox(height: 8),
                  Text(reference, style: inter(14, color: JColors.textMuted)),
                ],
              ),
            ),
          ),

        // 2. La méditation
        _Section(
          icon: Icons.spa_outlined,
          label: l10n.meditation,
          done: done(DayStep.meditation),
          onCheck: toggle(DayStep.meditation),
          action: day.meditation.trim().isEmpty
              ? null
              : SpeakButton(id: 'combat:$combatId:${day.day}:meditation', text: day.meditation),
          child: Text(day.meditation, style: inter(15, height: 1.6)),
        ),

        // 3. La prière
        _Section(
          icon: Icons.front_hand_outlined,
          label: l10n.prayer,
          done: done(DayStep.prayer),
          onCheck: toggle(DayStep.prayer),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final part in PrayerPart.values)
                if ((day.prayer[part] ?? '').isNotEmpty) ...[
                  Text(
                    _partLabel(l10n, part).toUpperCase(),
                    style: inter(11, weight: FontWeight.w600, letterSpacing: 1.4, color: JColors.textMuted),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    day.prayer[part]!,
                    style: fraunces(17, weight: FontWeight.w400, height: 1.55).copyWith(fontStyle: FontStyle.italic),
                  ),
                  const SizedBox(height: 14),
                ],
            ],
          ),
        ),

        // Déclaration
        if (day.declaration.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 16),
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
                    const Icon(Icons.campaign_outlined, size: 20, color: JColors.amber),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(l10n.declaration, style: fraunces(18, color: JColors.amber)),
                    ),
                    _RoundIcon(
                      icon: Icons.share_outlined,
                      tooltip: l10n.share,
                      onTap: () => showShareSheet(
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
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(day.declaration, style: fraunces(19, height: 1.4)),
                ),
              ],
            ),
          ),

        // 4. L'action
        if (day.action.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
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
                    const Icon(Icons.check_box_outlined, size: 20, color: JColors.amber),
                    const SizedBox(width: 8),
                    Text(l10n.myTodayAction, style: fraunces(18, color: JColors.amber)),
                  ],
                ),
                const SizedBox(height: 10),
                Material(
                  color: JColors.background.withValues(alpha: 0.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: JColors.amberBorder),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: toggle(DayStep.action),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(6, 6, 14, 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Checkbox(
                            value: done(DayStep.action),
                            onChanged: editable ? (_) => toggle(DayStep.action)!() : null,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Text(day.action, style: inter(14.5, height: 1.5)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

        // Raccourcis
        const SizedBox(height: 4),
        Row(
          children: [
            if (v != null)
              _ShortcutTile(icon: Icons.menu_book_outlined, label: l10n.readBible, sub: reference, onTap: readBible),
            _ShortcutTile(
              icon: Icons.edit_note_rounded,
              label: l10n.takeNote,
              onTap: () => showJournalSheet(context, combatId, day: day.day),
            ),
            _ShortcutTile(
              icon: Icons.headphones_outlined,
              label: l10n.listenPrayer,
              onTap: () => context.push('/combat/$combatId/day/${day.day}/pray'),
            ),
            _ShortcutTile(
              icon: Icons.share_outlined,
              label: l10n.shareDay,
              onTap: () => showShareSheet(
                context,
                ShareContent(
                  eyebrow: l10n.shareEyebrowDeclaration,
                  body: day.declaration.isNotEmpty ? day.declaration : (v?.text ?? day.theme),
                  reference: day.theme,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({required this.icon, required this.tooltip, required this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      color: JColors.background.withValues(alpha: 0.6),
      shape: const CircleBorder(side: BorderSide(color: JColors.border)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox.square(dimension: 38, child: Icon(icon, size: 18)),
      ),
    ),
  );
}

/// Petite coche d'étape, dans l'en-tête d'une section.
class _StepCheck extends StatelessWidget {
  const _StepCheck({required this.done, required this.onTap});

  final bool done;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return IconButton(
      tooltip: done ? l10n.stepDone : l10n.markDone,
      onPressed: onTap,
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: Icon(
          done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
          key: ValueKey(done),
          color: done ? JColors.offlineGreen : JColors.textMuted,
        ),
      ),
    );
  }
}

class _ShortcutTile extends StatelessWidget {
  const _ShortcutTile({required this.icon, required this.label, required this.onTap, this.sub});

  final IconData icon;
  final String label;
  final String? sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Material(
        color: JColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: JColors.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: SizedBox(
            height: 84,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 24, color: JColors.amber),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: inter(11.5, weight: FontWeight.w500, height: 1.2),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

String _partLabel(L10n l10n, PrayerPart p) => switch (p) {
  PrayerPart.praise => l10n.prayerPraise,
  PrayerPart.repentance => l10n.prayerRepentance,
  PrayerPart.proclamation => l10n.prayerProclamation,
  PrayerPart.warfare => l10n.prayerWarfare,
  PrayerPart.thanksgiving => l10n.prayerThanksgiving,
};

class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.label,
    required this.done,
    required this.onCheck,
    required this.child,
    this.action,
  });

  final IconData icon;
  final String label;
  final bool done;
  final VoidCallback? onCheck;
  final Widget child;

  /// Bouton à côté du titre (« Écouter »).
  final Widget? action;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.fromLTRB(16, 6, 8, 14),
    decoration: BoxDecoration(
      color: JColors.surface,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: JColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 22, color: JColors.amber),
            const SizedBox(width: 8),
            Expanded(
              child: Text(label, style: fraunces(19, color: JColors.amber)),
            ),
            ?action,
            _StepCheck(done: done, onTap: onCheck),
          ],
        ),
        const SizedBox(height: 4),
        Padding(padding: const EdgeInsets.only(right: 8), child: child),
      ],
    ),
  );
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
