import 'dart:async';
import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/language.dart';
import '../../core/storage/user_store_provider.dart';
import '../bible/bible_providers.dart';
import 'devotion_models.dart';

// ── Instrumentaux ───────────────────────────────────────────────────────────

/// Instrumentaux de Jéricho, synthétisés par tool/worship.py et tool/ambience.py :
/// aucune musique sous droits.
enum WorshipTrack {
  praise('worship_louange', Icons.celebration_rounded),
  adoration('worship_adoration', Icons.favorite_rounded),
  thanks('worship_reconnaissance', Icons.volunteer_activism_rounded),
  presence('worship_presence', Icons.auto_awesome_rounded),
  dawn('ambience_aube', Icons.wb_twilight_rounded),
  organ('ambience_orgue', Icons.church_rounded),
  breeze('ambience_brise', Icons.air_rounded);

  const WorshipTrack(this.file, this.icon);
  final String file;
  final IconData icon;

  static WorshipTrack fromSong(String name) => switch (name) {
    'louange' => praise,
    'reconnaissance' => thanks,
    'presence' => presence,
    _ => adoration,
  };
}

// ── Cantiques et psaumes ────────────────────────────────────────────────────

/// Un chant à lire ou chanter : cantique libre de droits, ou psaume lu dans la Bible.
class WorshipSong {
  const WorshipSong({
    required this.id,
    required this.category,
    required this.moments,
    required this.track,
    required this.title,
    this.author = '',
    this.refrain = const [],
    this.stanzas = const [],
    this.psalm,
  });

  factory WorshipSong.fromJson(Map<String, dynamic> j, String lang) {
    final title = j['title'];
    final ps = j['psalm'] as Map<String, dynamic>?;
    List<String> lines(Object? v) => [for (final l in (v as List? ?? const [])) '$l'];
    return WorshipSong(
      id: j['id'] as String,
      category: j['category'] as String,
      moments: {for (final m in j['moments'] as List) DevotionSlot.values.byName(m as String)},
      track: WorshipTrack.fromSong(j['track'] as String),
      title: title is Map ? '${title[lang] ?? title['fr']}' : '$title',
      author: j['author'] as String? ?? '',
      refrain: lines(j['refrain']),
      stanzas: [for (final s in (j['stanzas'] as List? ?? const [])) lines(s)],
      psalm: ps == null ? null : (chapter: ps['chapter'] as int, from: ps['from'] as int, to: ps['to'] as int),
    );
  }

  final String id;

  /// praise, adoration, thanks, presence, evening.
  final String category;
  final Set<DevotionSlot> moments;
  final WorshipTrack track;
  final String title;
  final String author;
  final List<String> refrain;
  final List<List<String>> stanzas;

  /// Passage du psaume (numérotation Segond).
  final ({int chapter, int from, int to})? psalm;

  bool get isPsalm => psalm != null;
}

/// Les chants de la langue de l'application : ses cantiques et tous les psaumes.
final worshipSongsProvider = FutureProvider<List<WorshipSong>>((ref) async {
  final lang = ref.watch(appLocaleProvider).languageCode == 'en' ? 'en' : 'fr';
  final raw = jsonDecode(await rootBundle.loadString('assets/worship/songs.json')) as List;
  return [
    for (final s in raw.cast<Map<String, dynamic>>())
      if (s['kind'] == 'psalm' || s['lang'] == lang) WorshipSong.fromJson(s, lang),
  ];
});

final worshipSongProvider = FutureProvider.family<WorshipSong?, String>((ref, id) async {
  for (final s in await ref.watch(worshipSongsProvider.future)) {
    if (s.id == id) return s;
  }
  return null;
});

/// Texte d'un psaume dans la Bible affichée : référence et versets.
final psalmTextProvider = FutureProvider.family<({String reference, List<String> verses}), String>((ref, songId) async {
  final song = await ref.watch(worshipSongProvider(songId).future);
  final ps = song?.psalm;
  if (ps == null) return (reference: '', verses: const <String>[]);
  final repo = await ref.watch(bibleRepositoryProvider.future);
  final locale = ref.watch(appLocaleProvider);
  final first = repo.fromLsg((bookId: 19, chapter: ps.chapter, verse: ps.from));
  final last = repo.fromLsg((bookId: 19, chapter: ps.chapter, verse: ps.to));
  final verses = [
    for (final v in repo.chapter(19, first.chapter))
      if (v.number >= first.verse && v.number <= last.verse) v.text,
  ];
  final reference = '${repo.book(19).name(locale)} ${first.chapter}:${first.verse}-${last.verse}';
  return (reference: reference, verses: verses);
});

