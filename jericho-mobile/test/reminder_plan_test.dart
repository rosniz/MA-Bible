import 'package:flutter_test/flutter_test.dart';
import 'package:jericho/features/combats/data/combat_models.dart';
import 'package:jericho/features/reminders/reminder_plan.dart';

Combat _combat({int id = 1, String start = '2026-12-22', int duration = 7, bool todayDone = false, String status = 'active'}) =>
    Combat.fromJson({
      'id': id, 'category': 'healing', 'title': 'C$id', 'intention': '', 'duration_days': duration,
      'started_on': start, 'status': status, 'victory_at': null, 'testimony': '',
      'current_day': 1, 'days_completed': todayDone ? 1 : 0, 'streak': 0,
      'days': [for (var d = 1; d <= duration; d++) {'day': d, 'available': d == 1, 'completed': todayDone && d == 1, 'theme': null}],
    });

void main() {
  const six = (hour: 6, minute: 0);
  final morning = DateTime(2026, 12, 22, 5, 0);

  test('sans heure ou sans combat en cours : aucun rappel', () {
    expect(planReminders(now: morning, time: null, combats: [_combat()]), isEmpty);
    expect(planReminders(now: morning, time: six, combats: [_combat(status: 'victory')]), isEmpty);
  });

  test('un rappel par jour jusqu\'à la fin du combat, avec le bon numéro', () {
    final plan = planReminders(now: morning, time: six, combats: [_combat()]);
    expect(plan.length, 7);
    expect(plan.first.at, DateTime(2026, 12, 22, 6));
    expect(plan.first.day, 1);
    expect(plan.last.day, 7);
    expect(plan.last.route, '/combat/1/day/7');
  });

  test('heure passée ou jour accompli : pas de rappel aujourd\'hui', () {
    final late = planReminders(now: DateTime(2026, 12, 22, 7), time: six, combats: [_combat()]);
    expect(late.first.day, 2);
    final done = planReminders(now: morning, time: six, combats: [_combat(todayDone: true)]);
    expect(done.first.day, 2);
  });

  test('limité à 14 jours, combat le plus récent en premier', () {
    final plan = planReminders(now: morning, time: six, combats: [_combat(id: 9, duration: 40), _combat(id: 2, duration: 40)]);
    expect(plan.length, reminderHorizonDays);
    expect(plan.every((r) => r.combat.id == 9), isTrue);
  });

  test('passage de mois correct', () {
    final plan = planReminders(now: DateTime(2026, 12, 30, 5), time: six, combats: [_combat(start: '2026-12-30')]);
    expect(plan[2].at, DateTime(2027, 1, 1, 6));
    expect(plan[2].day, 3);
  });
}
