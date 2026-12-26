import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/audio/ambience.dart';
import '../../core/audio/ambience_sheet.dart';
import '../../core/theme.dart';
import '../../core/widgets/dawn_scene.dart';
import '../../l10n/app_localizations.dart';
import '../combats/combat_providers.dart';
import '../combats/data/combat_models.dart';
import 'prayer_audio.dart';

/// Prier les yeux fermés : la prière du jour est lue par une voix posée,
/// sur fond d'aube, avec le déroulé des parties. La lecture continue écran éteint et se pilote
/// depuis l'écran verrouillé. À la fin, l'étape « Prier » est cochée.
class PrayerScreen extends ConsumerStatefulWidget {
  const PrayerScreen({super.key, required this.combatId, required this.day});

  final int combatId;
  final int day;

  @override
  ConsumerState<PrayerScreen> createState() => _PrayerScreenState();
}

enum _Phase { loading, ready, finished, error }

class _PrayerScreenState extends ConsumerState<PrayerScreen> with SingleTickerProviderStateMixin {
  final _player = AudioPlayer();
  late final _breath = AnimationController(vsync: this, duration: const Duration(seconds: 5))..repeat(reverse: true);
  final _subs = <StreamSubscription<Object?>>[];
  late final Ambience _ambience = ref.read(ambienceProvider.notifier);

  _Phase _phase = _Phase.loading;
  PrayerRecording? _recording;
  Duration _position = Duration.zero;
  bool _playing = false;
  double _speed = 1.0;
  double? _drag;

  DayKey get _key => (combatId: widget.combatId, day: widget.day);

