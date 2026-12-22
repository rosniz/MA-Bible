import 'package:flutter_test/flutter_test.dart';
import 'package:jericho/features/combats/data/combat_models.dart';
import 'package:jericho/features/combats/presentation/wall_widget.dart';
import 'package:material_ui/material_ui.dart';

Map<String, dynamic> combatJson({String status = 'active', int completed = 2}) => {
      'id': 4,
      'category': 'generational',
      'title': 'Briser le cycle',
      'intention': '',
      'duration_days': 7,
      'started_on': '2026-12-20',
      'status': status,
      'profile': 'adult',
      'language': 'fr',
      'victory_at': null,
      'testimony': '',
      'current_day': 3,
      'days_completed': completed,
      'streak': 2,
      'days': [
        for (var d = 1; d <= 7; d++)
          {'day': d, 'available': d <= 3, 'completed': d <= completed, 'theme': null},
      ],
      'created_at': '2026-12-20T08:00:00Z',
    };

void main() {
  test('Combat : lecture, progression, jour accompli', () {
    final c = Combat.fromJson(combatJson());
    expect(c.category, CombatCategory.generational);
    expect(c.isActive, isTrue);
    expect(c.progress, closeTo(2 / 7, 1e-9));
    expect(c.todayDone, isFalse);
    expect(Combat.fromJson(combatJson(completed: 3)).todayDone, isTrue);
    expect(Combat.fromJson(combatJson(status: 'victory')).progress, 1);
  });

  test('Catégorie inconnue → autre', () {
    expect(CombatCategory.parse('nouvelle'), CombatCategory.other);
  });

  test('CombatDay : prière en 5 temps dans l\'ordre', () {
    final day = CombatDay.fromJson({
      'day': 3,
      'is_fallback': false,
      'completed': false,
      'steps': {'verse': true, 'meditation': false, 'prayer': false, 'action': false},
      'content': {
        'theme': 'Fondations',
        'verse': {'book_id': 47, 'chapter': 5, 'verse_start': 17, 'verse_end': 18, 'reference': '2 Co 5:17-18', 'text': 'T'},
        'meditation': 'M',
        'prayer': {'thanksgiving': 'E', 'praise': 'A', 'repentance': 'B', 'proclamation': 'C', 'warfare': 'D'},
        'declaration': 'Decl',
        'action': 'Act',
      },
    });
    expect(day.verse!.span, '17-18');
    expect(day.steps[DayStep.verse], isTrue);
    expect(day.fullPrayer, 'A\n\nB\n\nC\n\nD\n\nE');
  });

  testWidgets('La muraille se dessine pour 7, 21 et 40 jours', (tester) async {
    for (final n in [7, 21, 40]) {
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: JerichoWall(stones: n, fallen: n ~/ 2, seed: 1))));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
