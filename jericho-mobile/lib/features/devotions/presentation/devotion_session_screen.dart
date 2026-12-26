import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/language.dart';
import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../prayer/prayer_audio.dart';
import '../devotion_models.dart';
import '../devotion_repository.dart';
import '../devotion_settings.dart';
import '../my_songs.dart';
import '../worship.dart';
import 'worship_widgets.dart';

/// Les étapes d'un rendez-vous.
enum DevotionStep { praise, adoration, gratitude, examen, verse, meditation, prayer, declaration, blessing, rest }

/// Une étape : musique seule d'abord ([lead] s), puis la partie lue ([part]),
/// puis un temps de silence ([after] s).
class StepPlan {
  const StepPlan(this.step, this.music, {this.lead = 0, this.part, this.after = 0});

  final DevotionStep step;
  final WorshipTrack music;
  final int lead;
  final String? part;
  final int after;

  /// L'étape de chant : musique choisie et paroles du jour.
  bool get isSong => lead > 0;
}

/// Le déroulé d'un rendez-vous. [parts] : parties disponibles (voix ou texte).
List<StepPlan> devotionPlan(DevotionSlot slot, DevotionLength length, Set<String> parts) {
  final full = length == DevotionLength.full;
  bool has(String p) => parts.isEmpty || parts.contains(p);
  if (slot == DevotionSlot.morning) {
    return [
      StepPlan(DevotionStep.praise, WorshipTrack.praise, lead: full ? 180 : 90),
      StepPlan(DevotionStep.adoration, WorshipTrack.adoration, part: 'adoration', after: full ? 60 : 30),
      if (has('verse')) const StepPlan(DevotionStep.verse, WorshipTrack.adoration, part: 'verse'),
      if (has('meditation')) const StepPlan(DevotionStep.meditation, WorshipTrack.presence, part: 'meditation'),
      const StepPlan(DevotionStep.prayer, WorshipTrack.presence, part: 'prayer'),
      if (has('declaration')) const StepPlan(DevotionStep.declaration, WorshipTrack.presence, part: 'declaration'),
    ];
  }
  return [
    StepPlan(DevotionStep.adoration, WorshipTrack.adoration, lead: full ? 150 : 75, part: 'adoration'),
    StepPlan(DevotionStep.gratitude, WorshipTrack.thanks, part: 'gratitude', after: full ? 45 : 20),
    StepPlan(DevotionStep.examen, WorshipTrack.presence, part: 'examen', after: full ? 120 : 45),
    if (has('verse')) const StepPlan(DevotionStep.verse, WorshipTrack.presence, part: 'verse'),
    const StepPlan(DevotionStep.prayer, WorshipTrack.presence, part: 'prayer'),
    if (has('blessing')) const StepPlan(DevotionStep.blessing, WorshipTrack.presence, part: 'blessing'),
    const StepPlan(DevotionStep.rest, WorshipTrack.presence),
  ];
}

enum _Phase { lead, waitingVoice, voice, textOnly, after, rest }

class DevotionSessionScreen extends ConsumerStatefulWidget {
  const DevotionSessionScreen({super.key, required this.slot});

  final DevotionSlot slot;

  @override
  ConsumerState<DevotionSessionScreen> createState() => _DevotionSessionScreenState();
}

class _DevotionSessionScreenState extends ConsumerState<DevotionSessionScreen> with SingleTickerProviderStateMixin {
  final _voice = AudioPlayer();
  final _subs = <StreamSubscription<Object?>>[];
  final _scroll = ScrollController();
  late final _breath = AnimationController(vsync: this, duration: const Duration(seconds: 5))..repeat(reverse: true);
  late final WorshipMusic _music = ref.read(worshipMusicProvider.notifier);

  late final DateTime _day = DateTime.now();
  late final DevotionLength _length = ref.read(devotionLengthProvider);
  late final String _lang = ref.read(appLocaleProvider).languageCode == 'en' ? 'en' : 'fr';

  Devotion? _devotion;
  Object? _contentError;
  PrayerRecording? _recording;
  bool _voiceFailed = false;

  late List<StepPlan> _plan = devotionPlan(widget.slot, _length, const {});
  int _index = 0;
  _Phase _phase = _Phase.lead;
  int _remaining = 0;
  bool _paused = false;
  bool _finished = false;
  Timer? _tick;

  /// La voix ne repart qu'une fois la pause précédente faite : sinon le lecteur
  /// reçoit la pause après la reprise et reste muet.
  Future<void> _voicePause = Future.value();

