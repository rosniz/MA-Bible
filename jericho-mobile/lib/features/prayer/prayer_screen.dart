import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../core/widgets/dawn_scene.dart';
import '../../l10n/app_localizations.dart';
import '../combats/combat_providers.dart';
import '../combats/data/combat_models.dart';
import 'prayer_audio.dart';

/// Prier les yeux fermés : la prière du jour est lue par une voix posée,
/// sur un écran presque noir. La lecture continue écran éteint et se pilote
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

  _Phase _phase = _Phase.loading;
  PrayerRecording? _recording;
  Duration _position = Duration.zero;
  bool _playing = false;
  bool _showText = false;

  DayKey get _key => (combatId: widget.combatId, day: widget.day);

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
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
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    for (final s in _subs) {
      s.cancel();
    }
    _player.dispose();
    _breath.dispose();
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

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final voice = ref.watch(prayerVoiceProvider);
    final day = ref.watch(combatDayProvider(_key)).value;
    final rec = _recording;
    final part = rec == null || rec.parts.isEmpty ? null : rec.parts[rec.partAt(_position)].part;
    final progress = rec == null || rec.duration == Duration.zero
        ? 0.0
        : (_position.inMilliseconds / rec.duration.inMilliseconds).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: JColors.prayerNight,
      body: SafeArea(
        child: Column(
          children: [
            // En-tête discret : fermer, voix, texte.
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: JColors.textMuted),
                    onPressed: () => context.pop(),
                  ),
                  const Spacer(),
                  if (_phase == _Phase.ready)
                    IconButton(
                      tooltip: _showText ? l10n.hideText : l10n.showText,
                      icon: Icon(
                        _showText ? Icons.subtitles_off_outlined : Icons.subtitles_outlined,
                        color: JColors.textMuted,
                      ),
                      onPressed: () => setState(() => _showText = !_showText),
                    ),
                  PopupMenuButton<PrayerVoice>(
                    icon: const Icon(Icons.record_voice_over_outlined, color: JColors.textMuted),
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
              child: switch (_phase) {
                _Phase.finished => _Finished(onBack: () => context.pop()),
                _Phase.error => _Centered(
                  title: l10n.voiceUnavailable,
                  child: FilledButton(onPressed: _load, child: Text(l10n.retry)),
                ),
                _ => Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: 280,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const Positioned.fill(child: DawnIllustration(DawnArt.panorama)),
                          // La lumière respire sur le soleil, au rythme de la prière.
                          Positioned(
                            top: 54,
                            child: _BreathingLight(animation: _breath, active: _playing || _phase == _Phase.loading),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 600),
                      child: Text(
                        _phase == _Phase.loading ? l10n.preparingVoice : _partLabel(l10n, part ?? ''),
                        key: ValueKey(_phase == _Phase.loading ? 'loading' : part),
                        style: fraunces(26, weight: FontWeight.w500, color: JColors.text),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        _phase == _Phase.loading ? l10n.preparingVoiceBody : l10n.closeEyes,
                        textAlign: TextAlign.center,
                        style: inter(14, color: JColors.textMuted, height: 1.5),
                      ),
                    ),
                    if (_showText && part != null && (_partText(day, part) ?? '').isNotEmpty)
                      Flexible(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(32, 24, 32, 0),
                          child: Text(
                            _partText(day, part)!,
                            textAlign: TextAlign.center,
                            style: fraunces(17, weight: FontWeight.w400, height: 1.6, color: JColors.textMuted),
                          ),
                        ),
                      ),
                  ],
                ),
              },
            ),
            if (_phase == _Phase.ready) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 3,
                    backgroundColor: JColors.border,
                    color: JColors.amber.withValues(alpha: 0.7),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton(
                      tooltip: l10n.rewind10,
                      iconSize: 30,
                      icon: const Icon(Icons.replay_10_rounded, color: JColors.textMuted),
                      onPressed: () => _player.seek(
                        _position - const Duration(seconds: 10) < Duration.zero
                            ? Duration.zero
                            : _position - const Duration(seconds: 10),
                      ),
                    ),
                    SizedBox.square(
                      dimension: 76,
                      child: IconButton.filled(
                        tooltip: _playing ? l10n.pause : l10n.play,
                        iconSize: 38,
                        style: IconButton.styleFrom(backgroundColor: JColors.amber, foregroundColor: JColors.onAmber),
                        icon: Icon(_playing ? Icons.pause_rounded : Icons.play_arrow_rounded),
                        onPressed: () => _playing ? _player.pause() : _player.play(),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.nextPart,
                      iconSize: 30,
                      icon: const Icon(Icons.skip_next_rounded, color: JColors.textMuted),
                      onPressed: _nextPart,
                    ),
                  ],
                ),
              ),
            ],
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
