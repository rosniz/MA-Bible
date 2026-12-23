import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../../core/widgets/dawn_scene.dart';
import '../../../l10n/app_localizations.dart';
import '../../share/share_card.dart';
import '../combat_providers.dart';
import '../data/combat_models.dart';
import 'wall_widget.dart';

class CombatScreen extends ConsumerWidget {
  const CombatScreen({super.key, required this.combatId});

  final int combatId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final combat = ref.watch(combatProvider(combatId));
    final loading = ref.watch(combatsProvider).isLoading;

    if (combat == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: loading ? const CircularProgressIndicator() : Text(l10n.loadError)),
      );
    }
    final c = combat;
    final victory = c.status == CombatStatus.victory;

    return Scaffold(
      appBar: AppBar(
        actions: [
          if (c.isActive)
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert_rounded),
              onSelected: (v) => v == 'abandon' ? _abandon(context, ref, c) : null,
              itemBuilder: (_) => [PopupMenuItem(value: 'abandon', child: Text(l10n.abandon))],
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(combatsProvider.notifier).refresh(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
          children: [
            Bleed(
              child: DawnPageHeader(
                leading: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: JColors.amberSurface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: JColors.amberBorder),
                  ),
                  child: Icon(c.category.icon, size: 32, color: JColors.amber),
                ),
                eyebrow: c.category.label(l10n),
                title: c.title,
              ),
            ),
            if (c.intention.isNotEmpty) ...[
              Text(c.intention, style: inter(14, color: JColors.textMuted, height: 1.5)),
              const SizedBox(height: 12),
            ],
            JerichoWall(
              stones: c.durationDays,
              fallen: victory ? c.durationDays : c.daysCompleted,
              seed: c.id,
              height: 190,
            ),
            const SizedBox(height: 16),
            if (victory)
              _VictoryBanner(combat: c)
            else
              Row(
                children: [
                  _Stat(value: '${c.currentDay}/${c.durationDays}', label: l10n.statDay),
                  _Stat(value: '${c.daysCompleted}', label: l10n.statStones),
                  _Stat(value: '${c.streak}', label: l10n.statStreak),
                ],
              ),
            if (c.isActive) ...[
              const SizedBox(height: 20),
              if (c.todayDone)
                OutlinedButton.icon(
                  onPressed: () => context.push('/combat/${c.id}/day/${c.currentDay}'),
                  icon: const Icon(Icons.check_circle_rounded, color: JColors.offlineGreen),
                  label: Text(l10n.todayDone),
                )
              else
                FilledButton.icon(
                  onPressed: () => context.push('/combat/${c.id}/day/${c.currentDay}'),
                  icon: const Icon(Icons.local_fire_department_rounded),
                  label: Text(l10n.prayToday),
                ),
            ],
            if (c.isActive) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => context.push('/meditation/new?combat=${c.id}'),
                icon: const Icon(Icons.auto_awesome_outlined),
                label: Text(l10n.meditateThisCombat),
              ),
            ],
            const SizedBox(height: 28),
            _DaysPath(combat: c),
            const SizedBox(height: 28),
            _JournalSection(combat: c),
            if (c.isActive) ...[
              const SizedBox(height: 32),
              OutlinedButton.icon(
                onPressed: () => _victory(context, ref, c),
                icon: const Icon(Icons.emoji_events_rounded),
                label: Text(l10n.wallFell),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _abandon(BuildContext context, WidgetRef ref, Combat c) async {
    final l10n = L10n.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(l10n.abandonConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.abandon)),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      await ref.read(combatsProvider.notifier).abandon(c.id);
      if (context.mounted) context.pop();
    } catch (_) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.networkError)));
    }
  }

  Future<void> _victory(BuildContext context, WidgetRef ref, Combat c) async {
    final l10n = L10n.of(context);
    final testimony = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _VictorySheet(),
    );
    if (testimony == null || !context.mounted) return;
    try {
      await ref.read(combatsProvider.notifier).victory(c.id, testimony);
    } catch (_) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.networkError)));
    }
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(value, style: fraunces(24)),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: inter(12, color: JColors.textMuted),
        ),
      ],
    ),
  );
}

class _VictoryBanner extends StatelessWidget {
  const _VictoryBanner({required this.combat});

  final Combat combat;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final date = combat.victoryAt == null
        ? ''
        : DateFormat.yMMMMd(Localizations.localeOf(context).toLanguageTag()).format(combat.victoryAt!);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: JColors.amberSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: JColors.amberBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 180,
            child: Stack(
              children: [
                const Positioned.fill(child: DawnIllustration(DawnArt.victory)),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 18,
                  child: Column(
                    children: [
                      const Icon(Icons.emoji_events_rounded, color: JColors.amber, size: 34),
                      const SizedBox(height: 4),
                      Text(l10n.victoryTitle, textAlign: TextAlign.center, style: fraunces(30)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 6),
                Text(l10n.victoryOn(date), style: inter(13, color: JColors.textMuted)),
                if (combat.testimony.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text('« ${combat.testimony} »', style: fraunces(17, weight: FontWeight.w400, height: 1.5)),
                ],
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: () => showShareSheet(
                    context,
                    ShareContent(
                      eyebrow: l10n.shareEyebrowVictory,
                      headline: l10n.victoryShareHeadline(combat.durationDays),
                      body: combat.testimony.isNotEmpty ? combat.testimony : l10n.victoryShareBody,
                      reference: combat.title,
                      wall: (stones: combat.durationDays, seed: combat.id),
                    ),
                  ),
                  icon: const Icon(Icons.ios_share_rounded, size: 18),
                  label: Text(
                    l10n.shareVictory,
                    style: inter(14, weight: FontWeight.w600, color: JColors.amber),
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

/// Le chemin des jours : accompli, disponible, ou à venir.
class _DaysPath extends StatelessWidget {
  const _DaysPath({required this.combat});

  final Combat combat;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final c = combat;
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final d in c.days)
          Tooltip(
            message: d.theme ?? (d.available ? l10n.dayN(d.day) : l10n.dayLocked),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: d.available && (c.isActive || d.theme != null)
                  ? () => context.push('/combat/${c.id}/day/${d.day}')
                  : null,
              child: Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: d.completed ? JColors.amber : (d.available ? JColors.surfaceHigh : Colors.transparent),
                  border: Border.all(
                    color: d.day == c.currentDay && c.isActive
                        ? JColors.amber
                        : (d.available ? JColors.border : JColors.border.withValues(alpha: 0.4)),
                    width: d.day == c.currentDay && c.isActive ? 2 : 1,
                  ),
                ),
                child: d.completed
                    ? const Icon(Icons.check_rounded, size: 18, color: JColors.onAmber)
                    : Text(
                        '${d.day}',
                        style: inter(
                          13,
                          weight: FontWeight.w600,
                          color: d.available ? JColors.text : JColors.textMuted.withValues(alpha: 0.5),
                        ),
                      ),
              ),
            ),
          ),
      ],
    );
  }
}

