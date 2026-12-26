import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../features/bible/read_aloud.dart';
import '../language.dart';
import 'ambience.dart';

enum SpeakStart { started, noVoice }

/// Texte lu à voix haute : l'identifiant de ce qui est lu (null : rien).
final speakProvider = NotifierProvider<Speak, String?>(Speak.new);

/// Lit un texte (méditation du guide, méditation du jour) avec la voix du téléphone,
/// phrase après phrase, avec la musique de fond qui démarre toute seule.
class Speak extends Notifier<String?> {
  final _tts = FlutterTts();
  bool _configured = false;

  /// Numéro de la lecture en cours : en changer arrête l'ancienne.
  int _run = 0;

  @override
  String? build() {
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
    // Un peu plus posé que la parole normale (0,5) : c'est un temps de méditation.
    await _tts.setSpeechRate(0.46);
    return true;
  }

  /// Lit [text] ; [id] dit ce qui est lu (pour afficher le bon bouton « Arrêter »).
  Future<SpeakStart> speak(String id, String text) async {
    _halt();
    // Une seule voix à la fois : la lecture de la Bible s'arrête.
    ref.read(readAloudProvider.notifier).stop();
    if (!await _configure()) return SpeakStart.noVoice;
    final run = ++_run;
    state = id;
    ref.read(ambienceProvider.notifier)
      ..hold()
      ..autoStart();
    for (final sentence in sentences(text)) {
      if (run != _run) return SpeakStart.started;
      await _tts.speak(sentence);
    }
    if (run == _run) _end();
    return SpeakStart.started;
  }

  /// Arrête la lecture (de [id] seulement, si donné).
  void stop([String? id]) {
    if (state == null || (id != null && state != id)) return;
    _halt();
  }

  void _halt() {
    if (state == null) return;
    _run++;
    _tts.stop();
    _end();
  }

  void _end() {
    state = null;
    ref.read(ambienceProvider.notifier)
      ..autoStop()
      ..release();
  }
}

/// Découpe un texte en phrases (et en paragraphes) : la lecture s'arrête vite,
/// et la synthèse d'Android n'a pas de limite de longueur à craindre.
List<String> sentences(String text) => [
  for (final paragraph in text.split(RegExp(r'\n+')))
    for (final s in paragraph.trim().split(RegExp(r'(?<=[.!?…»:;])\s+')))
      if (s.trim().isNotEmpty) s.trim(),
];
