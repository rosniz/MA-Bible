import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../auth/auth_controller.dart';
import '../prayer/prayer_audio.dart';
import 'devotion_models.dart';

/// Rendez-vous du jour (texte et voix), gardés sur le téléphone : une fois préparés,
/// ils marchent sans réseau. Les jours passés sont effacés.
class DevotionRepository {
  DevotionRepository(this._api, {Future<Directory> Function()? baseDir})
    : _baseDir = baseDir ?? getApplicationSupportDirectory;

  final Dio _api;
  final Future<Directory> Function() _baseDir;

  Future<Directory> _dir() async {
    final dir = Directory(p.join((await _baseDir()).path, 'devotions'));
    await dir.create(recursive: true);
    return dir;
  }

  String _stem(DateTime date, DevotionSlot slot, String lang, DevotionLength length) =>
      '${devotionDay(date)}_${slot.name}_${lang}_${length.name}';

  Map<String, String> _query(DateTime date, DevotionSlot slot, String lang, DevotionLength length) => {
    'date': devotionDay(date),
    'slot': slot.name,
    'lang': lang,
    'length': length.name,
  };

  Future<Devotion?> cached(DateTime date, DevotionSlot slot, String lang, DevotionLength length) async {
    final f = File(p.join((await _dir()).path, '${_stem(date, slot, lang, length)}.json'));
    if (!await f.exists()) return null;
    return Devotion.fromJson(jsonDecode(await f.readAsString()) as Map<String, dynamic>);
  }

  /// Le rendez-vous : celui du téléphone, sinon celui du serveur (généré au premier
  /// appel, ce qui peut prendre une trentaine de secondes).
  Future<Devotion> fetch(DateTime date, DevotionSlot slot, String lang, DevotionLength length) async {
    final hit = await cached(date, slot, lang, length);
    if (hit != null) return hit;
    final res = await _api.get<Map<String, dynamic>>(
      '/devotions/',
      queryParameters: _query(date, slot, lang, length),
      options: Options(receiveTimeout: const Duration(seconds: 90)),
    );
    final devotion = Devotion.fromJson(res.data!);
    // Un contenu de secours n'est pas gardé : le serveur réessaiera au prochain appel.
    if (!devotion.isFallback) {
      final f = File(p.join((await _dir()).path, '${_stem(date, slot, lang, length)}.json'));
      await f.writeAsString(jsonEncode(res.data), flush: true);
    }
    return devotion;
  }

  Future<PrayerRecording?> cachedAudio(
    DateTime date,
    DevotionSlot slot,
    String lang,
    DevotionLength length,
    PrayerVoice voice,
  ) async {
    final stem = '${_stem(date, slot, lang, length)}_${voice.name}';
    final dir = await _dir();
    final mp3 = File(p.join(dir.path, '$stem.mp3'));
    final meta = File(p.join(dir.path, '$stem.parts.json'));
    if (!await mp3.exists() || !await meta.exists()) return null;
    return _recording(mp3, jsonDecode(await meta.readAsString()) as Map<String, dynamic>);
  }

  /// La voix du rendez-vous (MP3 et début de chaque partie).
  Future<PrayerRecording> audio(
    DateTime date,
    DevotionSlot slot,
    String lang,
    DevotionLength length,
    PrayerVoice voice,
  ) async {
    final hit = await cachedAudio(date, slot, lang, length, voice);
    if (hit != null) return hit;
    final res = await _api.get<List<int>>(
      '/devotions/audio/',
      queryParameters: {..._query(date, slot, lang, length), 'voice': voice.name},
      options: Options(responseType: ResponseType.bytes, receiveTimeout: const Duration(seconds: 180)),
    );
    final meta = {
      'parts': jsonDecode(res.headers.value('x-prayer-parts') ?? '[]'),
      'duration_ms': int.tryParse(res.headers.value('x-prayer-duration-ms') ?? '') ?? 0,
    };
    final stem = '${_stem(date, slot, lang, length)}_${voice.name}';
    final dir = await _dir();
    final mp3 = File(p.join(dir.path, '$stem.mp3'));
    await mp3.writeAsBytes(res.data!, flush: true);
    await File(p.join(dir.path, '$stem.parts.json')).writeAsString(jsonEncode(meta), flush: true);
    return _recording(mp3, meta);
  }

  /// Efface les rendez-vous d'avant hier.
  Future<void> prune(DateTime today) async {
    final keep = {for (var i = -1; i <= 1; i++) devotionDay(today.add(Duration(days: i)))};
    final dir = await _dir();
    await for (final f in dir.list()) {
      final name = p.basename(f.path);
      if (f is File && !keep.any(name.startsWith)) await f.delete();
    }
  }

  Future<int> totalBytes() async {
    var total = 0;
    await for (final f in (await _dir()).list()) {
      if (f is File) total += await f.length();
    }
    return total;
  }

  static PrayerRecording _recording(File file, Map<String, dynamic> meta) => PrayerRecording(
    file: file,
    parts: [
      for (final m in (meta['parts'] as List))
        (part: (m as Map)['part'] as String, start: Duration(milliseconds: m['start_ms'] as int)),
    ],
    duration: Duration(milliseconds: meta['duration_ms'] as int),
  );
}

final devotionRepositoryProvider = Provider<DevotionRepository>(
  (ref) => DevotionRepository(ref.watch(apiClientProvider)),
);