/// Le chant proposé pour un rendez-vous : il change chaque jour.
WorshipSong? songOfTheDay(List<WorshipSong> songs, DevotionSlot slot, DateTime day) {
  final pool = songs.where((s) => s.moments.contains(slot)).toList();
  if (pool.isEmpty) return null;
  final n = DateTime.utc(day.year, day.month, day.day).difference(DateTime.utc(2026)).inDays;
  return pool[n % pool.length];
}

// ── Lecteur de musique ──────────────────────────────────────────────────────

typedef WorshipMusicState = ({WorshipTrack? track, String? file, bool playing, double volume, DateTime? sleepAt});

final worshipMusicProvider = NotifierProvider<WorshipMusic, WorshipMusicState>(WorshipMusic.new);

/// Musique de louange, en boucle, sur son propre lecteur (sans couper la voix de la
/// prière). Elle continue écran éteint ; la minuterie sommeil l'éteint en douceur.
class WorshipMusic extends Notifier<WorshipMusicState> {
  static const _volumeKey = 'worship.volume';

  AudioPlayer? _player;
  Timer? _fade;
  Timer? _sleep;

  /// Volume baissé pendant que la voix parle.
  bool _ducked = false;

  /// Changement de morceau en cours : le lecteur Android ne supporte pas qu'on
  /// règle le volume pendant qu'il recharge un fichier (il passe en erreur).
  bool _loading = false;

  /// Les changements de morceau s'enchaînent un par un.
  Future<void> _queue = Future.value();

  /// Numéro de la dernière demande : une demande dépassée n'est pas exécutée.
  int _request = 0;

  /// Chants de la personne joués à la suite (page Louange) ; vide : un morceau en boucle.
  List<String> _playlist = const [];
  StreamSubscription<void>? _completed;

  /// Chant joué une seule fois (rendez-vous) : sa fin est annoncée sur [finished].
  bool _once = false;
  final _finished = StreamController<String>.broadcast();

  /// Chemin du chant de la personne qui vient de se terminer (lecture unique).
  Stream<String> get finished => _finished.stream;

  @override
  WorshipMusicState build() {
    final volume = double.tryParse(ref.read(userStoreProvider).getSetting(_volumeKey) ?? '') ?? 0.6;
    ref.onDispose(() {
      _fade?.cancel();
      _sleep?.cancel();
      _completed?.cancel();
      _finished.close();
      _player?.dispose();
    });
    return (track: null, file: null, playing: false, volume: volume, sleepAt: null);
  }

  double get _gain => (0.75 * state.volume * state.volume) * (_ducked ? 0.35 : 1);

  Future<AudioPlayer> _ensure() async {
    if (_player case final p?) return p;
    final player = AudioPlayer(playerId: 'worship');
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
    // Fin d'un chant de la liste : le suivant.
    _completed = player.onPlayerComplete.listen((_) {
      if (_once && state.playing) {
        final file = state.file;
        _set(playing: false);
        if (file != null) _finished.add(file);
      } else if (_playlist.length > 1 && state.playing) {
        next();
      }
    });
    return _player = player;
  }

  void _set({
    WorshipTrack? track,
    String? file,
    bool? playing,
    double? volume,
    DateTime? sleepAt,
    bool clearSleep = false,
  }) {
    state = (
      track: track ?? (file != null ? null : state.track),
      file: file ?? (track != null ? null : state.file),
      playing: playing ?? state.playing,
      volume: volume ?? state.volume,
      sleepAt: clearSleep ? null : (sleepAt ?? state.sleepAt),
    );
  }

  /// Joue un instrumental (ne recommence pas s'il joue déjà).
  Future<void> playTrack(WorshipTrack track) => _switch(
    () => state.playing && state.track == track && _playlist.isEmpty,
    AssetSource('audio/${track.file}.mp3'),
    () => _set(track: track, playing: true),
  );