  @override
  void initState() {
    super.initState();
    // La musique d'ambiance continue écran éteint, avec la prière ; elle s'arrête en quittant.
    _ambience.hold();
    _subs
      ..add(_player.positionStream.listen((p) => setState(() => _position = p)))
      ..add(
        _player.playerStateStream.listen((s) {
          setState(() => _playing = s.playing);
          if (s.processingState == ProcessingState.completed) _finish();
        }),
      );
    _load();
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    _player.dispose();
    _breath.dispose();
    _ambience
      ..release()
      ..stop();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _phase = _Phase.loading);
    final repo = ref.read(prayerAudioRepositoryProvider);
    final voice = ref.read(prayerVoiceProvider);
    final day = ref.read(combatDayProvider(_key)).value;
    final combat = ref.read(combatProvider(widget.combatId));
    try {
      final rec = await repo!.fetch(widget.combatId, widget.day, voice);
      await _player.setAudioSource(
        AudioSource.file(
          rec.file.path,
          tag: MediaItem(
            id: 'prayer-${widget.combatId}-${widget.day}-${voice.name}',
            title: day?.theme ?? 'Jéricho',
            artist: combat?.title,
            album: 'Jéricho',
            duration: rec.duration,
          ),
        ),
      );
      if (!mounted) return;
      setState(() {
        _recording = rec;
        _phase = _Phase.ready;
      });
      _player.play();
      _ambience.autoStart(); // la musique de fond démarre avec la voix
    } catch (_) {
      if (mounted) setState(() => _phase = _Phase.error);
    }
  }

  Future<void> _changeVoice(PrayerVoice voice) async {
    if (voice == ref.read(prayerVoiceProvider)) return;
    ref.read(prayerVoiceProvider.notifier).set(voice);
    await _player.stop();
    _load();
  }

  void _finish() {
    if (_phase == _Phase.finished) return;
    setState(() => _phase = _Phase.finished);
    HapticFeedback.mediumImpact();
    final combat = ref.read(combatProvider(widget.combatId));
    final day = ref.read(combatDayProvider(_key)).value;
    if ((combat?.isActive ?? false) && !(day?.steps[DayStep.prayer] ?? true)) {
      ref.read(combatDayProvider(_key).notifier).setStep(DayStep.prayer, true).ignore();
    }
  }

  void _nextPart() {
    final rec = _recording;
    if (rec == null) return;
    final i = rec.partAt(_position);
    if (i + 1 < rec.parts.length) {
      _player.seek(rec.parts[i + 1].start);
    } else {
      _player.seek(rec.duration);
    }
  }

  String _partLabel(L10n l10n, String part) => switch (part) {
    'intro' => l10n.partIntro,
    'verse' => l10n.partVerse,
    'praise' => l10n.prayerPraise,
    'repentance' => l10n.prayerRepentance,
    'proclamation' => l10n.prayerProclamation,
    'warfare' => l10n.prayerWarfare,
    'thanksgiving' => l10n.prayerThanksgiving,
    'declaration' => l10n.declaration,
    _ => '',
  };

  String? _partText(CombatDay? day, String part) {
    if (day == null) return null;
    return switch (part) {
      'verse' => day.verse?.text,
      'declaration' => day.declaration,
      _ => PrayerPart.values.asNameMap()[part] == null ? null : day.prayer[PrayerPart.values.byName(part)],
    };
  }

  /// Les parties de la prière : celles de l'enregistrement, sinon celles du texte.
  List<String> _parts(CombatDay? day) {
    final rec = _recording;
    if (rec != null && rec.parts.isNotEmpty) return [for (final m in rec.parts) m.part];
    if (day == null) return const [];
    return [
      'intro',
      if (day.verse != null) 'verse',
      for (final part in PrayerPart.values)
        if ((day.prayer[part] ?? '').isNotEmpty) part.name,
      if (day.declaration.isNotEmpty) 'declaration',
    ];
  }

  void _seek(Duration to) {
    final total = _recording?.duration ?? Duration.zero;
    _player.seek(to < Duration.zero ? Duration.zero : (to > total ? total : to));
  }

  void _previousPart() {
    final rec = _recording;
    if (rec == null) return;
    final i = rec.partAt(_position);
    // Au début d'une partie, on revient à la précédente ; sinon au début de celle-ci.
    final back = i > 0 && _position - rec.parts[i].start < const Duration(seconds: 3);
    _player.seek(rec.parts[back ? i - 1 : i].start);
  }

  void _cycleSpeed() {
    const speeds = [1.0, 1.15, 0.85];
    final next = speeds[(speeds.indexOf(_speed) + 1) % speeds.length];
    setState(() => _speed = next);
    _player.setSpeed(next);
  }

  void _markDone() {
    _player.pause();
    _finish();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final voice = ref.watch(prayerVoiceProvider);
    final day = ref.watch(combatDayProvider(_key)).value;
    final combat = ref.watch(combatProvider(widget.combatId));
    final rec = _recording;
    final current = rec == null || rec.parts.isEmpty ? -1 : rec.partAt(_position);
    final parts = _parts(day);
    final alreadyDone = day?.steps[DayStep.prayer] ?? false;

    return Scaffold(
      backgroundColor: JColors.background,
      bottomNavigationBar: _phase == _Phase.finished
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
                onPressed: alreadyDone || !(combat?.isActive ?? false) ? null : _markDone,
                icon: const Icon(Icons.check_rounded),
                label: Text(alreadyDone ? l10n.prayerMarked : l10n.markPrayerDone),
              ),
            ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
              child: Row(
                children: [
                  IconButton(
                    tooltip: l10n.back,
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: () => context.pop(),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(l10n.prayEyesClosed, maxLines: 1, overflow: TextOverflow.ellipsis, style: fraunces(21)),
                        if (combat != null)
                          Text(
                            '${combat.category.label(l10n)} · ${l10n.dayOf(widget.day, combat.durationDays)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: inter(13, color: JColors.textMuted),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.ambience,
                    onPressed: () => showAmbienceSheet(context),
                    icon: Icon(
                      Icons.music_note_outlined,
                      color: ref.watch(ambienceProvider).playing ? JColors.amber : null,
                    ),
                  ),
                  PopupMenuButton<PrayerVoice>(
                    tooltip: l10n.prayerVoice,
                    icon: const Icon(Icons.record_voice_over_outlined),
                    initialValue: voice,
                    onSelected: _changeVoice,
                    itemBuilder: (_) => [
                      PopupMenuItem(value: PrayerVoice.female, child: Text(l10n.voiceFemale)),
                      PopupMenuItem(value: PrayerVoice.male, child: Text(l10n.voiceMale)),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: _phase == _Phase.finished
                  ? _Finished(onBack: () => context.pop())
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      children: [
                        Bleed(
                          child: SizedBox(
                            height: 250,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                const Positioned.fill(child: DawnIllustration(DawnArt.panorama)),
                                // La lumière respire sur le soleil, au rythme de la prière.
                                Positioned(
                                  top: 10,
                                  child: _BreathingLight(
                                    animation: _breath,
                                    active: _playing || _phase == _Phase.loading,
                                  ),
                                ),
                                Positioned(
                                  bottom: 0,
                                  child: Container(
                                    width: 84,
                                    height: 84,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: JColors.background.withValues(alpha: 0.75),
                                      border: Border.all(color: JColors.amber, width: 2),
                                      boxShadow: [
                                        BoxShadow(color: JColors.amber.withValues(alpha: 0.35), blurRadius: 24),
                                      ],
                                    ),
                                    child: const Icon(Icons.front_hand_rounded, color: JColors.amber, size: 38),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(l10n.prayWithFaith, textAlign: TextAlign.center, style: fraunces(26)),
                        const SizedBox(height: 6),
                        Text(
                          l10n.prayWithFaithBody,
                          textAlign: TextAlign.center,
                          style: inter(14, color: JColors.textMuted, height: 1.45),
                        ),
                        if ((day?.theme ?? '').isNotEmpty) ...[
                          const SizedBox(height: 18),
                          DawnCard(
                            padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
                            sceneWidth: 0.42,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.menu_book_rounded, color: JColors.amber, size: 18),
                                    const SizedBox(width: 8),
                                    Text(
                                      l10n.themeOfDay,
                                      style: inter(13, weight: FontWeight.w600, color: JColors.amber),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                FractionallySizedBox(
                                  widthFactor: 0.75,
                                  alignment: Alignment.centerLeft,
                                  child: Text(day!.theme, style: fraunces(19)),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        _Panel(child: _player0(l10n, rec)),
                        if (parts.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          _Panel(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.format_list_bulleted_rounded, color: JColors.amber, size: 20),
                                    const SizedBox(width: 10),
                                    Text(
                                      l10n.prayerContent,
                                      style: inter(15, weight: FontWeight.w600, color: JColors.amber),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                for (var i = 0; i < parts.length; i++)
                                  _PartRow(
                                    index: i,
                                    label: _partLabel(l10n, parts[i]),
                                    text: _partText(day, parts[i]) ?? '',
                                    length: _partLength(i),
                                    state: current < 0 || i > current
                                        ? _PartState.upcoming
                                        : (i == current ? _PartState.current : _PartState.done),
                                    last: i == parts.length - 1,
                                    onTap: rec == null
                                        ? null
                                        : () {
                                            _player.seek(rec.parts[i].start);
                                            _player.play();
                                          },
                                  ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: JColors.amberSurface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: JColors.amberBorder),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.info_outline_rounded, color: JColors.amber),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  l10n.prayerTip,
                                  style: inter(
                                    13,
                                    color: JColors.textMuted,
                                    height: 1.4,
                                  ).copyWith(fontStyle: FontStyle.italic),
                                ),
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

  Duration? _partLength(int i) {
    final rec = _recording;
    if (rec == null || i >= rec.parts.length) return null;
    final end = i + 1 < rec.parts.length ? rec.parts[i + 1].start : rec.duration;
    return end - rec.parts[i].start;
  }

  /// Le lecteur : chargement, erreur, ou barre de lecture et commandes.
  Widget _player0(L10n l10n, PrayerRecording? rec) {
    if (_phase == _Phase.error) {
      return Column(
        children: [
          Text(
            l10n.voiceUnavailable,
            textAlign: TextAlign.center,
            style: inter(14, color: JColors.textMuted),
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: _load, child: Text(l10n.retry)),
        ],
      );
    }
    if (rec == null) {
      return Row(
        children: [
          const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.preparingVoice, style: inter(15, weight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(l10n.preparingVoiceBody, style: inter(12.5, color: JColors.textMuted, height: 1.4)),
              ],
            ),
          ),
        ],
      );
    }
    final totalMs = rec.duration.inMilliseconds;
    final posMs = (_drag ?? _position.inMilliseconds.toDouble()).clamp(0, totalMs.toDouble()).toDouble();
    return Column(
      children: [
        Row(
          children: [
            const Icon(Icons.schedule_rounded, color: JColors.amber, size: 18),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                l10n.guidedPrayerMinutes((rec.duration.inSeconds / 60).ceil()),
                style: inter(13, color: JColors.textMuted),
              ),
            ),
            Tooltip(
              message: l10n.playbackSpeed,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 32),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  foregroundColor: JColors.text,
                  side: const BorderSide(color: JColors.border),
                ),
                onPressed: _cycleSpeed,
                child: Text('${_speed.toStringAsFixed(_speed == 1 ? 1 : 2)}×'),
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 4,
            activeTrackColor: JColors.amber,
            inactiveTrackColor: JColors.border,
            thumbColor: JColors.amber,
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
          ),
          child: Slider(
            max: totalMs == 0 ? 1 : totalMs.toDouble(),
            value: totalMs == 0 ? 0 : posMs,
            onChanged: (v) => setState(() => _drag = v),
            onChangeEnd: (v) {
              _seek(Duration(milliseconds: v.round()));
              setState(() => _drag = null);
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _clock(Duration(milliseconds: posMs.round())),
                style: inter(12, color: JColors.textMuted),
              ),
              Text(_clock(rec.duration), style: inter(12, color: JColors.textMuted)),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              tooltip: l10n.previousPart,
              iconSize: 30,
              icon: const Icon(Icons.skip_previous_rounded),
              onPressed: _previousPart,
            ),
            IconButton(
              tooltip: l10n.rewind10,
              iconSize: 28,
              icon: const Icon(Icons.replay_10_rounded, color: JColors.textMuted),
              onPressed: () => _seek(_position - const Duration(seconds: 10)),
            ),
            SizedBox.square(
              dimension: 68,
              child: IconButton.filled(
                tooltip: _playing ? l10n.pause : l10n.play,
                iconSize: 36,
                style: IconButton.styleFrom(backgroundColor: JColors.amber, foregroundColor: JColors.onAmber),
                icon: Icon(_playing ? Icons.pause_rounded : Icons.play_arrow_rounded),
                onPressed: () => _playing ? _player.pause() : _player.play(),
              ),
            ),
            IconButton(
              tooltip: l10n.forward10,
              iconSize: 28,
              icon: const Icon(Icons.forward_10_rounded, color: JColors.textMuted),
              onPressed: () => _seek(_position + const Duration(seconds: 10)),
            ),
            IconButton(
              tooltip: l10n.nextPart,
              iconSize: 30,
              icon: const Icon(Icons.skip_next_rounded),
              onPressed: _nextPart,
            ),
          ],
        ),
      ],
    );
  }
}

String _clock(Duration d) =>
    '${d.inMinutes.toString().padLeft(2, '0')}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
    decoration: BoxDecoration(
      color: JColors.surface,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: JColors.border),
    ),
    child: child,
  );
}

enum _PartState { done, current, upcoming }

/// Une partie de la prière dans la frise : rond d'état, titre, durée, texte.
class _PartRow extends StatelessWidget {
  const _PartRow({
    required this.index,
    required this.label,
    required this.text,
    required this.length,
    required this.state,
    required this.last,
    required this.onTap,
  });

  final int index;
  final String label;
  final String text;
  final Duration? length;
  final _PartState state;
  final bool last;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final current = state == _PartState.current;
    final dot = switch (state) {
      _PartState.done => Container(
        width: 22,
        height: 22,
        decoration: const BoxDecoration(shape: BoxShape.circle, color: JColors.amber),
        child: const Icon(Icons.check_rounded, size: 15, color: JColors.onAmber),
      ),
      _PartState.current => Container(
        width: 22,
        height: 22,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: JColors.amber, width: 2),
          boxShadow: [BoxShadow(color: JColors.amber.withValues(alpha: 0.4), blurRadius: 10)],
        ),
        child: const DecoratedBox(
          decoration: BoxDecoration(shape: BoxShape.circle, color: JColors.amber),
        ),
      ),
      _PartState.upcoming => Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: JColors.textMuted, width: 1.5),
        ),
      ),
    };
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 28,
              child: Column(
                children: [
                  const SizedBox(height: 1),
                  dot,
                  if (!last) Expanded(child: Container(width: 1.5, color: JColors.border)),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: last ? 0 : 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${index + 1}. $label',
                            style: inter(15, weight: FontWeight.w600, color: current ? JColors.amber : JColors.text),
                          ),
                          if (length != null)
                            TextSpan(
                              text: '   (${_clock(length!)})',
                              style: inter(12, color: JColors.textMuted),
                            ),
                        ],
                      ),
                    ),
                    if (text.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 300),
                        alignment: Alignment.topLeft,
                        child: Text(
                          text,
                          maxLines: current ? null : 1,
                          overflow: current ? null : TextOverflow.ellipsis,
                          style: fraunces(
                            current ? 16 : 14,
                            weight: FontWeight.w400,
                            height: 1.5,
                            color: current ? JColors.text : JColors.textMuted,
                          ).copyWith(fontStyle: FontStyle.italic),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Une lumière douce qui respire lentement (5 s à l'inspiration, 5 s à l'expiration).
class _BreathingLight extends StatelessWidget {
  const _BreathingLight({required this.animation, required this.active});

  final Animation<double> animation;
  final bool active;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    builder: (context, _) {
      final t = Curves.easeInOut.transform(animation.value);
      final scale = active ? 0.82 + 0.22 * t : 0.82;
      return SizedBox.square(
        dimension: 240,
        child: Center(
          child: Transform.scale(
            scale: scale,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    JColors.amber.withValues(alpha: 0.55),
                    JColors.amber.withValues(alpha: 0.12),
                    JColors.amber.withValues(alpha: 0),
                  ],
                  stops: const [0, 0.45, 1],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _Finished extends StatelessWidget {
  const _Finished({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return _Centered(
      title: l10n.amen,
      subtitle: l10n.prayerDone,
      child: FilledButton(onPressed: onBack, child: Text(l10n.back)),
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({required this.title, required this.child, this.subtitle});

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(32),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(title, textAlign: TextAlign.center, style: fraunces(30)),
        if (subtitle != null) ...[
          const SizedBox(height: 12),
          Text(
            subtitle!,
            textAlign: TextAlign.center,
            style: inter(15, color: JColors.textMuted, height: 1.5),
          ),
        ],
        const SizedBox(height: 28),
        child,
      ],
    ),
  );
}
