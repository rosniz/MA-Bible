import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/storage/user_store.dart';
import '../../today/daily_verse.dart';
import 'combat_models.dart';

/// Accès à l'API des combats, avec une copie locale des dernières réponses
/// pour relire son combat et ses prières sans réseau.
class CombatRepository {
  CombatRepository(this._api, this._store, this._userId);

  final Dio _api;
  final UserStore _store;
  final int _userId;

  String get _listKey => 'combats.$_userId.list';
  String _dayKey(int combatId, int day) => 'combats.$_userId.day.$combatId.$day';
  String _journalKey(int combatId) => 'combats.$_userId.journal.$combatId';
  String get _pendingKey => 'combats.$_userId.pendingSteps';

  /// Les envois d'étapes passent un par un, dans l'ordre où elles ont été cochées.
  static Future<void> _queueLock = Future.value();

  // --- Lecture ---------------------------------------------------------------

  List<Combat>? cachedCombats() {
    final raw = _store.getSetting(_listKey);
    if (raw == null) return null;
    return _parseList(jsonDecode(raw) as List);
  }

  Future<List<Combat>> combats() async {
    final res = await _api.get<List<dynamic>>('/combats/');
    _store.setSetting(_listKey, jsonEncode(res.data));
    return _parseList(res.data!);
  }

  String get _verseKey => 'combats.$_userId.verse';

  /// Verset du jour lié au combat en cours. Copie locale pour la journée (hors ligne).
  Future<DailyVerse?> verseOfTheDay() async {
    final now = DateTime.now();
    final today = '${now.year}-${now.month}-${now.day}';
    DailyVerse? cached() {
      final raw = _store.getSetting(_verseKey);
      if (raw == null) return null;
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return j['date'] == today && j['verse'] is Map ? DailyVerse.fromApi((j['verse'] as Map).cast()) : null;
    }

    try {
      final res = await _api.get<dynamic>('/combats/verse-of-the-day/');
      final data = res.data;
      final verse = res.statusCode == 200 && data is Map ? DailyVerse.fromApi(data.cast<String, dynamic>()) : null;
      _store.setSetting(_verseKey, verse == null ? null : jsonEncode({'date': today, 'verse': verse.toJson()}));
      return verse;
    } on DioException {
      return cached();
    }
  }

