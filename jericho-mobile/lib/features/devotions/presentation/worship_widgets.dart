import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../../core/widgets/dawn_scene.dart';
import '../../../l10n/app_localizations.dart';
import '../devotion_models.dart';
import '../devotion_settings.dart';
import '../worship.dart';

const nightSky = Color(0xFF070A1C);

/// Où se place la lune du ciel du soir.
enum BackdropMoon {
  /// En haut à droite (carte du rendez-vous).
  corner,

  /// À droite du nom de l'étape, sous les pastilles : jamais sous le titre.
  session,

  /// Pas de lune (l'écran en montre déjà une).
  none,
}

/// Fond d'un rendez-vous : l'aube au matin, un ciel étoilé le soir.
class DevotionBackdrop extends StatelessWidget {
  const DevotionBackdrop({super.key, required this.slot, this.moon = BackdropMoon.corner});

  final DevotionSlot slot;
  final BackdropMoon moon;

  @override
  Widget build(BuildContext context) {
    if (slot == DevotionSlot.evening) return CustomPaint(painter: _NightSky(moon));
    return Stack(
      children: [
        const Positioned(left: 0, right: 0, top: 0, height: 320, child: DawnIllustration(DawnArt.panorama)),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [JColors.background.withValues(alpha: 0.55), JColors.background, JColors.background],
                stops: const [0, 0.42, 1],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NightSky extends CustomPainter {
  const _NightSky(this.moonAt);

  final BackdropMoon moonAt;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF141A3D), nightSky, nightSky],
          stops: [0, 0.5, 1],
        ).createShader(rect),
    );
    final moon = switch (moonAt) {
      BackdropMoon.corner => Offset(size.width * 0.8, size.height * 0.09),
      BackdropMoon.session => Offset(size.width - 44, 186),
      BackdropMoon.none => null,
    };
    if (moon != null) _paintMoon(canvas, size, moon);
    // Étoiles, toujours aux mêmes places.
    final rnd = Random(4);
    final star = Paint();
    for (var i = 0; i < 70; i++) {
      final p = Offset(rnd.nextDouble() * size.width, rnd.nextDouble() * size.height * 0.45);
      star.color = Colors.white.withValues(alpha: 0.15 + rnd.nextDouble() * 0.5);
      canvas.drawCircle(p, 0.6 + rnd.nextDouble() * 1.1, star);
    }
  }

  void _paintMoon(Canvas canvas, Size size, Offset moon) {
    canvas.drawCircle(
      moon,
      size.width * 0.45,
      Paint()
        ..shader = RadialGradient(colors: [const Color(0xFFBFC8FF).withValues(alpha: 0.13), const Color(0x00141A3D)])
            .createShader(Rect.fromCircle(center: moon, radius: size.width * 0.45)),
    );
    canvas.drawCircle(moon, 13, Paint()..color = const Color(0xFFF3EFE6).withValues(alpha: 0.85));
    canvas.drawCircle(moon.translate(6, -3), 11.5, Paint()..color = const Color(0xFF141A3D));
  }

  @override
  bool shouldRepaint(covariant _NightSky oldDelegate) => oldDelegate.moonAt != moonAt;
}

/// Lumière dorée qui respire.
class BreathingLight extends StatelessWidget {
  const BreathingLight({super.key, required this.animation, this.size = 100});

  final Animation<double> animation;
  final double size;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final v = Curves.easeInOut.transform(animation.value);
        return Center(
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  JColors.amber.withValues(alpha: 0.55 + 0.35 * v),
                  JColors.amber.withValues(alpha: 0.12 + 0.1 * v),
                  JColors.amber.withValues(alpha: 0),
                ],
                stops: [0, 0.35 + 0.15 * v, 1],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Trois points qui montent et descendent : la voix parle.
class SpeakingDots extends StatelessWidget {
  const SpeakingDots({super.key, required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 1.5),
              width: 4,
              height: 6 + 8 * ((sin(animation.value * pi * 6 + i * 1.3) + 1) / 2),
              decoration: BoxDecoration(color: JColors.amber, borderRadius: BorderRadius.circular(2)),
            ),
        ],
      ),
    );
  }
}

/// Bouton du volume de la musique.
class WorshipVolumeButton extends ConsumerWidget {
  const WorshipVolumeButton({super.key, required this.tooltip});

