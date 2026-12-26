import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../worship.dart';
import 'worship_widgets.dart';

String worshipTrackName(L10n l10n, WorshipTrack t) => switch (t) {
  WorshipTrack.praise => l10n.trackPraise,
  WorshipTrack.adoration => l10n.trackAdoration,
  WorshipTrack.thanks => l10n.trackThanks,
  WorshipTrack.presence => l10n.trackPresence,
  WorshipTrack.dawn => l10n.ambienceDawn,
  WorshipTrack.organ => l10n.ambienceOrgan,
  WorshipTrack.breeze => l10n.ambienceBreeze,
};

String worshipCategoryName(L10n l10n, String c) => switch (c) {
  'praise' => l10n.trackPraise,
  'adoration' => l10n.trackAdoration,
  'thanks' => l10n.trackThanks,
  'presence' => l10n.trackPresence,
  _ => l10n.worshipEvening,
};

/// « Louange & Adoration » : les instrumentaux de Jéricho, les cantiques et les psaumes.
class WorshipScreen extends ConsumerStatefulWidget {
  const WorshipScreen({super.key});

  @override
  ConsumerState<WorshipScreen> createState() => _WorshipScreenState();
}

class _WorshipScreenState extends ConsumerState<WorshipScreen> {
  late final WorshipMusic _music = ref.read(worshipMusicProvider.notifier);

  @override
  void dispose() {
    // En quittant, la musique se tait, sauf minuterie sommeil.
    _music.leave();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final music = ref.watch(worshipMusicProvider);
    final songs = ref.watch(worshipSongsProvider).value ?? const <WorshipSong>[];
    final categories = ['praise', 'adoration', 'thanks', 'presence', 'evening'];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.worshipTitle)),
      bottomNavigationBar: music.playing || music.sleepAt != null ? const _MiniPlayer() : null,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Text(l10n.worshipIntro, style: inter(14, color: JColors.textMuted, height: 1.45)),
          const SizedBox(height: 18),
          Text(l10n.worshipInstrumentals, style: fraunces(21)),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.3,
            children: [
              for (final t in WorshipTrack.values)
                _TrackTile(
                  track: t,
                  label: worshipTrackName(l10n, t),
                  playing: music.playing && music.track == t,
                  onTap: () => music.playing && music.track == t ? _music.stop() : _music.playTrack(t),
                ),
            ],
          ),
          for (final c in categories)
            if (songs.any((s) => s.category == c)) ...[
              const SizedBox(height: 22),
              Text(worshipCategoryName(l10n, c), style: fraunces(21)),
              const SizedBox(height: 8),
              for (final s in songs.where((s) => s.category == c))
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  color: JColors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: JColors.border),
                  ),
                  child: ListTile(
                    leading: Icon(
                      s.isPsalm ? Icons.menu_book_rounded : Icons.queue_music_rounded,
                      color: JColors.amber,
                    ),
                    title: Text(s.title, style: inter(15, weight: FontWeight.w600)),
                    subtitle: Text(
                      s.isPsalm ? l10n.psalmLabel : s.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: inter(12.5, color: JColors.textMuted),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/worship/song/${s.id}'),
                  ),
                ),
            ],
        ],
      ),
    );
  }
}

class _TrackTile extends StatelessWidget {
  const _TrackTile({required this.track, required this.label, required this.playing, required this.onTap});

  final WorshipTrack track;
  final String label;
  final bool playing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: playing ? JColors.amberSurface : JColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: playing ? JColors.amber : JColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              Icon(playing ? Icons.pause_circle_filled_rounded : track.icon, color: JColors.amber, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: inter(13, weight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniPlayer extends ConsumerWidget {
  const _MiniPlayer();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final music = ref.watch(worshipMusicProvider);
    final track = music.track;
    return Container(
      decoration: const BoxDecoration(
        color: JColors.navBar,
        border: Border(top: BorderSide(color: JColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: Row(
            children: [
              const Icon(Icons.graphic_eq_rounded, color: JColors.amber),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      track == null ? l10n.worshipTitle : worshipTrackName(l10n, track),
                      style: inter(14, weight: FontWeight.w600),
                    ),
                    if (music.sleepAt != null)
                      Text(
                        l10n.sleepTimerAt(TimeOfDay.fromDateTime(music.sleepAt!).format(context)),
                        style: inter(12, color: JColors.textMuted),
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.sleepTimer,
                icon: Icon(Icons.bedtime_outlined, color: music.sleepAt != null ? JColors.amber : null),
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  showDragHandle: true,
                  builder: (_) => SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      child: SleepTimerPicker(label: l10n.sleepTimer),
                    ),
                  ),
                ),
              ),
              WorshipVolumeButton(tooltip: l10n.musicVolume),
              IconButton(
                tooltip: l10n.stopMusic,
                icon: const Icon(Icons.stop_rounded),
                onPressed: () => ref.read(worshipMusicProvider.notifier).stop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Un cantique ou un psaume, avec son instrumental.
class WorshipSongScreen extends ConsumerStatefulWidget {
  const WorshipSongScreen({super.key, required this.songId});

  final String songId;

  @override
  ConsumerState<WorshipSongScreen> createState() => _WorshipSongScreenState();
}

class _WorshipSongScreenState extends ConsumerState<WorshipSongScreen> {
  @override
  void initState() {
    super.initState();
    ref.read(worshipSongProvider(widget.songId).future).then((s) {
      if (s != null && mounted) ref.read(worshipMusicProvider.notifier).playTrack(s.track);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final song = ref.watch(worshipSongProvider(widget.songId)).value;
    final music = ref.watch(worshipMusicProvider);
    return Scaffold(
      appBar: AppBar(actions: [WorshipVolumeButton(tooltip: l10n.musicVolume)]),
      bottomNavigationBar: song == null
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(20, 6, 20, 12),
              child: OutlinedButton.icon(
                onPressed: () => music.playing
                    ? ref.read(worshipMusicProvider.notifier).stop()
                    : ref.read(worshipMusicProvider.notifier).playTrack(song.track),
                icon: Icon(music.playing ? Icons.stop_rounded : Icons.play_arrow_rounded),
                label: Text(
                  music.playing ? l10n.stopMusic : '${l10n.playMusic} · ${worshipTrackName(l10n, song.track)}',
                ),
              ),
            ),
      body: song == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [SongLyrics(song: song)],
            ),
    );
  }
}