  CombatDay? cachedDay(int combatId, int day) {
    final raw = _store.getSetting(_dayKey(combatId, day));
    return raw == null ? null : CombatDay.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  /// Le serveur prépare le contenu au premier accès : l'appel peut durer
  /// quelques secondes, d'où le délai de réception plus long.
  Future<CombatDay> day(int combatId, int day) async {
    final res = await _api.get<Map<String, dynamic>>(
      '/combats/$combatId/days/$day/',
      options: Options(receiveTimeout: const Duration(seconds: 90)),
    );
    var result = _saveDay(combatId, res.data!);
    // Les étapes cochées hors ligne, pas encore envoyées, restent cochées.
    for (final item in _pending()) {
      if (item['combat'] != combatId || item['day'] != day) continue;
      final step = DayStep.values.asNameMap()[item['step']];
      if (step == null) continue;
      result = _applyLocally(combatId, day, step, item['done'] as bool) ?? result;
    }
    return result;
  }

  /// Le journal du combat, avec repli sur la dernière copie sans réseau.
  Future<List<JournalEntry>> journal(int combatId) async {
    List<dynamic> data;
    try {
      final res = await _api.get<List<dynamic>>('/combats/$combatId/journal/');
      data = res.data!;
      _store.setSetting(_journalKey(combatId), jsonEncode(data));
    } on DioException catch (e) {
      final raw = _store.getSetting(_journalKey(combatId));
      if (e.response != null || raw == null) rethrow;
      data = jsonDecode(raw) as List;
    }
    return [for (final e in data) JournalEntry.fromJson(e as Map<String, dynamic>)];
  }

  // --- Écriture --------------------------------------------------------------

  Future<Combat> create({
    required CombatCategory category,
    required String title,
    required String intention,
    required int durationDays,
    required String profile,
    required String language,
  }) async {
    final now = DateTime.now();
    final res = await _api.post<Map<String, dynamic>>(
      '/combats/',
      data: {
        'category': category.name,
        'title': title.trim(),
        'intention': intention.trim(),
        'duration_days': durationDays,
        'started_on':
            '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}',
        'profile': profile,
        'language': language,
      },
    );
    return Combat.fromJson(res.data!);
  }

  /// Coche une étape. Sans réseau, elle est enregistrée sur le téléphone (le jour s'affiche
  /// coché) et envoyée au retour de la connexion, dans l'ordre.
  Future<CombatDay> setStep(int combatId, int day, DayStep step, bool done) async {
    final local = _applyLocally(combatId, day, step, done);
    if (local == null) {
      // Jour jamais ouvert ici : rien à afficher sans le serveur.
      await flushPendingSteps();
      return _postStep(combatId, day, step.name, done);
    }
    _setPending([
      ..._pending(),
      {'combat': combatId, 'day': day, 'step': step.name, 'done': done},
    ]);
    try {
      return (await flushPendingSteps())['$combatId.$day'] ?? local;
    } on DioException catch (e) {
      if (e.response == null) return local;
      rethrow;
    }
  }

  bool get hasPendingSteps => _pending().isNotEmpty;

  /// Envoie les étapes cochées sans réseau. Renvoie les jours mis à jour par le serveur
  /// (clé « combat.jour »). Une étape refusée par le serveur (combat terminé…) est abandonnée ;
  /// sans réseau, l'envoi s'arrête et reprendra plus tard.
  Future<Map<String, CombatDay>> flushPendingSteps() {
    final done = <String, CombatDay>{};
    final run = _queueLock.then((_) async {
      while (true) {
        final queue = _pending();
        if (queue.isEmpty) break;
        final item = queue.first;
        try {
          final day = await _postStep(
            item['combat'] as int,
            item['day'] as int,
            item['step'] as String,
            item['done'] as bool,
          );
          done['${item['combat']}.${item['day']}'] = day;
        } on DioException catch (e) {
          if (e.response == null) rethrow;
        }
        _setPending(_pending().skip(1).toList());
      }
      return done;
    });
    _queueLock = run.then((_) {}, onError: (_) {});
    return run;
  }

  Future<CombatDay> _postStep(int combatId, int day, String step, bool done) async {
    final res = await _api.post<Map<String, dynamic>>(
      '/combats/$combatId/days/$day/steps/',
      data: {'step': step, 'done': done},
    );
    return _saveDay(combatId, res.data!);
  }

  List<Map<String, dynamic>> _pending() {
    final raw = _store.getSetting(_pendingKey);
    return raw == null ? [] : [for (final e in jsonDecode(raw) as List) (e as Map).cast<String, dynamic>()];
  }

  void _setPending(List<Map<String, dynamic>> queue) =>
      _store.setSetting(_pendingKey, queue.isEmpty ? null : jsonEncode(queue));

  /// Coche l'étape dans les copies locales du jour et de la liste ; même règle que le serveur :
  /// le jour est accompli quand ses 4 étapes le sont.
  CombatDay? _applyLocally(int combatId, int day, DayStep step, bool done) {
    final raw = _store.getSetting(_dayKey(combatId, day));
    if (raw == null) return null;
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final steps = {...?(json['steps'] as Map?)?.cast<String, dynamic>(), step.name: done};
    final completed = DayStep.values.every((s) => steps[s.name] == true);
    json
      ..['steps'] = steps
      ..['completed'] = completed;
    _store.setSetting(_dayKey(combatId, day), jsonEncode(json));

    final list = _store.getSetting(_listKey);
    if (list != null) {
      final combats = jsonDecode(list) as List;
      for (final c in combats.cast<Map<String, dynamic>>()) {
        if (c['id'] != combatId) continue;
        final days = (c['days'] as List? ?? const []).cast<Map<String, dynamic>>();
        for (final d in days) {
          if (d['day'] == day) d['completed'] = completed;
        }
        c['days_completed'] = days.where((d) => d['completed'] == true).length;
      }
      _store.setSetting(_listKey, jsonEncode(combats));
    }
    return CombatDay.fromJson(json);
  }

  Future<Combat> victory(int combatId, String testimony) async {
    final res = await _api.post<Map<String, dynamic>>(
      '/combats/$combatId/victory/',
      data: {'testimony': testimony.trim()},
    );
    return Combat.fromJson(res.data!);
  }

  Future<Combat> abandon(int combatId) async {
    final res = await _api.post<Map<String, dynamic>>('/combats/$combatId/abandon/');
    return Combat.fromJson(res.data!);
  }

  Future<JournalEntry> addJournal(int combatId, {required JournalKind kind, required String text, int? day}) async {
    final res = await _api.post<Map<String, dynamic>>(
      '/combats/$combatId/journal/',
      data: {'kind': kind.name, 'text': text.trim(), 'day_number': ?day},
    );
    return JournalEntry.fromJson(res.data!);
  }

  Future<void> deleteJournal(int combatId, int entryId) => _api.delete<void>('/combats/$combatId/journal/$entryId/');

  // ---------------------------------------------------------------------------

  CombatDay _saveDay(int combatId, Map<String, dynamic> json) {
    final day = CombatDay.fromJson(json);
    // Un contenu de secours n'est pas gardé : il sera remplacé au prochain accès.
    if (!day.isFallback) _store.setSetting(_dayKey(combatId, day.day), jsonEncode(json));
    return day;
  }

  static List<Combat> _parseList(List<dynamic> list) => [
    for (final c in list) Combat.fromJson(c as Map<String, dynamic>),
  ];
}
