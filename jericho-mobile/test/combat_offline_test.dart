import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jericho/core/storage/user_store.dart';
import 'package:jericho/features/combats/data/combat_models.dart';
import 'package:jericho/features/combats/data/combat_repository.dart';

/// Serveur factice : hors ligne, ou il applique les étapes reçues à son propre jour.
class _FakeServer implements HttpClientAdapter {
  bool online = false;
  final received = <Map<String, dynamic>>[];
  final steps = <String, bool>{};

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    if (!online) throw DioException.connectionError(requestOptions: options, reason: 'offline');
    final body = options.data as Map<String, dynamic>;
    received.add(body);
    steps[body['step'] as String] = body['done'] as bool;
    return ResponseBody.fromString(
      jsonEncode(_day(steps)),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, dynamic> _day(Map<String, bool> steps) => {
  'day': 2,
  'content': {'theme': 'Foi', 'meditation': '', 'prayer': {}, 'declaration': '', 'action': ''},
  'is_fallback': false,
  'steps': steps,
  'completed': DayStep.values.every((s) => steps[s.name] == true),
};

void main() {
  late UserStore store;
  late _FakeServer server;
  late CombatRepository repo;

  setUp(() {
    store = UserStore.inMemory();
    server = _FakeServer();
    repo = CombatRepository(Dio()..httpClientAdapter = server, store, 1);
    store.setSetting('combats.1.day.5.2', jsonEncode(_day({})));
  });

  test('sans réseau, l\'étape est cochée sur le téléphone puis envoyée dans l\'ordre', () async {
    final day = await repo.setStep(5, 2, DayStep.verse, true);
    expect(day.steps[DayStep.verse], isTrue);
    await repo.setStep(5, 2, DayStep.meditation, true);
    expect(repo.hasPendingSteps, isTrue);
    expect(repo.cachedDay(5, 2)!.steps[DayStep.meditation], isTrue);

    server.online = true;
    final sent = await repo.flushPendingSteps();
    expect(server.received.map((b) => b['step']), ['verse', 'meditation']);
    expect(repo.hasPendingSteps, isFalse);
    expect(sent['5.2']!.steps[DayStep.meditation], isTrue);
  });

  test('le jour est accompli hors ligne quand les 4 étapes sont cochées', () async {
    for (final s in DayStep.values) {
      await repo.setStep(5, 2, s, true);
    }
    expect(repo.cachedDay(5, 2)!.completed, isTrue);
  });

  test('avec réseau, rien ne reste en attente', () async {
    server.online = true;
    final day = await repo.setStep(5, 2, DayStep.prayer, true);
    expect(day.steps[DayStep.prayer], isTrue);
    expect(repo.hasPendingSteps, isFalse);
  });
}
