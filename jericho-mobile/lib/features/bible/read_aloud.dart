import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../core/audio/ambience.dart';
import '../../core/audio/speak.dart';
import '../../core/language.dart';
import 'bible_providers.dart';

/// Lecture à voix haute en cours : verset lu, lecture ou pause, vitesse.
typedef ReadAloudState = ({int verse, bool playing, double speed});

enum ReadAloudStart { started, noVoice }

final readAloudProvider = NotifierProvider<ReadAloud, ReadAloudState?>(ReadAloud.new);

/// Le téléphone lit le chapitre ouvert, verset après verset, avec sa propre voix
/// (synthèse vocale d'Android : gratuite et hors ligne), puis enchaîne sur le chapitre suivant.
/// Le lecteur suit : il change de chapitre avec la lecture, et la lecture suit le lecteur.
class ReadAloud extends Notifier<ReadAloudState?> {
  static const speeds = [1.0, 1.25, 0.8];

  final _tts = FlutterTts();
  bool _configured = false;

  /// Numéro de la boucle de lecture en cours : en changer arrête l'ancienne.
  int _run = 0;
  bool _advancing = false;
  bool _announce = false;

  @override
  ReadAloudState? build() {
    ref.listen(readerPositionProvider, (_, _) {
      // Chapitre changé à la main pendant la lecture : on lit le nouveau depuis le début.
      final s = state;
      if (_advancing || s == null) return;
      _restart(verse: 1, playing: s.playing);
    });
    ref.onDispose(() {
      _run++;
      _tts.stop();
    });
    return null;
  }

  Future<bool> _configure() async {
    final code = ref.read(appLocaleProvider).languageCode == 'en' ? 'en-US' : 'fr-FR';
    if (!_configured) {
      await _tts.awaitSpeakCompletion(true);
      _configured = true;
    }
    if (await _tts.isLanguageAvailable(code) != true) return false;
    await _tts.setLanguage(code);
    await _tts.setPitch(1.0);
    return true;
  }

  Future<ReadAloudStart> start({int fromVerse = 1}) async {
    if (!await _configure()) return ReadAloudStart.noVoice;
    ref.read(speakProvider.notifier).stop(); // une seule voix à la fois
    if (state == null) {
      ref.read(ambienceProvider.notifier)
        ..hold()
        ..autoStart();
    }
    _announce = fromVerse == 1;
    state = (verse: fromVerse, playing: true, speed: state?.speed ?? 1.0);
    _loop(++_run);
    return ReadAloudStart.started;
  }

  void pause() {
    final s = state;
    if (s == null || !s.playing) return;
    _run++;
    _tts.stop();
    state = (verse: s.verse, playing: false, speed: s.speed);
  }

  void resume() {
    final s = state;
    if (s == null || s.playing) return;
    state = (verse: s.verse, playing: true, speed: s.speed);
    _loop(++_run);
  }

  void stop() {
    if (state == null) return;
    _run++;
    _tts.stop();
    state = null;
    ref.read(ambienceProvider.notifier)
      ..autoStop()
      ..release();
  }

  void cycleSpeed() {
    final s = state;
    if (s == null) return;
    final next = speeds[(speeds.indexOf(s.speed) + 1) % speeds.length];
    state = (verse: s.verse, playing: s.playing, speed: next);
    // La nouvelle vitesse s'entend dès le verset en cours, repris à son début.
    if (s.playing) _restart(verse: s.verse, playing: true);
  }

  /// Reprend la lecture au verset [verse] (verset touché pendant la lecture).
  void jumpTo(int verse) {
    final s = state;
    if (s == null) return;
    _restart(verse: verse, playing: true);
  }

  void _restart({required int verse, required bool playing}) {
    _run++;
    _tts.stop();
    _announce = verse == 1;
    state = (verse: verse, playing: playing, speed: state?.speed ?? 1.0);
    if (playing) _loop(_run);
  }

  Future<void> _loop(int run) async {
    final locale = ref.read(appLocaleProvider);
    while (run == _run) {
      final s = state;
      if (s == null) return;
      final repo = await ref.read(bibleRepositoryProvider.future);
      final position = ref.read(readerPositionProvider);
      final verses = await ref.read(chapterVersesProvider(position).future);
      if (run != _run) return;
      // La synthèse d'Android parle normalement à 0,5.
      await _tts.setSpeechRate(0.5 * s.speed);

      if (_announce) {
        _announce = false;
        final book = repo.book(position.bookId);
        await _tts.speak('${book.name(locale)}, ${position.chapter}.');
        if (run != _run) return;
      }

      final i = verses.indexWhere((v) => v.number >= s.verse);
      if (i < 0) {
        // Fin du chapitre : on passe au suivant, ou on s'arrête à la fin de la Bible.
        final last =
            position.bookId == repo.books.length && position.chapter == repo.book(position.bookId).chapterCount;
        // Chapitre écouté jusqu'au bout : il est lu.
        ref.read(readChaptersProvider.notifier).set(position, true);
        if (last) {
          stop();
          return;
        }
        _advancing = true;
        ref.read(readerPositionProvider.notifier).next(repo.books);
        _advancing = false;
        _announce = true;
        state = (verse: 1, playing: true, speed: s.speed);
        continue;
      }

      final verse = verses[i];
      state = (verse: verse.number, playing: true, speed: s.speed);
      await _tts.speak(verse.text);
      if (run != _run) return;
      state = (verse: verse.number + 1, playing: true, speed: state?.speed ?? s.speed);
    }
  }
}