  /// Numéro de la lecture en cours ; [_voiceLive] : position fiable (saut terminé).
  int _voiceRun = 0;
  bool _voiceLive = false;

  /// « Autre chant » : décalage dans la liste des chants de la personne.
  int _mineShift = 0;

  StepPlan get _step => _plan[_index];

  @override
  void initState() {
    super.initState();
    _subs
      ..add(_voice.positionStream.listen(_onPosition))
      ..add(
        _voice.playerStateStream.listen((s) {
          if (s.processingState == ProcessingState.completed && _phase == _Phase.voice && _voiceLive) _voiceEnded();
        }),
      )
      ..add(_music.finished.listen(_onSongFinished));
    _load();
    WidgetsBinding.instance.addPostFrameCallback((_) => _enter(0));
  }

  @override
  void dispose() {
    _tick?.cancel();
    for (final s in _subs) {
      s.cancel();
    }
    _voice.dispose();
    _scroll.dispose();
    _breath.dispose();
    // Avec la minuterie sommeil, la musique continue après l'écran.
    _music.leave();
    super.dispose();
  }

  // ── Chargement ────────────────────────────────────────────────────────────

  Future<void> _load() async {
    final repo = ref.read(devotionRepositoryProvider);
    setState(() => _contentError = null);
    try {
      final d = await repo.fetch(_day, widget.slot, _lang, _length);
      if (!mounted) return;
      setState(() => _devotion = d);
    } catch (e) {
      if (mounted) setState(() => _contentError = e);
      return;
    }
    try {
      final voice = ref.read(prayerVoiceProvider);
      final rec = await repo.audio(_day, widget.slot, _lang, _length, voice);
      await _voice.setAudioSource(
        AudioSource.file(
          rec.file.path,
          tag: MediaItem(
            id: 'devotion-${devotionDay(_day)}-${widget.slot.name}-${voice.name}',
            title: _devotion?.title ?? 'Jéricho',
            album: 'Jéricho',
            duration: rec.duration,
          ),
        ),
      );
      if (!mounted) return;
      final current = _step.step;
      setState(() {
        _recording = rec;
        _plan = devotionPlan(widget.slot, _length, {for (final m in rec.parts) m.part});
        _index = _plan.indexWhere((p) => p.step == current).clamp(0, _plan.length - 1);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _voiceFailed = true);
    }
    if (_phase == _Phase.waitingVoice) _startVoice();
  }

  // ── Déroulé ───────────────────────────────────────────────────────────────

  void _pauseVoice() {
    _voiceRun++;
    _voiceLive = false;
    _voicePause = _voice.pause();
  }

  void _enter(int index) {
    _tick?.cancel();
    _pauseVoice();
    setState(() {
      _index = index;
      _paused = false;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
    _playMusic();
    if (_step.step == DevotionStep.rest) {
      _music.duck(false);
      setState(() => _phase = _Phase.rest);
    } else if (_ownSong() != null) {
      // Son propre chant : juste la musique, puis l'étape suivante à la fin du chant.
      _music.duck(false);
      _countdown(_Phase.lead, _step.lead, _next);
    } else if (_step.lead > 0) {
      _music.duck(false);
      _countdown(_Phase.lead, _step.lead, _startVoice);
    } else {
      _startVoice();
    }
  }

  void _playMusic() {
    final source = ref.read(worshipSourceProvider);
    final mine = _ownSong();
    if (mine != null) {
      _music.playFile(mine.path, once: true).then((_) => _fitLeadToSong());
    } else if (_step.isSong && source.kind == WorshipSourceKind.link) {
      _music.stop(); // le chant de la personne s'écoute dans son application
    } else if (_step.isSong) {
      final song = _song();
      _music.playTrack(song?.track ?? _step.music);
    } else {
      _music.playTrack(_step.music);
    }
  }

  MySong? _mySong() => mySongOfTheDay(ref.read(mySongsProvider), widget.slot, _day, shift: _mineShift);

  /// Le chant du téléphone de cette étape (null si l'étape n'en joue pas).
  MySong? _ownSong() {
    if (!_step.isSong || ref.read(worshipSourceProvider).kind != WorshipSourceKind.file) return null;
    return _mySong();
  }

  /// Avec le chant de la personne, le temps de louange dure le chant ; le compte à
  /// rebours n'est qu'un filet de sécurité si la fin du chant n'arrive pas.
  Future<void> _fitLeadToSong() async {
    final index = _index;
    final left = await _music.remaining();
    if (!mounted || left == null || _index != index || _phase != _Phase.lead) return;
    setState(() => _remaining = left.inSeconds.clamp(5, 1800) + 3);
  }

  /// Fin du chant du téléphone : on passe à l'étape suivante.
  void _onSongFinished(String path) {
    if (!mounted || _phase != _Phase.lead || _ownSong()?.path != path) return;
    _tick?.cancel();
    _next();
  }

  void _otherSong() {
    setState(() => _mineShift++);
    _playMusic();
  }

  WorshipSong? _song() {
    final songs = ref.read(worshipSongsProvider).value;
    return songs == null ? null : songOfTheDay(songs, widget.slot, _day);
  }

  void _startVoice() {
    final part = _step.part;
    if (part == null) return _afterVoice();
    final rec = _recording;
    if (rec == null) {
      if (_voiceFailed || _contentError != null) {
        _music.duck(false);
        setState(() => _phase = _devotion == null ? _Phase.waitingVoice : _Phase.textOnly);
      } else {
        setState(() => _phase = _Phase.waitingVoice);
      }
      return;
    }
    final i = rec.parts.indexWhere((m) => m.part == part);
    if (i < 0) return _afterVoice();
    setState(() => _phase = _Phase.voice);
    _music.duck(true);
    final run = ++_voiceRun;
    final start = rec.parts[i].start;
    bool current() => mounted && run == _voiceRun && _phase == _Phase.voice;
    _voicePause.then((_) async {
      if (!current()) return;
      await _voice.seek(start);
      if (!current()) return;
      _voiceLive = true;
      if (!_paused) _voice.play();
    });
  }

  Duration? _partEnd() {
    final rec = _recording;
    final i = rec?.parts.indexWhere((m) => m.part == _step.part) ?? -1;
    if (rec == null || i < 0) return null;
    return i + 1 < rec.parts.length ? rec.parts[i + 1].start : rec.duration;
  }

  void _onPosition(Duration p) {
    if (!mounted) return;
    if (_phase != _Phase.voice || !_voiceLive) return;
    final end = _partEnd();
    if (end != null && p >= end - const Duration(milliseconds: 150)) {
      _voiceEnded();
      return;
    }
    _followText(p, end);
  }

  /// Le texte défile au rythme de la voix.
  void _followText(Duration p, Duration? end) {
    final rec = _recording;
    if (rec == null || end == null || !_scroll.hasClients) return;
    final start = rec.parts.firstWhere((m) => m.part == _step.part).start;
    final span = (end - start).inMilliseconds;
    if (span <= 0) return;
    final f = ((p - start).inMilliseconds / span).clamp(0.0, 1.0);
    final target = _scroll.position.maxScrollExtent * f;
    if ((target - _scroll.offset).abs() > 24) {
      _scroll.animateTo(target, duration: const Duration(milliseconds: 900), curve: Curves.easeInOut);
    }
  }

  void _voiceEnded() {
    _pauseVoice();
    _music.duck(false);
    _afterVoice();
  }

  void _afterVoice() {
    if (_step.after > 0) {
      _countdown(_Phase.after, _step.after, _next);
    } else {
      _next();
    }
  }

  void _countdown(_Phase phase, int seconds, VoidCallback then) {
    _tick?.cancel();
    setState(() {
      _phase = phase;
      _remaining = seconds;
    });
    _tick = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_paused) return;
      if (_remaining <= 1) {
        t.cancel();
        then();
      } else {
        setState(() => _remaining--);
      }
    });
  }

