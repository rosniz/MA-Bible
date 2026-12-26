import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/language.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/dawn_scene.dart';
import '../../../l10n/app_localizations.dart';
import '../../prayer/prayer_audio.dart';
import '../../reminders/reminder_plan.dart';
import '../../reminders/reminders.dart';
import '../devotion_models.dart';
import '../devotion_settings.dart';
import '../my_songs.dart';
import 'my_songs_screen.dart';
import 'worship_widgets.dart';

/// « Mes rendez-vous avec Dieu » : le matin, le soir, la louange, le calendrier et les réglages.
class DevotionsScreen extends ConsumerWidget {
  const DevotionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final length = ref.watch(devotionLengthProvider);
    final voice = ref.watch(prayerVoiceProvider);
    final source = ref.watch(worshipSourceProvider);
    final reminders = ref.watch(devotionRemindersProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.devotionsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Text(l10n.devotionsSubtitle, style: inter(14, color: JColors.textMuted, height: 1.45)),
          const SizedBox(height: 16),
          const DevotionCard(slot: DevotionSlot.morning),
          const SizedBox(height: 12),
          const DevotionCard(slot: DevotionSlot.evening),
          const SizedBox(height: 12),
          const WorshipEntryCard(),
          const SizedBox(height: 16),
          const DevotionCalendar(),
          const SizedBox(height: 24),
          Text(l10n.settingsTitle, style: fraunces(22)),
          const SizedBox(height: 10),
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.devotionLength, style: inter(15, weight: FontWeight.w600)),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<DevotionLength>(
                    segments: [
                      ButtonSegment(value: DevotionLength.short, label: Text(l10n.devotionShort)),
                      ButtonSegment(value: DevotionLength.full, label: Text(l10n.devotionFull)),
                    ],
                    selected: {length},
                    onSelectionChanged: (s) => ref.read(devotionLengthProvider.notifier).set(s.first),
                  ),
                ),
                const SizedBox(height: 6),
                Text(l10n.devotionLengthHint, style: inter(12.5, color: JColors.textMuted)),
                const SizedBox(height: 16),
                Text(l10n.prayerVoice, style: inter(15, weight: FontWeight.w600)),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<PrayerVoice>(
                    segments: [
                      ButtonSegment(value: PrayerVoice.female, label: Text(l10n.voiceFemale)),
                      ButtonSegment(value: PrayerVoice.male, label: Text(l10n.voiceMale)),
                    ],
                    selected: {voice},
                    onSelectionChanged: (s) => ref.read(prayerVoiceProvider.notifier).set(s.first),
                  ),
                ),
              ],
            ),
          ),
          _Tile(
            icon: Icons.queue_music_rounded,
            title: l10n.worshipMusic,
            subtitle: switch (source.kind) {
              WorshipSourceKind.jericho => l10n.worshipMusicJericho,
              WorshipSourceKind.file => '${l10n.mySongs} · ${l10n.mySongsCount(ref.watch(mySongsProvider).length)}',
              WorshipSourceKind.link => source.link ?? l10n.myWorshipLink,
            },
            onTap: () => _pickMusic(context, ref),
          ),
          for (final slot in DevotionSlot.values)
            _ReminderRow(slot: slot, time: slot == DevotionSlot.morning ? reminders.morning : reminders.evening),
        ],
      ),
    );
  }

  Future<void> _pickMusic(BuildContext context, WidgetRef ref) async {
    final l10n = L10n.of(context);
    final setting = ref.read(worshipSourceProvider.notifier);
    final current = ref.read(worshipSourceProvider);
    final choice = await showModalBottomSheet<WorshipSourceKind>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
              child: Text(l10n.worshipMusicBody, style: inter(13.5, color: JColors.textMuted, height: 1.4)),
            ),
            for (final (kind, icon, title) in [
              (WorshipSourceKind.jericho, Icons.music_note_rounded, l10n.worshipMusicJericho),
              (WorshipSourceKind.file, Icons.library_music_rounded, l10n.worshipMusicFile),
              (WorshipSourceKind.link, Icons.link_rounded, l10n.worshipMusicLink),
            ])
              ListTile(
                leading: Icon(icon, color: JColors.amber),
                title: Text(title),
                trailing: current.kind == kind ? const Icon(Icons.check_rounded, color: JColors.amber) : null,
                onTap: () => Navigator.pop(ctx, kind),
              ),
          ],
        ),
      ),
    );
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case WorshipSourceKind.jericho:
        setting.useJericho();
      case WorshipSourceKind.file:
        setting.useMySongs();
        // Liste vide : on propose tout de suite de choisir des chants.
        if (ref.read(mySongsProvider).isEmpty) await pickMySongs(context, ref);
        if (context.mounted) await context.push('/my-songs');
      case WorshipSourceKind.link:
        final link = await _askLink(context, current.link);
        if (link != null && link.isNotEmpty) setting.useLink(link);
    }
  }

  Future<String?> _askLink(BuildContext context, String? initial) {
    final l10n = L10n.of(context);
    final controller = TextEditingController(text: initial ?? '');
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.worshipMusicLink, style: fraunces(21)),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.url,
          decoration: InputDecoration(hintText: 'https://youtube.com/…'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: () {
              final v = controller.text.trim();
              final uri = Uri.tryParse(v);
              Navigator.pop(ctx, uri != null && uri.hasScheme ? v : null);
            },
            child: Text(l10n.validate),
          ),
        ],
      ),
    );
  }
}

