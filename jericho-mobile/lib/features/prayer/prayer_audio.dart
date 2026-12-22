import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/storage/user_store_provider.dart';
import '../auth/auth_controller.dart';

enum PrayerVoice { female, male }

/// Une partie de la prière lue et son début dans l'enregistrement.
typedef PrayerPartMark = ({String part, Duration start});

class PrayerRecording {
  const PrayerRecording({required this.file, required this.parts, required this.duration});

  final File file;
  final List<PrayerPartMark> parts;
  final Duration duration;

  /// Index de la partie en cours à la position donnée.
  int partAt(Duration position) {
    var index = 0;
    for (var i = 0; i < parts.length; i++) {
      if (parts[i].start <= position) index = i;
    }
    return index;
  }
}

/// Télécharge la prière lue (une seule fois) et la garde sur le téléphone.
class PrayerAudioRepository {
  PrayerAudioRepository(this._api, this._userId, {Future<Directory> Function()? baseDir})
      : _baseDir = baseDir ?? getApplicationSupportDirectory;

  final Dio _api;
  final int _userId;
  final Future<Directory> Function() _baseDir;

  Future<File> _file(int combatId, int day, PrayerVoice voice, String ext) async {
    final dir = Directory(p.join((await _baseDir()).path, 'prayers'));
    await dir.create(recursive: true);
    return File(p.join(dir.path, '${_userId}_${combatId}_${day}_${voice.name}.$ext'));
  }

  Future<PrayerRecording?> cached(int combatId, int day, PrayerVoice voice) async {
    final mp3 = await _file(combatId, day, voice, 'mp3');
    final meta = await _file(combatId, day, voice, 'json');
    if (!await mp3.exists() || !await meta.exists()) return null;
    return _parse(mp3, jsonDecode(await meta.readAsString()) as Map<String, dynamic>);
  }

  Future<PrayerRecording> fetch(int combatId, int day, PrayerVoice voice) async {
    final hit = await cached(combatId, day, voice);
    if (hit != null) return hit;
    final res = await _api.get<List<int>>(
      '/combats/$combatId/days/$day/audio/',
      queryParameters: {'voice': voice.name},
      // Première génération : la voix est synthétisée partie par partie.
      options: Options(responseType: ResponseType.bytes, receiveTimeout: const Duration(seconds: 150)),
    );
    final meta = {
      'parts': jsonDecode(res.headers.value('x-prayer-parts') ?? '[]'),
      'duration_ms': int.tryParse(res.headers.value('x-prayer-duration-ms') ?? '') ?? 0,
    };
    final mp3 = await _file(combatId, day, voice, 'mp3');
    await mp3.writeAsBytes(res.data!, flush: true);
    await (await _file(combatId, day, voice, 'json')).writeAsString(jsonEncode(meta), flush: true);
    return _parse(mp3, meta);
  }

  static PrayerRecording _parse(File file, Map<String, dynamic> meta) => PrayerRecording(
        file: file,
        parts: [
          for (final m in (meta['parts'] as List))
            (part: (m as Map)['part'] as String, start: Duration(milliseconds: m['start_ms'] as int)),
        ],
        duration: Duration(milliseconds: meta['duration_ms'] as int),
      );
}

final prayerAudioRepositoryProvider = Provider<PrayerAudioRepository?>((ref) {
  final user = ref.watch(authControllerProvider);
  if (user == null) return null;
  return PrayerAudioRepository(ref.watch(apiClientProvider), user.id);
});

/// Voix préférée pour la prière.
final prayerVoiceProvider = NotifierProvider<PrayerVoiceController, PrayerVoice>(PrayerVoiceController.new);

class PrayerVoiceController extends Notifier<PrayerVoice> {
  static const _key = 'prayer.voice';

  @override
  PrayerVoice build() => PrayerVoice.values.asNameMap()[ref.read(userStoreProvider).getSetting(_key)] ?? PrayerVoice.female;

  void set(PrayerVoice voice) {
    ref.read(userStoreProvider).setSetting(_key, voice.name);
    state = voice;
  }
}