  void _next() {
    if (!mounted) return;
    if (_index + 1 >= _plan.length) return _finish();
    _enter(_index + 1);
  }

  void _previous() {
    if (_index > 0) _enter(_index - 1);
  }

  void _togglePause() {
    setState(() => _paused = !_paused);
    if (_paused) {
      if (_phase == _Phase.voice) _voicePause = _voice.pause();
      _music.pause();
    } else {
      if (_phase == _Phase.voice && _voiceLive) _voicePause.then((_) => _voice.play());
      _music.resume();
    }
  }

  void _finish() {
    _tick?.cancel();
    _pauseVoice();
    ref.read(devotionHistoryProvider.notifier).markDone(_day, widget.slot);
    HapticFeedback.mediumImpact();
    if (ref.read(worshipMusicProvider).sleepAt == null) _music.stop();
    if (mounted) setState(() => _finished = true);
  }

  // ── Affichage ─────────────────────────────────────────────────────────────

  String _stepTitle(L10n l10n, DevotionStep s) => switch (s) {
    DevotionStep.praise => l10n.stepPraise,
    DevotionStep.adoration => l10n.stepAdoration,
    DevotionStep.gratitude => l10n.stepGratitude,
    DevotionStep.examen => l10n.stepExamen,
    DevotionStep.verse => l10n.stepWord,
    DevotionStep.meditation => l10n.stepMeditation,
    DevotionStep.prayer => widget.slot == DevotionSlot.morning ? l10n.stepMorningPrayer : l10n.stepEveningPrayer,
    DevotionStep.declaration => l10n.stepDeclaration,
    DevotionStep.blessing => l10n.stepBlessing,
    DevotionStep.rest => l10n.stepRest,
  };

