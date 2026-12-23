import 'package:dio/dio.dart';

import '../../combats/data/combat_models.dart';

/// Point de départ d'une méditation : un passage, un combat, ou rien (libre).
class MeditationStart {
  const MeditationStart({this.bookId, this.chapter, this.verseStart, this.verseEnd, this.combatId, this.topic});

  factory MeditationStart.fromQuery(Map<String, String> q) => MeditationStart(
    bookId: int.tryParse(q['book'] ?? ''),
    chapter: int.tryParse(q['chapter'] ?? ''),
    verseStart: int.tryParse(q['from'] ?? ''),
    verseEnd: int.tryParse(q['to'] ?? ''),
    combatId: int.tryParse(q['combat'] ?? ''),
    topic: q['topic'],
  );

  final int? bookId;
  final int? chapter;
  final int? verseStart;
  final int? verseEnd;
  final int? combatId;

  /// Sujet choisi dans « Idées de méditation » : il devient le premier message.
  final String? topic;

  bool get hasPassage => bookId != null && chapter != null && verseStart != null;

  String toQuery() => Uri(
    queryParameters: {
      if (bookId != null) 'book': '$bookId',
      if (chapter != null) 'chapter': '$chapter',
      if (verseStart != null) 'from': '$verseStart',
      if (verseEnd != null) 'to': '$verseEnd',
      if (combatId != null) 'combat': '$combatId',
      'topic': ?topic,
    },
  ).query;
}

class MeditationMessage {
  const MeditationMessage({
    required this.fromGuide,
    required this.text,
    this.verses = const [],
    this.suggestions = const [],
  });

  factory MeditationMessage.fromJson(Map<String, dynamic> j) => MeditationMessage(
    fromGuide: j['role'] == 'assistant',
    text: j['text'] as String,
    verses: [for (final v in (j['verses'] as List? ?? const [])) CombatVerse.fromJson(v as Map<String, dynamic>)],
    suggestions: [for (final s in (j['suggestions'] as List? ?? const [])) s as String],
  );

  final bool fromGuide;
  final String text;
  final List<CombatVerse> verses;
  final List<String> suggestions;
}

class MeditationSummary {
  const MeditationSummary({
    required this.id,
    required this.title,
    required this.preview,
    required this.updatedAt,
    this.passage,
  });

  factory MeditationSummary.fromJson(Map<String, dynamic> j) => MeditationSummary(
    id: j['id'] as int,
    title: (j['title'] as String?) ?? '',
    preview: (j['preview'] as String?) ?? '',
    updatedAt: DateTime.parse(j['updated_at'] as String).toLocal(),
    passage: j['passage'] == null ? null : CombatVerse.fromJson(j['passage'] as Map<String, dynamic>),
  );

  final int id;
  final String title;
  final String preview;
  final DateTime updatedAt;
  final CombatVerse? passage;
}

class MeditationSession {
  const MeditationSession({required this.summary, required this.messages});

  factory MeditationSession.fromJson(Map<String, dynamic> j) => MeditationSession(
    summary: MeditationSummary.fromJson(j),
    messages: [
      for (final m in (j['messages'] as List? ?? const [])) MeditationMessage.fromJson(m as Map<String, dynamic>),
    ],
  );

  final MeditationSummary summary;
  final List<MeditationMessage> messages;
}

class MeditationRepository {
  MeditationRepository(this._api);

  final Dio _api;

  // L'IA peut prendre quelques secondes à répondre.
  static final _slow = Options(receiveTimeout: const Duration(seconds: 90));

  Future<List<MeditationSummary>> list() async {
    final res = await _api.get<Map<String, dynamic>>('/meditations/');
    return [for (final s in (res.data!['results'] as List)) MeditationSummary.fromJson(s as Map<String, dynamic>)];
  }

  Future<MeditationSession> get(int id) async {
    final res = await _api.get<Map<String, dynamic>>('/meditations/$id/');
    return MeditationSession.fromJson(res.data!);
  }

  Future<MeditationSession> start(
    MeditationStart from,
    String text, {
    required String profile,
    required String language,
  }) async {
    final res = await _api.post<Map<String, dynamic>>(
      '/meditations/',
      options: _slow,
      data: {
        'text': text.trim(),
        'profile': profile,
        'language': language,
        if (from.hasPassage)
          'passage': {
            'book': from.bookId,
            'chapter': from.chapter,
            'verse_start': from.verseStart,
            'verse_end': ?from.verseEnd,
          },
        'combat': ?from.combatId,
      },
    );
    return MeditationSession.fromJson(res.data!);
  }

  /// Renvoie le message envoyé et la réponse du guide.
  Future<List<MeditationMessage>> send(int id, String text) async {
    final res = await _api.post<List<dynamic>>(
      '/meditations/$id/messages/',
      options: _slow,
      data: {'text': text.trim()},
    );
    return [for (final m in res.data!) MeditationMessage.fromJson(m as Map<String, dynamic>)];
  }

  Future<void> delete(int id) => _api.delete<void>('/meditations/$id/');
}

/// Les méditations gratuites du jour sont utilisées (sans compte).
class GuestLimitReached implements Exception {
  const GuestLimitReached();
}

/// Méditation sans compte : rien n'est gardé sur le serveur ; l'app renvoie les derniers
/// échanges à chaque message. Quelques messages par jour, puis il faut un compte.
class GuestMeditation {
  GuestMeditation(this._api, this.device);

  final Dio _api;

  /// Identifiant anonyme du téléphone (compte les messages gratuits).
  final String device;

  static const historyLimit = 12;

  Future<({MeditationMessage reply, String title, CombatVerse? passage, int remaining})> send(
    MeditationStart from,
    String text,
    List<MeditationMessage> history, {
    required String profile,
    required String language,
  }) async {
    final recent = history.length > historyLimit ? history.sublist(history.length - historyLimit) : history;
    try {
      final res = await _api.post<Map<String, dynamic>>(
        '/meditations/guest/',
        options: Options(receiveTimeout: const Duration(seconds: 90)),
        data: {
          'device': device,
          'text': text.trim(),
          'profile': profile,
          'language': language,
          'history': [
            for (final m in recent) {'role': m.fromGuide ? 'assistant' : 'user', 'text': m.text},
          ],
          if (from.hasPassage)
            'passage': {
              'book': from.bookId,
              'chapter': from.chapter,
              'verse_start': from.verseStart,
              'verse_end': ?from.verseEnd,
            },
        },
      );
      final d = res.data!;
      return (
        reply: MeditationMessage.fromJson({...d, 'role': 'assistant', 'text': d['reply']}),
        title: (d['title'] as String?) ?? '',
        passage: d['passage'] == null ? null : CombatVerse.fromJson(d['passage'] as Map<String, dynamic>),
        remaining: (d['remaining'] as int?) ?? 0,
      );
    } on DioException catch (e) {
      final data = e.response?.data;
      if (e.response?.statusCode == 429 && data is Map && data['code'] == 'guest_limit') {
        throw const GuestLimitReached();
      }
      rethrow;
    }
  }
}