  final String tooltip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final music = ref.watch(worshipMusicProvider);
    return IconButton(
      tooltip: tooltip,
      icon: Icon(music.playing ? Icons.music_note_rounded : Icons.music_off_rounded),
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (ctx) => Consumer(
          builder: (ctx, ref, _) {
            final m = ref.watch(worshipMusicProvider);
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tooltip, style: fraunces(20)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.volume_down_rounded, color: JColors.textMuted),
                        Expanded(
                          child: Slider(
                            value: m.volume,
                            onChanged: (v) => ref.read(worshipMusicProvider.notifier).setVolume(v),
                          ),
                        ),
                        const Icon(Icons.volume_up_rounded, color: JColors.textMuted),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Minuterie sommeil : la musique s'éteint d'elle-même.
class SleepTimerPicker extends ConsumerWidget {
  const SleepTimerPicker({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final sleepAt = ref.watch(worshipMusicProvider).sleepAt;
    final music = ref.read(worshipMusicProvider.notifier);
    final left = sleepAt?.difference(DateTime.now());
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.bedtime_outlined, color: JColors.amber, size: 20),
            const SizedBox(width: 8),
            Text(label, style: inter(15, weight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (final m in const [15, 30, 45])
              ChoiceChip(
                label: Text(l10n.minutesShort(m)),
                selected: left != null && (left.inMinutes - m).abs() <= 1 && left.inMinutes <= m,
                onSelected: (_) => music.sleepIn(Duration(minutes: m)),
              ),
            ChoiceChip(
              label: Text(l10n.sleepTimerOff),
              selected: sleepAt == null,
              onSelected: (_) => music.sleepIn(null),
            ),
          ],
        ),
        if (sleepAt != null) ...[
          const SizedBox(height: 10),
          Text(
            l10n.sleepTimerAt(TimeOfDay.fromDateTime(sleepAt).format(context)),
            style: inter(13, color: JColors.textMuted),
          ),
        ],
      ],
    );
  }
}

/// Paroles d'un cantique ou texte d'un psaume.
class SongLyrics extends ConsumerWidget {
  const SongLyrics({super.key, required this.song});

  final WorshipSong song;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final psalm = song.isPsalm ? ref.watch(psalmTextProvider(song.id)).value : null;
    final lyric = fraunces(18, height: 1.5);
    final refrain = fraunces(18, height: 1.5, color: JColors.amber);
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      decoration: BoxDecoration(
        color: JColors.surface.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: JColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(song.isPsalm ? Icons.menu_book_rounded : Icons.queue_music_rounded, color: JColors.amber, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(song.title, style: fraunces(21))),
            ],
          ),
          const SizedBox(height: 4),
          Text(song.isPsalm ? (psalm?.reference ?? '') : song.author, style: inter(13, color: JColors.textMuted)),
          const SizedBox(height: 4),
          Text(song.isPsalm ? l10n.readOrPray : l10n.singAlong, style: inter(12.5, color: JColors.textMuted)),
          const SizedBox(height: 16),
          if (song.isPsalm)
            for (final v in psalm?.verses ?? const <String>[])
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(v, style: lyric),
              )
          else ...[
            if (song.refrain.isNotEmpty) ...[Text(song.refrain.join('\n'), style: refrain), const SizedBox(height: 16)],
            for (final (i, stanza) in song.stanzas.indexed) ...[
              Text(
                '${i + 1}.',
                style: inter(13, weight: FontWeight.w700, color: JColors.textMuted),
              ),
              const SizedBox(height: 4),
              Text(stanza.join('\n'), style: lyric),
              if (song.refrain.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.refrainLabel,
                  style: inter(13, weight: FontWeight.w600, color: JColors.amber),
                ),
              ],
              const SizedBox(height: 16),
            ],
          ],
        ],
      ),
    );
  }
}

/// Les rendez-vous des dernières semaines : un point doré le matin, bleu le soir.
class DevotionCalendar extends ConsumerWidget {
  const DevotionCalendar({super.key, this.weeks = 5});

  final int weeks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final history = ref.watch(devotionHistoryProvider);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // On commence un lundi.
    final start = today.subtract(Duration(days: today.weekday - 1 + (weeks - 1) * 7));
    final locale = Localizations.localeOf(context).languageCode;
    const fr = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
    const en = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final letters = locale == 'en' ? en : fr;
    final count = history.where((k) => k.compareTo(devotionDay(start)) >= 0).length;

    Widget dot(bool on, Color color) => Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(shape: BoxShape.circle, color: on ? color : JColors.border),
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: JColors.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: JColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.devotionCalendarTitle, style: fraunces(18)),
          const SizedBox(height: 2),
          Text(l10n.devotionCalendarCount(count, weeks), style: inter(13, color: JColors.textMuted)),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final l in letters)
                Expanded(
                  child: Text(
                    l,
                    textAlign: TextAlign.center,
                    style: inter(12, weight: FontWeight.w600, color: JColors.textMuted),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          for (var w = 0; w < weeks; w++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  for (var d = 0; d < 7; d++)
                    Expanded(
                      child: Builder(
                        builder: (context) {
                          final day = start.add(Duration(days: w * 7 + d));
                          final future = day.isAfter(today);
                          final isToday = day == today;
                          return Opacity(
                            opacity: future ? 0.3 : 1,
                            child: Column(
                              children: [
                                Text(
                                  '${day.day}',
                                  style: inter(
                                    12.5,
                                    weight: isToday ? FontWeight.w800 : FontWeight.w500,
                                    color: isToday ? JColors.amber : JColors.text,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    dot(
                                      history.contains(DevotionHistory.key(day, DevotionSlot.morning)),
                                      JColors.amber,
                                    ),
                                    const SizedBox(width: 3),
                                    dot(
                                      history.contains(DevotionHistory.key(day, DevotionSlot.evening)),
                                      const Color(0xFF8FA3FF),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              dot(true, JColors.amber),
              const SizedBox(width: 6),
              Text(l10n.morning, style: inter(12, color: JColors.textMuted)),
              const SizedBox(width: 16),
              dot(true, const Color(0xFF8FA3FF)),
              const SizedBox(width: 6),
              Text(l10n.evening, style: inter(12, color: JColors.textMuted)),
            ],
          ),
        ],
      ),
    );
  }
}
