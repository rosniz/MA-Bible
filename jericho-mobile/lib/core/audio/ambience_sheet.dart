import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme.dart';
import 'ambience.dart';

/// Choix de l'ambiance musicale : morceau, marche ou arrêt, volume.
Future<void> showAmbienceSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  backgroundColor: JColors.surface,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (_) => const _AmbienceSheet(),
);

class _AmbienceSheet extends ConsumerWidget {
  const _AmbienceSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final s = ref.watch(ambienceProvider);
    final ambience = ref.read(ambienceProvider.notifier);
    final tracks = [
      (AmbienceTrack.dawn, Icons.wb_twilight_rounded, l10n.ambienceDawn, l10n.ambienceDawnBody),
      (AmbienceTrack.organ, Icons.church_outlined, l10n.ambienceOrgan, l10n.ambienceOrganBody),
      (AmbienceTrack.breeze, Icons.air_rounded, l10n.ambienceBreeze, l10n.ambienceBreezeBody),
    ];

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.ambience, style: fraunces(24)),
            const SizedBox(height: 4),
            Text(l10n.ambienceHint, style: inter(13.5, color: JColors.textMuted, height: 1.4)),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.ambiencePlay, style: inter(15, weight: FontWeight.w600)),
              value: s.playing,
              onChanged: (_) => ambience.toggle(),
            ),
            for (final (track, icon, title, body) in tracks)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _TrackTile(
                  icon: icon,
                  title: title,
                  body: body,
                  selected: s.track == track,
                  playing: s.playing && s.track == track,
                  onTap: () => ambience.play(track),
                ),
              ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.volume_down_rounded, color: JColors.textMuted, semanticLabel: l10n.volume),
                Expanded(
                  child: Slider(
                    value: s.volume,
                    min: 0.05,
                    onChanged: ambience.setVolume,
                    activeColor: JColors.amber,
                    inactiveColor: JColors.border,
                  ),
                ),
                const Icon(Icons.volume_up_rounded, color: JColors.textMuted),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TrackTile extends StatelessWidget {
  const _TrackTile({
    required this.icon,
    required this.title,
    required this.body,
    required this.selected,
    required this.playing,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String body;
  final bool selected;
  final bool playing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: Material(
      color: selected ? JColors.amberSurface : JColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: selected ? JColors.amberBorder : JColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(icon, color: selected ? JColors.amber : JColors.textMuted),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: inter(15, weight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(body, style: inter(12.5, color: JColors.textMuted)),
                  ],
                ),
              ),
              if (playing) const Icon(Icons.graphic_eq_rounded, color: JColors.amber),
            ],
          ),
        ),
      ),
    ),
  );
}
