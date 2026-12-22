import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jericho/features/prayer/prayer_audio.dart';

/// Faux serveur : renvoie un MP3 factice et les en-têtes de la chronologie.
class _FakeAdapter implements HttpClientAdapter {
  int calls = 0;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancelFuture) async {
    calls++;
    return ResponseBody.fromBytes([0xFF, 0xFB, 1, 2, 3], 200, headers: {
      'content-type': ['audio/mpeg'],
      'x-prayer-parts': ['[{"part":"intro","start_ms":0},{"part":"verse","start_ms":4000},{"part":"praise","start_ms":12000}]'],
      'x-prayer-duration-ms': ['20000'],
    });
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('la prière est téléchargée une fois puis relue depuis le téléphone', () async {
    final dir = await Directory.systemTemp.createTemp('prayer');
    addTearDown(() => dir.delete(recursive: true));
    final adapter = _FakeAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))..httpClientAdapter = adapter;
    final repo = PrayerAudioRepository(dio, 1, baseDir: () async => dir);

    final rec = await repo.fetch(5, 2, PrayerVoice.female);
    expect(await rec.file.length(), 5);
    expect(rec.duration, const Duration(seconds: 20));
    expect(rec.parts.map((p) => p.part), ['intro', 'verse', 'praise']);
    expect(rec.partAt(Duration.zero), 0);
    expect(rec.partAt(const Duration(seconds: 5)), 1);
    expect(rec.partAt(const Duration(seconds: 19)), 2);

    await repo.fetch(5, 2, PrayerVoice.female);
    expect(adapter.calls, 1); // relu depuis le cache
    expect(await repo.cached(5, 2, PrayerVoice.male), isNull); // autre voix : pas encore
  });
}
