import 'package:dio/dio.dart';
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jericho/core/storage/user_store.dart';
import 'package:jericho/core/storage/user_store_provider.dart';
import 'package:jericho/core/theme.dart';
import 'package:jericho/features/combats/data/combat_models.dart';
import 'package:jericho/features/meditate/data/meditation.dart';
import 'package:jericho/features/meditate/meditate_providers.dart';
import 'package:jericho/features/meditate/presentation/meditation_chat_screen.dart';
import 'package:jericho/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class _FakeRepo extends MeditationRepository {
  _FakeRepo(UserStore store) : super(Dio(), store, 1);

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
    final repo = _FakeRepo(UserStore.inMemory());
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

  testWidgets('Sans compte : messages gratuits, puis invitation à créer un compte', (tester) async {
    final guest = _FakeGuest();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        userStoreProvider.overrideWithValue(UserStore.inMemory()),
        meditationRepositoryProvider.overrideWithValue(null),
        guestMeditationProvider.overrideWithValue(guest),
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
    tester.takeException();
    expect(find.textContaining('Mode invité'), findsOneWidget);

    await tester.tap(find.text("J'ai besoin de paix"));
    await tester.pump();
    await tester.pump();
    expect(find.text('Sa paix garde ton cœur.'), findsOneWidget);
    expect(find.textContaining('encore 2 messages gratuits'), findsOneWidget);

    await tester.tap(find.text('Prie avec moi'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Tes méditations gratuites du jour sont utilisées'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(guest.histories.last.length, 2); // l'échange précédent est renvoyé au guide
  });
}

class _FakeGuest extends GuestMeditation {
  _FakeGuest() : super(Dio(), 'test-device-0000000');

  final histories = <List<MeditationMessage>>[];

  @override
  Future<({MeditationMessage reply, String title, CombatVerse? passage, int remaining})> send(
    MeditationStart from,
    String text,
    List<MeditationMessage> history, {
    required String profile,
    required String language,
  }) async {
    histories.add([...history]);
    if (histories.length > 1) throw const GuestLimitReached();
    return (
      reply: const MeditationMessage(fromGuide: true, text: 'Sa paix garde ton cœur.', suggestions: ['Prie avec moi']),
      title: 'La paix',
      passage: null,
      remaining: 2,
    );
  }
}

