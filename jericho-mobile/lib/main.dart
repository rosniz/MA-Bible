import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:material_ui/material_ui.dart';

import 'core/audio/audio_cache.dart';
import 'core/language.dart';
import 'core/router.dart';
import 'core/storage/user_store.dart';
import 'core/storage/user_store_provider.dart';
import 'core/theme.dart';
import 'core/widgets/launch_intro.dart';
import 'features/home_widget/home_widget_sync.dart';
import 'features/offline/offline_sync.dart';
import 'features/sync/annotation_sync.dart';
import 'features/reminders/reminders.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  // Prière les yeux fermés : lecture en arrière-plan et sur l'écran verrouillé.
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.visiontech.jericho.prayer',
    androidNotificationChannelName: PlatformDispatcher.instance.locale.languageCode == 'en' ? 'Prayer' : 'Prière',
    androidNotificationOngoing: true,
  );
  final store = await UserStore.open();
  // Sans attendre : le ménage du cache des sons ne retarde pas le démarrage.
  setUpAudioCache();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: JColors.navBar,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(ProviderScope(overrides: [userStoreProvider.overrideWithValue(store)], child: const JerichoApp()));
}

class JerichoApp extends ConsumerWidget {
  const JerichoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(reminderSyncProvider); // rappels de prière tenus à jour
    ref.watch(homeWidgetSyncProvider); // widget d'écran d'accueil
    ref.watch(annotationSyncProvider); // surlignages, notes et favoris partagés avec le compte
    ref.watch(offlineSyncProvider); // étapes cochées hors ligne, jour en cours préparé à l'avance
    return MaterialApp.router(
      onGenerateTitle: (context) => L10n.of(context).appName,
      debugShowCheckedModeBanner: false,
      theme: buildJerichoTheme(),
      themeMode: ThemeMode.dark,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => LaunchIntro(child: child ?? const SizedBox.shrink()),
      supportedLocales: L10n.supportedLocales,
      localizationsDelegates: const [
        L10n.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      // Langue choisie dans « Moi » (par défaut celle du téléphone, sinon français).
      locale: ref.watch(appLocaleProvider),
    );
  }
}