  IconData _stepIcon(DevotionStep s) => switch (s) {
    DevotionStep.praise => Icons.celebration_rounded,
    DevotionStep.adoration => Icons.favorite_rounded,
    DevotionStep.gratitude => Icons.volunteer_activism_rounded,
    DevotionStep.examen => Icons.self_improvement_rounded,
    DevotionStep.verse => Icons.menu_book_rounded,
    DevotionStep.meditation => Icons.lightbulb_rounded,
    DevotionStep.prayer => Icons.front_hand_rounded,
    DevotionStep.declaration => Icons.campaign_rounded,
    DevotionStep.blessing => Icons.nights_stay_rounded,
    DevotionStep.rest => Icons.bedtime_rounded,
  };

  /// Ce qui est dit pendant le silence qui suit une partie.
  String _afterHint(L10n l10n) => switch (_step.step) {
    DevotionStep.adoration => l10n.hintAdoration,
    DevotionStep.gratitude => l10n.hintGratitude,
    DevotionStep.examen => l10n.hintExamen,
    _ => l10n.hintSilence,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final morning = widget.slot == DevotionSlot.morning;
    final night = !morning;
    return Scaffold(
      backgroundColor: night ? const Color(0xFF070A1C) : JColors.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: DevotionBackdrop(slot: widget.slot, moon: _finished ? BackdropMoon.none : BackdropMoon.session),
          ),
          SafeArea(
            child: _finished
                ? _Finished(slot: widget.slot, devotion: _devotion, onClose: () => context.pop())
                : Column(
                    children: [
                      _header(l10n, morning),
                      _StepDots(plan: _plan, index: _index, icon: _stepIcon, onTap: (i) => _enter(i)),
                      Expanded(child: _body(l10n)),
                      _controls(l10n),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _header(L10n l10n, bool morning) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 4, 8, 4),
    child: Row(
      children: [
        IconButton(tooltip: l10n.close, icon: const Icon(Icons.close_rounded), onPressed: () => context.pop()),
        Expanded(
          child: Column(
            children: [
              Text(
                morning ? l10n.devotionMorning : l10n.devotionEvening,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: fraunces(19),
              ),
              Text(
                _devotion?.title ?? (_devotion?.theme ?? ''),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: inter(13, color: JColors.textMuted),
              ),
            ],
          ),
        ),
        WorshipVolumeButton(tooltip: l10n.musicVolume),
      ],
    ),
  );

  Widget _body(L10n l10n) {
    final step = _step;
    final title = Row(
      children: [
        Icon(_stepIcon(step.step), color: JColors.amber, size: 22),
        const SizedBox(width: 10),
        Expanded(child: Text(_stepTitle(l10n, step.step), style: fraunces(26))),
      ],
    );

    if (_contentError != null && step.part != null) {
      return _Message(
        icon: Icons.cloud_off_rounded,
        text: l10n.devotionLoadError,
        action: FilledButton(onPressed: _load, child: Text(l10n.retry)),
      );
    }

    if (_phase == _Phase.rest) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        children: [
          title,
          const SizedBox(height: 20),
          BreathingLight(animation: _breath, size: 140),
          const SizedBox(height: 20),
          Text(
            l10n.restBody,
            textAlign: TextAlign.center,
            style: inter(16, color: JColors.textMuted, height: 1.5),
          ),
          const SizedBox(height: 22),
          SleepTimerPicker(label: l10n.sleepTimer),
        ],
      );
    }

    if (_phase == _Phase.lead) {
      return _songView(l10n, title);
    }

    if (_phase == _Phase.waitingVoice) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        children: [
          title,
          const SizedBox(height: 40),
          const Center(child: CircularProgressIndicator()),
          const SizedBox(height: 16),
          Text(
            l10n.devotionPreparing,
            textAlign: TextAlign.center,
            style: inter(15, color: JColors.textMuted),
          ),
        ],
      );
    }

    final text = _devotion?.textOf(step.part ?? '') ?? '';
    final isVerse = step.step == DevotionStep.verse;
    final isDeclaration = step.step == DevotionStep.declaration || step.step == DevotionStep.blessing;
    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 40),
      children: [
        title,
        if (_phase == _Phase.voice) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              SpeakingDots(animation: _breath),
              const SizedBox(width: 8),
              Text(l10n.listening, style: inter(13, color: JColors.amber)),
            ],
          ),
        ],
        const SizedBox(height: 18),
        if (step.step == DevotionStep.examen && _devotion != null)
          for (final q in _devotion!.examen)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Icon(Icons.circle, size: 7, color: JColors.amber),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(q, style: fraunces(20, height: 1.45))),
                ],
              ),
            )
        else if (isVerse) ...[
          Text('«\u00A0$text\u00A0»', style: fraunces(24, height: 1.5)),
          const SizedBox(height: 12),
          Text(
            _devotion?.verseReference ?? '',
            style: inter(15, weight: FontWeight.w600, color: JColors.amber),
          ),
        ] else
          for (final para in text.split(RegExp(r'\n\s*\n')))
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(
                para.trim(),
                textAlign: isDeclaration ? TextAlign.center : TextAlign.start,
                style: isDeclaration ? fraunces(24, height: 1.45) : fraunces(19, height: 1.6),
              ),
            ),
        if (_phase == _Phase.after) ...[
          const SizedBox(height: 18),
          _SilenceCard(hint: _afterHint(l10n), remaining: _remaining, animation: _breath),
        ],
        if (_phase == _Phase.textOnly) ...[
          const SizedBox(height: 10),
          Text(l10n.devotionNoVoice, style: inter(13, color: JColors.textMuted)),
        ],
      ],
    );
  }

  Widget _songView(L10n l10n, Widget title) {
    final source = ref.watch(worshipSourceProvider);
    final song = ref.watch(worshipSongsProvider).value == null ? null : _song();
    ref.watch(mySongsProvider);
    final mine = source.kind == WorshipSourceKind.file ? _mySong() : null;
    final own = _step.isSong && source.kind != WorshipSourceKind.jericho;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
      children: [
        title,
        // Avec son propre chant : juste la musique, sans les textes de Jéricho.
        if (mine == null) ...[
          const SizedBox(height: 6),
          Text(
            widget.slot == DevotionSlot.morning ? l10n.praiseIntro : l10n.eveningAdorationIntro,
            style: inter(14, color: JColors.textMuted, height: 1.45),
          ),
        ],
        const SizedBox(height: 16),
        if (own && source.kind == WorshipSourceKind.link && source.link != null)
          _OwnMusicCard(
            icon: Icons.open_in_new_rounded,
            title: l10n.myWorshipLink,
            subtitle: source.link!,
            action: FilledButton.icon(
              onPressed: () => launchUrl(Uri.parse(source.link!), mode: LaunchMode.externalApplication),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(l10n.openMySong),
            ),
          )
        else if (own && mine != null)
          _OwnMusicCard(
            icon: Icons.library_music_rounded,
            title: l10n.mySongs,
            subtitle: mine.title,
            action: ref.read(mySongsProvider).length > 1 && _phase == _Phase.lead
                ? OutlinedButton.icon(
                    onPressed: _otherSong,
                    icon: const Icon(Icons.shuffle_rounded),
                    label: Text(l10n.otherSong),
                  )
                : null,
          )
        else if (own && source.kind == WorshipSourceKind.file)
          Text(l10n.mySongsNoneForDevotion, style: inter(13, color: JColors.textMuted)),
        if (song != null && mine == null) ...[if (own) const SizedBox(height: 16), SongLyrics(song: song)],
        const SizedBox(height: 20),
        if (_phase == _Phase.lead)
          Text(
            l10n.nextStepIn(_remaining ~/ 60, (_remaining % 60).toString().padLeft(2, '0')),
            textAlign: TextAlign.center,
            style: inter(13, color: JColors.textMuted),
          ),
      ],
    );
  }

  Widget _controls(L10n l10n) {
    final rest = _phase == _Phase.rest;
    final manual = _phase == _Phase.textOnly;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 6, 24, 14),
      child: rest || manual
          ? FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
              onPressed: rest ? _finish : _next,
              icon: Icon(rest ? Icons.check_rounded : Icons.arrow_forward_rounded),
              label: Text(rest ? l10n.devotionFinish : l10n.continueLabel),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  tooltip: l10n.previousStep,
                  iconSize: 30,
                  onPressed: _index > 0 ? _previous : null,
                  icon: const Icon(Icons.skip_previous_rounded),
                ),
                SizedBox(
                  width: 68,
                  height: 68,
                  child: FilledButton(
                    style: FilledButton.styleFrom(shape: const CircleBorder(), padding: EdgeInsets.zero),
                    onPressed: _togglePause,
                    child: Icon(_paused ? Icons.play_arrow_rounded : Icons.pause_rounded, size: 34),
                  ),
                ),
                IconButton(
                  tooltip: l10n.nextStep,
                  iconSize: 30,
                  onPressed: _next,
                  icon: const Icon(Icons.skip_next_rounded),
                ),
              ],
            ),
    );
  }
}

