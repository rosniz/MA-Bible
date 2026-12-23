import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../../core/widgets/dawn_scene.dart';
import '../../../l10n/app_localizations.dart';
import '../../bible/bible_providers.dart';
import '../../share/share_card.dart';
import '../combat_providers.dart';
import '../data/combat_models.dart';
import 'combats_screen.dart';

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
    final openDays = c.days.where((d) => d.available && (d.completed || d.day < c.currentDay)).length;
    final engagement = openDays == 0 ? 100 : (c.daysCompleted * 100 / openDays).round().clamp(0, 100);

    return Scaffold(
      appBar: AppBar(
        actions: [
          if (c.isActive)
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert_rounded),
              onSelected: (v) => switch (v) {
                'abandon' => _abandon(context, ref, c),
                'victory' => _victory(context, ref, c),
                _ => null,
              },
              itemBuilder: (_) => [
                PopupMenuItem(value: 'victory', child: Text(l10n.wallFell)),
                PopupMenuItem(value: 'abandon', child: Text(l10n.abandon)),
              ],
            ),
        ],
      ),
      // L'action du jour reste toujours à portée de pouce.
      bottomNavigationBar: c.isActive
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: c.todayDone
                    ? OutlinedButton.icon(
                        onPressed: () => context.push('/combat/${c.id}/day/${c.currentDay}'),
                        icon: const Icon(Icons.check_circle_rounded, color: JColors.offlineGreen),
                        label: Text(l10n.todayDone),
                      )
                    : FilledButton.icon(
                        onPressed: () => context.push('/combat/${c.id}/day/${c.currentDay}'),
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: Text(l10n.startDayN(c.currentDay)),
                      ),
              ),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: () => ref.read(combatsProvider.notifier).refresh(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            Bleed(
              by: 16,
              child: DawnPageHeader(
                leading: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: JColors.amberSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: JColors.amberBorder),
                  ),
                  child: Icon(c.category.icon, size: 28, color: JColors.amber),
                ),
                eyebrow: c.category.label(l10n),
                title: c.title,
              ),
            ),
            if (c.intention.isNotEmpty) ...[_Intention(text: c.intention), const SizedBox(height: 14)],
            if (victory) ...[
              _VictoryBanner(combat: c),
              const SizedBox(height: 16),
            ] else ...[
              Row(
                children: [
                  _StatCard(
                    icon: Icons.calendar_month_outlined,
                    value: l10n.durationDays(c.durationDays),
                    label: l10n.statDuration,
                  ),
                  const SizedBox(width: 8),
                  _StatCard(
                    icon: Icons.event_available_outlined,
                    value: l10n.dayN(c.currentDay),
                    label: l10n.statOngoing,
                  ),
                  const SizedBox(width: 8),
                  _StatCard(icon: Icons.track_changes_rounded, value: '$engagement %', label: l10n.statEngagement),
                ],
              ),
              const SizedBox(height: 18),
            ],
            Row(
              children: [
                Expanded(child: Text(l10n.myProgress, style: fraunces(20))),
                Text(
                  l10n.daysProgress(victory ? c.durationDays : c.daysCompleted, c.durationDays),
                  style: inter(13, color: JColors.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 10),
            MiniWall(stones: c.durationDays, fallen: victory ? c.durationDays : c.daysCompleted, height: 26),
            if (c.isActive) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => context.push('/meditation/new?combat=${c.id}'),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(44)),
                icon: const Icon(Icons.headphones_outlined, size: 20),
                label: Text(l10n.meditateThisCombat),
              ),
            ],
            const SizedBox(height: 20),
            _CombatTabs(combat: c),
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

class _StatCard extends StatelessWidget {
  const _StatCard({required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: JColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: JColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 22, color: JColors.amber),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(value, maxLines: 1, style: fraunces(16, weight: FontWeight.w600)),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(label, maxLines: 1, style: inter(11, color: JColors.textMuted)),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// L'intention du combat, repliée sur trois lignes ; un toucher la déplie.
class _Intention extends StatefulWidget {
  const _Intention({required this.text});

  final String text;

  @override
  State<_Intention> createState() => _IntentionState();
}

class _IntentionState extends State<_Intention> {
  bool _open = false;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => setState(() => _open = !_open),
    child: AnimatedSize(
      duration: const Duration(milliseconds: 200),
      alignment: Alignment.topCenter,
      child: Text(
        widget.text,
        maxLines: _open ? null : 3,
        overflow: _open ? null : TextOverflow.ellipsis,
        style: inter(14, color: JColors.textMuted, height: 1.5),
      ),
    ),
  );
}

/// Onglets de la fiche : parcours des jours, versets clés, notes.
class _CombatTabs extends StatefulWidget {
  const _CombatTabs({required this.combat});

  final Combat combat;

