import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jericho/core/storage/user_store.dart';
import 'package:jericho/core/storage/user_store_provider.dart';
import 'package:jericho/core/theme.dart';
import 'package:jericho/features/auth/auth_controller.dart';
import 'package:jericho/features/combats/combat_providers.dart';
import 'package:jericho/features/combats/data/combat_models.dart';
import 'package:jericho/features/combats/presentation/combats_screen.dart';
import 'package:jericho/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class _FakeAuth extends AuthController {
  @override
  AuthUser? build() => const AuthUser(id: 1, email: 'a@b.c', firstName: 'A');
}

class _FakeCombats extends CombatsController {
  @override
  Future<List<Combat>> build() async => [
        Combat.fromJson({
          'id': 5, 'category': 'altars', 'title': 'Brisé la dépendance', 'intention': '',
          'duration_days': 21, 'started_on': '2026-12-22', 'status': 'active',
          'victory_at': null, 'testimony': '', 'current_day': 1, 'days_completed': 0, 'streak': 0,
          'days': [for (var d = 1; d <= 21; d++) {'day': d, 'available': d == 1, 'completed': false, 'theme': null}],
        }),
      ];
}

void main() {
  testWidgets('Combats connecté : la carte du combat s\'affiche', (tester) async {
    await tester.binding.setSurfaceSize(const Size(412, 915));
    await tester.pumpWidget(ProviderScope(
      overrides: [
        userStoreProvider.overrideWithValue(UserStore.inMemory()),
        authControllerProvider.overrideWith(_FakeAuth.new),
        combatsProvider.overrideWith(_FakeCombats.new),
      ],
      child: MaterialApp(
        theme: buildJerichoTheme(),
        locale: const Locale('fr'),
        localizationsDelegates: const [L10n.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate],
        supportedLocales: L10n.supportedLocales,
        home: const CombatsScreen(),
      ),
    ));
    await tester.pumpAndSettle();
    // Seul l'avertissement des traductions Cupertino (non utilisées) est toléré ;
    // toute autre erreur (mise en page…) fait échouer le test.
    final error = tester.takeException();
    expect(error == null || '$error'.contains('localization delegates'), isTrue, reason: '$error');
    expect(find.text('Mes combats en cours (1)'), findsOneWidget);
    expect(find.text('En cours'), findsOneWidget);
  });
}
