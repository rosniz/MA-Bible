import 'dart:async';
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../core/language.dart';
import '../../core/router.dart';
import '../../core/storage/user_store_provider.dart';
import '../../l10n/app_localizations.dart';
import '../combats/combat_providers.dart';
import 'reminder_plan.dart';

/// Heure du rappel choisie par la personne (null = pas de rappel).
final reminderTimeProvider = NotifierProvider<ReminderTimeController, ReminderTime?>(ReminderTimeController.new);

class ReminderTimeController extends Notifier<ReminderTime?> {
  static const _key = 'reminder.time';

  @override
  ReminderTime? build() {
    final raw = ref.read(userStoreProvider).getSetting(_key);
    final parts = raw?.split(':');
    if (parts == null || parts.length != 2) return null;
    final h = int.tryParse(parts[0]), m = int.tryParse(parts[1]);
    return h == null || m == null ? null : (hour: h, minute: m);
  }

  /// Active le rappel (demande l'autorisation si besoin) ou le coupe.
  /// Renvoie faux si Android a refusé l'autorisation.
  Future<bool> set(ReminderTime? time) async {
    if (time != null && !await ref.read(reminderServiceProvider).requestPermission()) return false;
    ref.read(userStoreProvider).setSetting(_key, time == null ? null : '${time.hour}:${time.minute}');
    state = time;
    return true;
  }
}

final reminderServiceProvider = Provider<ReminderService>((ref) => ReminderService());

/// Garde les rappels programmés en phase avec les combats et l'heure choisie.
/// À observer une fois, à la racine de l'app.
final reminderSyncProvider = Provider<void>((ref) {
  final service = ref.read(reminderServiceProvider);
  service.onOpen = (route) => ref.read(routerProvider).push(route);
  service.strings = () => lookupL10n(ref.read(appLocaleProvider));

  void sync() {
    final combats = ref.read(combatsProvider).value;
    if (combats == null) return; // pas encore chargés : on ne touche à rien
    unawaited(service.apply(planReminders(
      now: DateTime.now(),
      time: ref.read(reminderTimeProvider),
      combats: combats,
    )));
  }

  ref.listen(combatsProvider, (_, _) => sync());
  ref.listen(reminderTimeProvider, (_, _) => sync());
  ref.listen(appLocaleProvider, (_, _) => sync());
  unawaited(service.init().then((_) => sync()));
});

class ReminderService {
  static const _channelId = 'daily_prayer';
  static const _firstId = 1000;

  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  /// Ouverture d'un écran quand on touche une notification.
  void Function(String route)? onOpen;

  Future<void> init() => _ready ??= _init();

  Future<void> _init() async {
    tzdata.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (e) {
      debugPrint('Fuseau horaire inconnu, UTC utilisé : $e');
    }
    await _plugin.initialize(
      settings: const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')),
      onDidReceiveNotificationResponse: (r) {
        final route = r.payload;
        if (route != null) onOpen?.call(route);
      },
    );
    // App lancée en touchant une notification.
    final launch = await _plugin.getNotificationAppLaunchDetails();
    final route = launch?.notificationResponse?.payload;
    if ((launch?.didNotificationLaunchApp ?? false) && route != null) {
      Future.delayed(const Duration(milliseconds: 300), () => onOpen?.call(route));
    }
  }

  Future<bool> requestPermission() async {
    await init();
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    return await android?.requestNotificationsPermission() ?? true;
  }

  /// Remplace les rappels programmés par ceux du plan.
  Future<void> apply(List<PlannedReminder> plan) async {
    try {
      await init();
      for (var i = 0; i < reminderHorizonDays; i++) {
        await _plugin.cancel(id: _firstId + i);
      }
      final l10n = strings();
      final details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          l10n.reminderChannel,
          channelDescription: l10n.reminderChannelDescription,
          importance: Importance.high,
          priority: Priority.high,
          category: AndroidNotificationCategory.reminder,
        ),
      );
      for (var i = 0; i < plan.length; i++) {
        final r = plan[i];
        await _plugin.zonedSchedule(
          id: _firstId + i,
          scheduledDate: tz.TZDateTime.from(r.at, tz.local),
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: r.combat.title,
          body: l10n.reminderBody(r.day, r.combat.durationDays),
          payload: r.route,
        );
      }
    } catch (e) {
      debugPrint('Rappels non programmés : $e');
    }
  }

  /// Langue des notifications (réglée par reminderSyncProvider).
  L10n Function() strings = () => lookupL10n(const Locale('fr'));
}