  /// Joue un chant de la personne (fichier copié dans l'application) : en boucle,
  /// ou une seule fois avec [once] (sa fin passe alors par [finished]).
  Future<void> playFile(String path, {bool once = false}) => _switch(
    () => state.playing && state.file == path && _playlist.isEmpty && _once == once,
    DeviceFileSource(path),
    () => _set(file: path, playing: true),
    once: once,
  );

  /// Joue les chants de la personne à la suite, à partir de [index], puis recommence.
  Future<void> playList(List<String> paths, int index) {
    if (paths.isEmpty) return Future.value();
    final path = paths[index % paths.length];
    return _switch(
      () => state.playing && state.file == path && _playlist.isNotEmpty,
      DeviceFileSource(path),
      () => _set(file: path, playing: true),
      playlist: paths,
    );
  }

  /// Les chants joués à la suite (vide si un seul morceau tourne en boucle).
  List<String> get playlist => _playlist;

  /// Chant suivant de la liste.
  Future<void> next() {
    final list = _playlist;
    if (list.isEmpty) return Future.value();
    return playList(list, list.indexOf(state.file ?? '') + 1);
  }

  /// Temps restant du morceau en cours (null s'il est inconnu).
  Future<Duration?> remaining() async {
    final player = _player;
    if (player == null) return null;
    final total = await player.getDuration();
    final at = await player.getCurrentPosition() ?? Duration.zero;
    return total == null || total <= Duration.zero ? null : total - at;
  }

  Future<void> _switch(
    bool Function() already,
    Source source,
    void Function() done, {
    List<String> playlist = const [],
    bool once = false,
  }) {
    final request = ++_request;
    return _queue = _queue.then((_) async {
      if (request != _request) return;
      if (already()) {
        _playlist = playlist;
        return;
      }
      final player = await _ensure();
      _fade?.cancel();
      _loading = true;
      try {
        _playlist = playlist;
        _once = once;
        await player.setReleaseMode(playlist.length < 2 && !once ? ReleaseMode.loop : ReleaseMode.stop);
        await player.setVolume(0);
        await player.play(source);
      } catch (_) {
        return;
      } finally {
        _loading = false;
      }
      done();
      _fadeTo(_gain);
    });
  }

  Future<void> stop() {
    _sleep?.cancel();
    _set(playing: false, clearSleep: true);
    _playlist = const [];
    final request = ++_request;
    return _queue = _queue.then((_) {
      final player = _player;
      if (player != null && request == _request) _fadeTo(0, then: player.stop);
    });
  }

  /// Écran quitté : la musique se tait, sauf si la minuterie sommeil est réglée.
  void leave() {
    _ducked = false;
    if (state.sleepAt == null) stop();
  }

  Future<void> pause() {
    _set(playing: false);
    final request = ++_request;
    return _queue = _queue.then((_) async {
      if (request != _request) return;
      _fade?.cancel();
      await _player?.pause();
    });
  }

  Future<void> resume() {
    if (state.track == null && state.file == null) return Future.value();
    _set(playing: true);
    final request = ++_request;
    return _queue = _queue.then((_) async {
      if (request != _request) return;
      await _player?.resume();
      _fadeTo(_gain);
    });
  }

  void setVolume(double volume) {
    _set(volume: volume);
    ref.read(userStoreProvider).setSetting(_volumeKey, volume.toStringAsFixed(2));
    _fade?.cancel();
    if (!_loading) _player?.setVolume(_gain);
  }

  /// Baisse la musique pendant que la voix lit, puis la remonte.
  void duck(bool on) {
    if (_ducked == on) return;
    _ducked = on;
    if (state.playing) _fadeTo(_gain);
  }

  /// Éteint la musique dans [after] (null : annule la minuterie).
  void sleepIn(Duration? after) {
    _sleep?.cancel();
    if (after == null) {
      _set(clearSleep: true);
      return;
    }
    _set(sleepAt: DateTime.now().add(after));
    _sleep = Timer(after, () {
      final player = _player;
      _set(playing: false, clearSleep: true);
      if (player == null) return;
      // Fondu lent de 20 s pour ne pas réveiller.
      _fadeTo(0, steps: 200, then: player.stop);
    });
  }

  void _fadeTo(double target, {int steps = 15, Future<void> Function()? then}) {
    _fade?.cancel();
    final player = _player;
    if (player == null || _loading) return;
    final from = player.volume;
    var step = 0;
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