  @override
  State<_CombatTabs> createState() => _CombatTabsState();
}

class _CombatTabsState extends State<_CombatTabs> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final tabs = [
      (Icons.format_list_bulleted_rounded, l10n.tabPath),
      (Icons.menu_book_outlined, l10n.tabVerses),
      (Icons.edit_note_rounded, l10n.tabNotes),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (final (i, (icon, label)) in tabs.indexed) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: Material(
                  color: _tab == i ? JColors.amber : JColors.surface,
                  shape: StadiumBorder(side: BorderSide(color: _tab == i ? JColors.amber : JColors.border)),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: () => setState(() => _tab = i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          children: [
                            Icon(icon, size: 17, color: _tab == i ? JColors.onAmber : JColors.text),
                            const SizedBox(width: 5),
                            Text(
                              label,
                              style: inter(
                                13,
                                weight: FontWeight.w600,
                                color: _tab == i ? JColors.onAmber : JColors.text,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),
        switch (_tab) {
          0 => _DaysTimeline(combat: widget.combat),
          1 => _KeyVerses(combat: widget.combat),
          _ => _JournalSection(combat: widget.combat),
        },
      ],
    );
  }
}

/// Le parcours : une ligne par jour, accompli, en cours ou à venir.
class _DaysTimeline extends StatefulWidget {
  const _DaysTimeline({required this.combat});

  final Combat combat;

  @override
  State<_DaysTimeline> createState() => _DaysTimelineState();
}

class _DaysTimelineState extends State<_DaysTimeline> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final c = widget.combat;
    // Par défaut : une semaine autour du jour en cours.
    final start = (c.currentDay - 3).clamp(1, (c.durationDays - 6).clamp(1, c.durationDays));
    final shown = _all ? c.days : c.days.where((d) => d.day >= start && d.day < start + 7).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(l10n.myPath(c.durationDays), style: fraunces(20))),
            if (c.durationDays > 7)
              TextButton(
                onPressed: () => setState(() => _all = !_all),
                child: Text(
                  _all ? l10n.showLess : l10n.seeAll,
                  style: inter(14, weight: FontWeight.w600, color: JColors.amber),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        for (final d in shown) _DayRow(combat: c, day: d),
      ],
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({required this.combat, required this.day});

  final Combat combat;
  final DaySummary day;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final c = combat;
    final d = day;
    final current = d.day == c.currentDay && c.isActive;
    final open = d.available && (c.isActive || d.theme != null);
    final title = d.theme == null || d.theme!.isEmpty ? l10n.dayN(d.day) : '${l10n.dayN(d.day)} – ${d.theme}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Center(
              child: d.completed
                  ? const CircleAvatar(
                      radius: 12,
                      backgroundColor: JColors.offlineGreen,
                      child: Icon(Icons.check_rounded, size: 16, color: JColors.background),
                    )
                  : Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: current ? JColors.amber : JColors.border, width: current ? 2 : 1.5),
                      ),
                      child: current
                          ? Center(
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: const BoxDecoration(color: JColors.amber, shape: BoxShape.circle),
                              ),
                            )
                          : null,
                    ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Material(
              color: current ? JColors.amberSurface : JColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: current ? JColors.amber : JColors.border),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: open ? () => context.push('/combat/${c.id}/day/${d.day}') : null,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: fraunces(
                            15,
                            weight: FontWeight.w600,
                            color: d.available ? JColors.text : JColors.textMuted,
                          ),
                        ),
                      ),
                      Icon(
                        open ? Icons.chevron_right_rounded : Icons.lock_outline_rounded,
                        size: open ? 22 : 16,
                        color: JColors.textMuted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Les versets des jours déjà ouverts.
class _KeyVerses extends ConsumerWidget {
  const _KeyVerses({required this.combat});

  final Combat combat;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final locale = Localizations.localeOf(context);
    final repo = ref.watch(bibleRepositoryProvider).value;
    final opened = combat.days.where((d) => d.available).toList();
    final cards = <Widget>[];
    for (final d in opened) {
      final day = ref.watch(combatDayProvider((combatId: combat.id, day: d.day))).value;
      final v = day?.verse;
      if (v == null) continue;
      cards.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: DawnCard(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            onTap: () {
              ref.read(readerPositionProvider.notifier).open(v.bookId, v.chapter);
              context.go('/bible/read');
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.dayN(d.day).toUpperCase(),
                  style: inter(11, weight: FontWeight.w700, letterSpacing: 1.4, color: JColors.amber),
                ),
                const SizedBox(height: 6),
                Text('« ${v.text} »', style: fraunces(16, weight: FontWeight.w600, height: 1.4)),
                const SizedBox(height: 6),
                Text(
                  '${repo?.book(v.bookId).name(locale) ?? ''} ${v.chapter}:${v.span}',
                  style: inter(13, color: JColors.textMuted),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (cards.isEmpty) {
      return Text(l10n.versesEmpty, style: inter(14, color: JColors.textMuted, height: 1.5));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: cards);
  }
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
