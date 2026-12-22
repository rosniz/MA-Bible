import '../combats/data/combat_models.dart';

/// Heure du rappel quotidien (heure locale du téléphone).
typedef ReminderTime = ({int hour, int minute});

/// Un rappel à programmer : quel jour de quel combat, à quel moment.
class PlannedReminder {
  const PlannedReminder({required this.at, required this.combat, required this.day});

  final DateTime at;
  final Combat combat;
  final int day;

  String get route => '/combat/${combat.id}/day/$day';
}

/// Nombre de jours programmés d'avance. L'app recalcule la liste à chaque
/// ouverture : il suffit de l'ouvrir une fois toutes les deux semaines.
const reminderHorizonDays = 14;

/// Calcule les rappels des prochains jours.
///
/// - Le combat mis en avant est le plus récent des combats en cours.
/// - Pas de rappel aujourd'hui si l'heure est passée ou si le jour est
///   déjà accompli, ni après le dernier jour du combat.
List<PlannedReminder> planReminders({
  required DateTime now,
  required ReminderTime? time,
  required List<Combat> combats,
  int horizon = reminderHorizonDays,
}) {
  if (time == null) return const [];
  final active = combats.where((c) => c.isActive).toList();
  if (active.isEmpty) return const [];

  final today = DateTime(now.year, now.month, now.day);
  final result = <PlannedReminder>[];
  for (var offset = 0; offset < horizon; offset++) {
    final date = DateTime(today.year, today.month, today.day + offset);
    final at = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    if (!at.isAfter(now)) continue;

    for (final c in active) {
      final start = DateTime(c.startedOn.year, c.startedOn.month, c.startedOn.day);
      final day = DateTime.utc(date.year, date.month, date.day)
              .difference(DateTime.utc(start.year, start.month, start.day))
              .inDays +
          1;
      if (day < 1 || day > c.durationDays) continue;
      if (offset == 0 && c.todayDone) continue;
      result.add(PlannedReminder(at: at, combat: c, day: day));
      break; // un seul rappel par jour, pour le combat le plus récent
    }
  }
  return result;
}
