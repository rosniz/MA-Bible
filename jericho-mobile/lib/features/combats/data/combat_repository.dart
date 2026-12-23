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
    return _saveDay(combatId, res.data!);
  }

  Future<List<JournalEntry>> journal(int combatId) async {
    final res = await _api.get<List<dynamic>>('/combats/$combatId/journal/');
    return [for (final e in res.data!) JournalEntry.fromJson(e as Map<String, dynamic>)];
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

  Future<CombatDay> setStep(int combatId, int day, DayStep step, bool done) async {
    final res = await _api.post<Map<String, dynamic>>(
      '/combats/$combatId/days/$day/steps/',
      data: {'step': step.name, 'done': done},
    );
    return _saveDay(combatId, res.data!);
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
