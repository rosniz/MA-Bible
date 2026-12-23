import 'dart:async';
import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/language.dart';
import '../../core/router.dart';
import '../../l10n/app_localizations.dart';
import '../bible/bible_providers.dart';
import '../bible/data/bible_repository.dart';
import '../combats/combat_providers.dart';
import '../combats/data/combat_models.dart';
import '../today/daily_verse.dart';
import '../today/today_screen.dart';

/// Nombre de jours préparés d'avance : le widget change de verset à minuit
/// même si l'app n'est pas ouverte.
const widgetHorizonDays = 14;

String _iso(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Données lues par le widget Android (voir JerichoWidget.kt).
Map<String, Object?> buildWidgetData({
  required DateTime now,
  required BibleRepository bible,
  required L10n l10n,
  required Locale locale,
  Combat? combat,
  DailyVerse? todayVerse,
}) {
  final today0 = DateTime(now.year, now.month, now.day);
  Map<String, String>? verseAt(DateTime date) {
    final v = date == today0 && todayVerse != null ? todayVerse : localDailyVerse(bible, date);
    return v == null ? null : {'text': v.text, 'ref': v.reference(bible, locale)};
  }

  final today = DateTime(now.year, now.month, now.day);
  return {
    'label': l10n.verseOfTheDay.toUpperCase(),
    'pray': l10n.widgetPray,
    'done': l10n.widgetDone,
    'days': [
      for (var i = 0; i < widgetHorizonDays; i++)
        () {
          final date = DateTime(today.year, today.month, today.day + i);
          final verse = verseAt(date);
          final n = combat == null ? null : (combat.currentDay + i).clamp(1, combat.durationDays);
          return {
            'date': _iso(date),
            ...?verse,
            if (combat != null) ...{'day': n, 'dayText': l10n.dayOf(n!, combat.durationDays)},
          };
        }(),
    ],
    // Versets qui défilent dans le widget et sur le fond d'écran.
    'rotation': [for (var i = 0; i < 30; i++) ?verseAt(DateTime(today.year, today.month, today.day + i))],
    if (combat != null)
      'combat': {
        'id': combat.id,
        'title': combat.title,
        'duration': combat.durationDays,
        'completed': combat.daysCompleted,
        'doneDate': combat.todayDone ? _iso(today) : null,
      },
  };
}

const _channel = MethodChannel('jericho/widget');

/// Ouvre l'aperçu système du fond d'écran animé Jéricho.
/// Renvoie faux si le téléphone ne propose pas les fonds d'écran animés.
Future<bool> openWallpaperPicker() async {
  try {
    return await _channel.invokeMethod<bool>('setWallpaper') ?? false;
  } on MissingPluginException {
    return false;
  } on PlatformException {
    return false;
  }
}

/// Garde le widget d'écran d'accueil à jour, et ouvre l'écran touché dans le widget.
/// À observer une fois, à la racine de l'app.
final homeWidgetSyncProvider = Provider<void>((ref) {
  const channel = _channel;
  // Les onglets s'ouvrent à leur place ; les autres écrans s'empilent par-dessus.
  const tabs = {'/today', '/bible', '/meditate', '/combats', '/me'};
  void open(String route) =>
      tabs.contains(route) ? ref.read(routerProvider).go(route) : ref.read(routerProvider).push(route);

  channel.setMethodCallHandler((call) async {
    if (call.method == 'open' && call.arguments is String) open(call.arguments as String);
  });

  Future<void> push() async {
    final bible = ref.read(bibleRepositoryProvider).value;
    if (bible == null) return;
    final combats = ref.read(combatsProvider);
    if (combats.isLoading && !combats.hasValue) return; // on attend la liste
    final locale = ref.read(appLocaleProvider);
    final data = buildWidgetData(
      now: DateTime.now(),
      bible: bible,
      l10n: lookupL10n(locale),
      locale: locale,
      combat: ref.read(currentCombatProvider),
      todayVerse: ref.read(combatVerseProvider).value,
    );
    try {
      await channel.invokeMethod('update', jsonEncode(data));
    } on MissingPluginException {
      // Tests et plateformes sans widget.
    } on PlatformException {
      // Widget indisponible : sans conséquence pour l'app.
    }
  }

  ref.listen(bibleRepositoryProvider, (_, _) => unawaited(push()));
  ref.listen(combatsProvider, (_, _) => unawaited(push()));
  ref.listen(combatVerseProvider, (_, _) => unawaited(push()));
  ref.listen(appLocaleProvider, (_, _) => unawaited(push()));
  unawaited(push());

  // App lancée en touchant le widget.
  unawaited(() async {
    try {
      final route = await channel.invokeMethod<String>('takeLaunchRoute');
      if (route != null) Future.delayed(const Duration(milliseconds: 300), () => open(route));
    } on MissingPluginException {
      // idem
    }
  }());
});
