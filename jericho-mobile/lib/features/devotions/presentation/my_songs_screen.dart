import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../devotion_settings.dart';
import '../my_songs.dart';
import '../worship.dart';
import 'worship_screen.dart';

/// Choisit des chants dans le téléphone et les copie dans Jéricho.
/// Rend false si la personne n'a rien choisi.
Future<bool> pickMySongs(BuildContext context, WidgetRef ref) async {
  final l10n = L10n.of(context);
  final files = await FilePicker.pickFiles(type: FileType.audio);
  final picked = [
    for (final f in files)
      if (f.path != null) (path: f.path!, name: f.name),
  ];
  if (picked.isEmpty || !context.mounted) return false;
  final messenger = ScaffoldMessenger.of(context)
    ..showSnackBar(SnackBar(content: Text(l10n.mySongsAdding), duration: const Duration(seconds: 30)));
  final added = await ref.read(mySongsProvider.notifier).add(picked);
  // Les copies faites par le sélecteur ne servent plus.
  await FilePicker.clearTemporaryFiles();
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(l10n.mySongsAdded(added))));
  return true;
}

/// « Mes chants » : les chants de louange du téléphone de la personne.
class MySongsScreen extends ConsumerStatefulWidget {
  const MySongsScreen({super.key});

  @override
  ConsumerState<MySongsScreen> createState() => _MySongsScreenState();
}

class _MySongsScreenState extends ConsumerState<MySongsScreen> {
  late final WorshipMusic _music = ref.read(worshipMusicProvider.notifier);

  /// La musique lancée ici s'arrête en sortant ; celle lancée avant continue.
  bool _started = false;

  @override
  void dispose() {
    if (_started) _music.leave();
    super.dispose();
  }

  void _play(List<MySong> songs, int index) {
    _started = true;
    _music.playList([for (final s in songs) s.path], index);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final songs = ref.watch(mySongsProvider);
    final music = ref.watch(worshipMusicProvider);
    final source = ref.watch(worshipSourceProvider);
    final forDevotions = source.kind == WorshipSourceKind.file;

    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.mySongsIntro, style: inter(14, color: JColors.textMuted, height: 1.45)),
        const SizedBox(height: 14),
        Card(
          margin: EdgeInsets.zero,
          color: JColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: forDevotions ? JColors.amberBorder : JColors.border),
          ),
          child: SwitchListTile(
            value: forDevotions,
            onChanged: (on) {
              final setting = ref.read(worshipSourceProvider.notifier);
              on ? setting.useMySongs() : setting.useJericho();
            },
            title: Text(l10n.mySongsForDevotions, style: inter(15, weight: FontWeight.w600)),
            subtitle: Text(l10n.mySongsForDevotionsHint, style: inter(12.5, color: JColors.textMuted)),
          ),
        ),
        if (songs.isNotEmpty) ...[
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(child: Text(l10n.mySongsCount(songs.length), style: fraunces(20))),
              TextButton.icon(
                onPressed: () => _play(songs, 0),
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(l10n.mySongsPlayAll),
              ),
            ],
          ),
          if (songs.length > 1)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(l10n.mySongsReorderHint, style: inter(12.5, color: JColors.textMuted)),
            ),
        ],
      ],
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.mySongs)),
      bottomNavigationBar: music.playing || music.sleepAt != null ? const WorshipMiniPlayer() : null,
      floatingActionButton: songs.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => pickMySongs(context, ref),
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.mySongsAdd),
            ),
      body: songs.isEmpty
          ? ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                header,
                const SizedBox(height: 48),
                const Icon(Icons.library_music_rounded, size: 56, color: JColors.amber),
                const SizedBox(height: 14),
                Text(
                  l10n.mySongsEmpty,
                  textAlign: TextAlign.center,
                  style: inter(15, color: JColors.textMuted, height: 1.45),
                ),
                const SizedBox(height: 20),
                Center(
                  child: FilledButton.icon(
                    onPressed: () => pickMySongs(context, ref),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(l10n.mySongsAdd),
                  ),
                ),
              ],
            )
          : ReorderableListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
              header: header,
              itemCount: songs.length,
              onReorderItem: (from, to) => ref.read(mySongsProvider.notifier).move(from, to),
              itemBuilder: (context, i) {
                final song = songs[i];
                final playing = music.playing && music.file == song.path;
                return Card(
                  key: ValueKey(song.id),
                  margin: const EdgeInsets.only(bottom: 8),
                  color: playing ? JColors.amberSurface : JColors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: playing ? JColors.amber : JColors.border),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.only(left: 6, right: 4),
                    leading: IconButton(
                      tooltip: playing ? l10n.stopMusic : l10n.playMusic,
                      icon: Icon(
                        playing ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded,
                        color: JColors.amber,
                        size: 34,
                      ),
                      onPressed: () => playing ? _music.stop() : _play(songs, i),
                    ),
                    title: Text(
                      song.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: inter(15, weight: FontWeight.w600),
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (v) => v == 'rename' ? _rename(song) : _remove(song),
                      itemBuilder: (_) => [
                        PopupMenuItem(value: 'rename', child: Text(l10n.mySongRename)),
                        PopupMenuItem(value: 'remove', child: Text(l10n.mySongRemove)),
                      ],
                    ),
                    onTap: () => playing ? _music.stop() : _play(songs, i),
                  ),
                );
              },
            ),
    );
  }

  Future<void> _rename(MySong song) async {
    final title = await showDialog<String>(
      context: context,
      builder: (_) => _RenameDialog(initial: song.title),
    );
    if (title != null) ref.read(mySongsProvider.notifier).rename(song.id, title);
  }

  Future<void> _remove(MySong song) async {
    final l10n = L10n.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.mySongRemoveTitle(song.title), style: fraunces(21)),
        content: Text(l10n.mySongRemoveBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.mySongRemove)),
        ],
      ),
    );
    if (ok != true) return;
    if (ref.read(worshipMusicProvider).file == song.path) await _music.stop();
    await ref.read(mySongsProvider.notifier).remove(song.id);
  }
}

/// Renommer un chant : la boîte garde son champ jusqu'à sa disparition complète.
class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.initial});

  final String initial;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return AlertDialog(
      title: Text(l10n.mySongRename, style: fraunces(21)),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(onPressed: () => Navigator.pop(context, _controller.text), child: Text(l10n.validate)),
      ],
    );
  }
}