class _JournalSection extends ConsumerWidget {
  const _JournalSection({required this.combat});

  final Combat combat;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final entries = ref.watch(journalProvider(combat.id));
    final list = entries.value ?? const <JournalEntry>[];
    final dateFmt = DateFormat.MMMd(Localizations.localeOf(context).toLanguageTag());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.journal.toUpperCase(),
                style: inter(11, weight: FontWeight.w600, letterSpacing: 1.4, color: JColors.amber),
              ),
            ),
            if (combat.isActive)
              IconButton(
                tooltip: l10n.journalAdd,
                icon: const Icon(Icons.add_rounded),
                onPressed: () => showJournalSheet(context, combat.id, day: combat.currentDay),
              ),
          ],
        ),
        if (list.isEmpty && !entries.isLoading)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(l10n.journalEmpty, style: inter(14, color: JColors.textMuted, height: 1.5)),
          ),
        for (final e in list)
          Dismissible(
            key: ValueKey(e.id),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 16),
              child: const Icon(Icons.delete_outline_rounded),
            ),
            confirmDismiss: (_) async {
              try {
                await ref.read(journalProvider(combat.id).notifier).remove(e.id);
                return true;
              } catch (_) {
                return false;
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(_kindIcon(e.kind), size: 18, color: JColors.amber),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(e.text, style: inter(15, height: 1.45)),
                        const SizedBox(height: 4),
                        Text(
                          [
                            _kindLabel(l10n, e.kind),
                            if (e.dayNumber != null) l10n.dayN(e.dayNumber!),
                            dateFmt.format(e.createdAt),
                          ].join(' · '),
                          style: inter(12, color: JColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

IconData _kindIcon(JournalKind k) => switch (k) {
  JournalKind.sign => Icons.visibility_rounded,
  JournalKind.progress => Icons.trending_up_rounded,
  JournalKind.note => Icons.edit_note_rounded,
};

String _kindLabel(L10n l10n, JournalKind k) => switch (k) {
  JournalKind.sign => l10n.kindSign,
  JournalKind.progress => l10n.kindProgress,
  JournalKind.note => l10n.kindNote,
};

Future<void> showJournalSheet(BuildContext context, int combatId, {int? day}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _JournalSheet(combatId: combatId, day: day),
);

class _JournalSheet extends ConsumerStatefulWidget {
  const _JournalSheet({required this.combatId, this.day});

  final int combatId;
  final int? day;

  @override
  ConsumerState<_JournalSheet> createState() => _JournalSheetState();
}

class _JournalSheetState extends ConsumerState<_JournalSheet> {
  final _text = TextEditingController();
  JournalKind _kind = JournalKind.sign;
  bool _busy = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = L10n.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(journalProvider(widget.combatId).notifier).add(_kind, _text.text, day: widget.day);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.networkError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.journalAdd, style: fraunces(22)),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            children: [
              for (final k in JournalKind.values)
                ChoiceChip(
                  avatar: Icon(_kindIcon(k), size: 16),
                  label: Text(_kindLabel(l10n, k)),
                  selected: _kind == k,
                  onSelected: (_) => setState(() => _kind = k),
                ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _text,
            autofocus: true,
            minLines: 3,
            maxLines: 8,
            maxLength: 4000,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(hintText: l10n.journalHint),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          FilledButton(onPressed: _busy || _text.text.trim().isEmpty ? null : _save, child: Text(l10n.save)),
        ],
      ),
    );
  }
}

class _VictorySheet extends StatefulWidget {
  const _VictorySheet();

  @override
  State<_VictorySheet> createState() => _VictorySheetState();
}

class _VictorySheetState extends State<_VictorySheet> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.emoji_events_rounded, color: JColors.amber, size: 40),
          const SizedBox(height: 12),
          Text(l10n.victoryTitle, textAlign: TextAlign.center, style: fraunces(24)),
          const SizedBox(height: 8),
          Text(
            l10n.victoryBody,
            textAlign: TextAlign.center,
            style: inter(14, color: JColors.textMuted, height: 1.5),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _text,
            minLines: 3,
            maxLines: 8,
            maxLength: 4000,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(hintText: l10n.testimonyHint),
          ),
          const SizedBox(height: 8),
          FilledButton(onPressed: () => Navigator.pop(context, _text.text), child: Text(l10n.proclaimVictory)),
        ],
      ),
    );
  }
}
