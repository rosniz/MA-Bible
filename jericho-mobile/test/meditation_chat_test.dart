import 'package:dio/dio.dart';
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jericho/core/storage/user_store.dart';
import 'package:jericho/core/storage/user_store_provider.dart';
import 'package:jericho/core/theme.dart';
import 'package:jericho/features/meditate/data/meditation.dart';
import 'package:jericho/features/meditate/meditate_providers.dart';
import 'package:jericho/features/meditate/presentation/meditation_chat_screen.dart';
import 'package:jericho/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class _FakeRepo extends MeditationRepository {
  _FakeRepo() : super(Dio());

  final sent = <String>[];

  Map<String, dynamic> _msg(String role, String text) =>
      {'role': role, 'text': text, 'verses': const [], 'suggestions': role == 'assistant' ? ['Prie avec moi'] : const []};

  @override
  Future<MeditationSession> start(MeditationStart from, String text, {required String profile, required String language}) async {
    sent.add(text);
    return MeditationSession.fromJson({
      'id': 7, 'title': 'La paix du Christ', 'preview': '', 'updated_at': '2026-12-22T10:00:00Z', 'passage': null,
      'messages': [_msg('user', text), _msg('assistant', 'Que ta paix soit gardée.')],
    });
  }

  @override
  Future<List<MeditationMessage>> send(int id, String text) async {
    sent.add(text);
    return [MeditationMessage.fromJson(_msg('user', text)), MeditationMessage.fromJson(_msg('assistant', 'Amen.'))];
  }
}

void main() {
  testWidgets('Méditation libre : relance, réponse du guide, puis suite', (tester) async {
    final repo = _FakeRepo();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        userStoreProvider.overrideWithValue(UserStore.inMemory()),
        meditationRepositoryProvider.overrideWithValue(repo),
        meditationsProvider.overrideWith((ref) async => const []),
      ],
      child: MaterialApp(
        theme: buildJerichoTheme(),
        locale: const Locale('fr'),
        localizationsDelegates: const [L10n.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate],
        supportedLocales: L10n.supportedLocales,
        home: const MeditationChatScreen(),
      ),
    ));
    await tester.pump();
    tester.takeException(); // avertissement Cupertino sans effet ici

    await tester.tap(find.text("J'ai besoin de paix"));
    await tester.pump();
    await tester.pump();
    expect(repo.sent, ["J'ai besoin de paix"]);
    expect(find.text('Que ta paix soit gardée.'), findsOneWidget);
    expect(find.text('La paix du Christ'), findsOneWidget); // titre de la session

    await tester.tap(find.text('Prie avec moi'));
    await tester.pump();
    await tester.pump();
    expect(repo.sent.last, 'Prie avec moi');
    expect(find.text('Amen.'), findsOneWidget);
  });
}