/// Carte d'un rendez-vous (matin ou soir), avec le thème du jour.
class DevotionCard extends ConsumerWidget {
  const DevotionCard({super.key, required this.slot, this.compact = false});

  final DevotionSlot slot;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final now = DateTime.now();
    final lang = ref.watch(appLocaleProvider).languageCode == 'en' ? 'en' : 'fr';
    final length = ref.watch(devotionLengthProvider);
    final done = ref.watch(devotionHistoryProvider).contains(DevotionHistory.key(now, slot));
    final morning = slot == DevotionSlot.morning;

    return Material(
      color: morning ? JColors.surface : const Color(0xFF10152F),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: morning ? JColors.amberBorder : const Color(0xFF2A3266)),
      ),
      child: InkWell(
        onTap: () => context.push('/devotion/${slot.name}'),
        child: Stack(
          children: [
            Positioned.fill(
              child: morning
                  ? const Align(
                      alignment: Alignment.centerRight,
                      child: FractionallySizedBox(widthFactor: 0.62, child: DawnIllustration(DawnArt.header)),
                    )
                  : const DevotionBackdrop(slot: DevotionSlot.evening),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(18, compact ? 14 : 18, 18, compact ? 14 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        morning ? Icons.wb_twilight_rounded : Icons.nights_stay_rounded,
                        color: JColors.amber,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n.minutesAbout(devotionMinutes(slot, length)),
                        style: inter(12.5, weight: FontWeight.w700, color: JColors.amber),
                      ),
                      if (done) ...[
                        const SizedBox(width: 8),
                        const Icon(Icons.check_circle_rounded, color: JColors.amber, size: 18),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  FractionallySizedBox(
                    widthFactor: 0.78,
                    alignment: Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(morning ? l10n.devotionMorning : l10n.devotionEvening, style: fraunces(compact ? 19 : 22)),
                        const SizedBox(height: 4),
                        Text(
                          devotionTheme(slot, now, lang),
                          style: inter(14, color: JColors.text, weight: FontWeight.w600),
                        ),
                        if (!compact) ...[
                          const SizedBox(height: 2),
                          Text(
                            morning ? l10n.devotionMorningBody : l10n.devotionEveningBody,
                            style: inter(13, color: JColors.textMuted, height: 1.4),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                    decoration: BoxDecoration(
                      color: done ? Colors.transparent : JColors.amber,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: JColors.amber),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          done ? Icons.replay_rounded : Icons.play_arrow_rounded,
                          size: 18,
                          color: done ? JColors.amber : JColors.onAmber,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          done ? l10n.devotionAgain : l10n.devotionStart,
                          style: inter(14, weight: FontWeight.w700, color: done ? JColors.amber : JColors.onAmber),
                        ),
                      ],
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

/// Entrée vers « Louange & Adoration ».
class WorshipEntryCard extends StatelessWidget {
  const WorshipEntryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return _Tile(
      icon: Icons.queue_music_rounded,
      title: l10n.worshipTitle,
      subtitle: l10n.worshipSubtitle,
      onTap: () => context.push('/worship'),
    );
  }
}

class _ReminderRow extends ConsumerWidget {
  const _ReminderRow({required this.slot, required this.time});

  final DevotionSlot slot;
  final ReminderTime? time;

  Future<void> _pick(BuildContext context, WidgetRef ref) async {
    final initial = time ?? (slot == DevotionSlot.morning ? (hour: 6, minute: 0) : (hour: 21, minute: 30));
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial.hour, minute: initial.minute),
    );
    if (picked == null || !context.mounted) return;
    await _set(context, ref, (hour: picked.hour, minute: picked.minute));
  }

  Future<void> _set(BuildContext context, WidgetRef ref, ReminderTime? t) async {
    if (t != null && !await ref.read(reminderServiceProvider).requestPermission()) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(L10n.of(context).reminderDenied)));
      }
      return;
    }
    ref.read(devotionRemindersProvider.notifier).set(slot, t);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final t = time;
    return _Card(
      padding: const EdgeInsets.fromLTRB(12, 4, 8, 4),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: _IconBox(slot == DevotionSlot.morning ? Icons.alarm_rounded : Icons.bedtime_outlined),
        title: Text(slot == DevotionSlot.morning ? l10n.reminderMorning : l10n.reminderEvening, style: fraunces(16.5)),
        subtitle: Text(
          t == null ? l10n.reminderOff : TimeOfDay(hour: t.hour, minute: t.minute).format(context),
          style: inter(13, color: t == null ? JColors.textMuted : JColors.amber),
        ),
        onTap: t == null ? null : () => _pick(context, ref),
        trailing: Switch(value: t != null, onChanged: (on) => on ? _pick(context, ref) : _set(context, ref, null)),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding = const EdgeInsets.all(16)});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: padding,
    decoration: BoxDecoration(
      color: JColors.surface,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: JColors.border),
    ),
    child: child,
  );
}

class _IconBox extends StatelessWidget {
  const _IconBox(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 44,
    height: 44,
    decoration: BoxDecoration(color: JColors.amberSurface, borderRadius: BorderRadius.circular(12)),
    child: Icon(icon, color: JColors.amber),
  );
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.title, required this.subtitle, required this.onTap});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => _Card(
    padding: EdgeInsets.zero,
    child: ListTile(
      contentPadding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
      leading: _IconBox(icon),
      title: Text(title, style: fraunces(16.5)),
      subtitle: Text(
        subtitle,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: inter(13, color: JColors.textMuted),
      ),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    ),
  );
}
