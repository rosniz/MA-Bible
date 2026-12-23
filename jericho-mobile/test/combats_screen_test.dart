import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jericho/core/storage/user_store.dart';
import 'package:jericho/core/storage/user_store_provider.dart';
import 'package:jericho/core/theme.dart';
import 'package:jericho/features/combats/presentation/combats_screen.dart';
import 'package:jericho/features/combats/presentation/new_combat_screen.dart';
import 'package:jericho/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(Widget child) => ProviderScope(
      overrides: [userStoreProvider.overrideWithValue(UserStore.inMemory())],
      child: MaterialApp(
        theme: buildJerichoTheme(),
        locale: const Locale('fr'),
        localizationsDelegates: const [L10n.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate],
        supportedLocales: L10n.supportedLocales,
        home: child,
      ),
    );

void main() {
  testWidgets('Combats sans compte : invitation à créer un compte', (tester) async {
    await tester.pumpWidget(_app(const CombatsScreen()));
    await tester.pumpAndSettle();
    tester.takeException(); // avertissement Cupertino sans effet ici
    expect(find.text('Un compte pour tes combats'), findsOneWidget);
    expect(find.text('Créer mon compte'), findsOneWidget);
  });

  testWidgets('Nouveau combat : la catégorie mène à l\'étape suivante', (tester) async {
    await tester.pumpWidget(_app(const NewCombatScreen()));
    await tester.pumpAndSettle();
    tester.takeException();
    await tester.tap(find.text('Briser les autels'));
    await tester.pump();
    // Le bouton est en bas de la liste, construite au fil du défilement.
    final next = find.text('Continuer');
    await tester.scrollUntilVisible(next, 300, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(next);
    // Pas de pumpAndSettle : le curseur du champ clignote sans fin.
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Dis-le avec tes mots'), findsOneWidget);
  });
}