class _StepDots extends StatelessWidget {
  const _StepDots({required this.plan, required this.index, required this.icon, required this.onTap});

  final List<StepPlan> plan;
  final int index;
  final IconData Function(DevotionStep) icon;
  final void Function(int) onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          for (var i = 0; i < plan.length; i++) ...[
            if (i > 0) Expanded(child: Container(height: 2, color: i <= index ? JColors.amber : JColors.border)),
            InkResponse(
              onTap: () => onTap(i),
              radius: 22,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: i == index ? 34 : 26,
                height: i == index ? 34 : 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < index ? JColors.amber : (i == index ? JColors.amberSurface : JColors.surface),
                  border: Border.all(color: i <= index ? JColors.amber : JColors.border, width: 1.5),
                ),
                child: Icon(
                  i < index ? Icons.check_rounded : icon(plan[i].step),
                  size: i == index ? 18 : 14,
                  color: i < index ? JColors.onAmber : (i == index ? JColors.amber : JColors.textMuted),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SilenceCard extends StatelessWidget {
  const _SilenceCard({required this.hint, required this.remaining, required this.animation});

  final String hint;
  final int remaining;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: JColors.amberSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: JColors.amberBorder),
      ),
      child: Row(
        children: [
          BreathingLight(animation: animation, size: 54),
          const SizedBox(width: 14),
          Expanded(child: Text(hint, style: inter(15, height: 1.45))),
          const SizedBox(width: 8),
          Text(
            '${remaining ~/ 60}:${(remaining % 60).toString().padLeft(2, '0')}',
            style: inter(15, weight: FontWeight.w700, color: JColors.amber),
          ),
        ],
      ),
    );
  }
}

