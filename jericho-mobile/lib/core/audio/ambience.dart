import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/user_store_provider.dart';

/// Les ambiances douces jouées sous la lecture ou la prière. Elles sont synthétisées
/// par tool/ambience.py : aucune musique sous droits.
enum AmbienceTrack {
  dawn('ambience_aube'),
  organ('ambience_orgue'),
  breeze('ambience_brise');

  const AmbienceTrack(this.file);
  final String file;
}

typedef AmbienceState = ({AmbienceTrack track, double volume, bool playing});

final ambienceProvider = NotifierProvider<Ambience, AmbienceState>(Ambience.new);

/// Fond musical en boucle, à faible volume. Il a son propre lecteur, distinct de celui
/// de la prière, et ne prend pas le focus audio : il se joue sous la voix sans l'interrompre.
///
/// Écran quitté, il se tait, sauf si une lecture à voix haute ou une prière le retient ([hold]).
class Ambience extends Notifier<AmbienceState> {
  static const _trackKey = 'ambience.track';
  static const _volumeKey = 'ambience.volume';

  AudioPlayer? _player;
  AppLifecycleListener? _lifecycle;
  Timer? _fade;
  int _holds = 0;
  bool _suspended = false;

  /// Musique lancée toute seule par une lecture : elle s'arrête avec elle.
  bool _auto = false;

  @override
  AmbienceState build() {
    final store = ref.read(userStoreProvider);
    final track = AmbienceTrack.values.asNameMap()[store.getSetting(_trackKey)] ?? AmbienceTrack.dawn;
    final volume = double.tryParse(store.getSetting(_volumeKey) ?? '') ?? 0.35;
    _lifecycle = AppLifecycleListener(onHide: _onHide, onShow: _onShow);
    ref.onDispose(() {
      _fade?.cancel();
      _lifecycle?.dispose();
      _player?.dispose();
    });
    return (track: track, volume: volume, playing: false);
  }

  /// Volume réel du lecteur : la courbe est quadratique, plus fine dans les sons faibles.
  double get _gain => 0.6 * state.volume * state.volume;

  Future<AudioPlayer> _ensurePlayer() async {
    final existing = _player;
    if (existing != null) return existing;
    final player = AudioPlayer(playerId: 'ambience');
    await player.setAudioContext(
      AudioContext(
        android: const AudioContextAndroid(
          contentType: AndroidContentType.music,
          usageType: AndroidUsageType.media,
          audioFocus: AndroidAudioFocus.none,
        ),
      ),
    );
    await player.setReleaseMode(ReleaseMode.loop);
    return _player = player;
  }

  Future<void> play([AmbienceTrack? track]) async {
    if (track != null) _auto = false; // choisie à la main : elle reste
    if (track != null && track != state.track) {
      ref.read(userStoreProvider).setSetting(_trackKey, track.name);
      state = (track: track, volume: state.volume, playing: state.playing);
    }
    final player = await _ensurePlayer();
    await player.setVolume(0);
    await player.play(AssetSource('audio/${state.track.file}.mp3'));
    state = (track: state.track, volume: state.volume, playing: true);
    _fadeTo(_gain);
  }

  Future<void> stop() async {
    state = (track: state.track, volume: state.volume, playing: false);
    final player = _player;
    if (player == null) return;
    _fadeTo(0, then: player.stop);
  }

  Future<void> toggle() {
    _auto = false;
    return state.playing ? stop() : play();
  }

  /// Une lecture à voix haute commence : la musique de fond démarre, si elle ne joue pas déjà.
  Future<void> autoStart() async {
    if (state.playing) return;
    _auto = true;
    await play();
  }

  /// La lecture est finie : la musique s'arrête, si c'est la lecture qui l'avait lancée.
  void autoStop() {
    if (!_auto) return;
    _auto = false;
    stop();
  }

  void setVolume(double volume) {
    state = (track: state.track, volume: volume, playing: state.playing);
    ref.read(userStoreProvider).setSetting(_volumeKey, volume.toStringAsFixed(2));
    _fade?.cancel();
    _player?.setVolume(_gain);
  }

  /// Retient l'ambiance quand l'application passe en arrière-plan (lecture, prière).
  void hold() => _holds++;

  void release() {
    if (_holds > 0) _holds--;
  }

  void _onHide() {
    if (!state.playing || _holds > 0) return;
    _suspended = true;
    _player?.pause();
  }

  void _onShow() {
    if (!_suspended) return;
    _suspended = false;
    if (state.playing) _player?.resume();
  }

  /// Fondu de 1,5 s : la musique entre et sort sans à-coup.
  void _fadeTo(double target, {Future<void> Function()? then}) {
    _fade?.cancel();
    final player = _player;
    if (player == null) return;
    final from = player.volume;
    var step = 0;
    const steps = 15;
    _fade = Timer.periodic(const Duration(milliseconds: 100), (t) {
      step++;
      player.setVolume(from + (target - from) * step / steps);
      if (step >= steps) {
        t.cancel();
        then?.call();
      }
    });
  }
}