class _OwnMusicCard extends StatelessWidget {
  const _OwnMusicCard({required this.icon, required this.title, required this.subtitle, this.action});

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: JColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: JColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, color: JColors.amber),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: inter(15, weight: FontWeight.w700)),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: inter(13, color: JColors.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (action != null) ...[const SizedBox(height: 12), action!],
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: JColors.textMuted),
            const SizedBox(height: 14),
            Text(
              text,
              textAlign: TextAlign.center,
              style: inter(15, color: JColors.textMuted, height: 1.45),
            ),
            if (action != null) ...[const SizedBox(height: 18), action!],
          ],
        ),
      ),
    );
  }
}

class _Finished extends ConsumerWidget {
  const _Finished({required this.slot, required this.devotion, required this.onClose});

  final DevotionSlot slot;
  final Devotion? devotion;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final morning = slot == DevotionSlot.morning;
    final words = morning ? devotion?.declaration : devotion?.blessing;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 32),
      children: [
        Icon(morning ? Icons.wb_sunny_rounded : Icons.nights_stay_rounded, size: 72, color: JColors.amber),
        const SizedBox(height: 16),
        Text('Amen', textAlign: TextAlign.center, style: fraunces(40)),
        const SizedBox(height: 8),
        Text(
          morning ? l10n.morningDoneBody : l10n.eveningDoneBody,
          textAlign: TextAlign.center,
          style: inter(15, color: JColors.textMuted, height: 1.5),
        ),
        if ((words ?? '').isNotEmpty) ...[
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: JColors.amberSurface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: JColors.amberBorder),
            ),
            child: Text(words!, textAlign: TextAlign.center, style: fraunces(20, height: 1.45)),
          ),
        ],
        const SizedBox(height: 24),
        const DevotionCalendar(weeks: 4),
        const SizedBox(height: 28),
        FilledButton(onPressed: onClose, child: Text(l10n.devotionFinish)),
      ],
    );
  }
}
