import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';

/// Catégories de combat, miroir du catalogue serveur (mêmes clés).
enum CombatCategory {
  altars(Icons.local_fire_department_rounded),
  blockages(Icons.door_front_door_rounded),
  generational(Icons.account_tree_rounded),
  deliverance(Icons.link_off_rounded),
  healing(Icons.healing_rounded),
  provision(Icons.grass_rounded),
  family(Icons.home_rounded),
  addiction(Icons.lock_open_rounded),
  direction(Icons.explore_rounded),
  other(Icons.shield_rounded);

  const CombatCategory(this.icon);

  final IconData icon;

  static CombatCategory parse(String? key) => values.asNameMap()[key] ?? other;

  String label(L10n l10n) => switch (this) {
    altars => l10n.catAltars,
    blockages => l10n.catBlockages,
    generational => l10n.catGenerational,
    deliverance => l10n.catDeliverance,
    healing => l10n.catHealing,
    provision => l10n.catProvision,
    family => l10n.catFamily,
    addiction => l10n.catAddiction,
    direction => l10n.catDirection,
    other => l10n.catOther,
  };

  String detail(L10n l10n) => switch (this) {
    altars => l10n.catAltarsDetail,
    blockages => l10n.catBlockagesDetail,
    generational => l10n.catGenerationalDetail,
    deliverance => l10n.catDeliveranceDetail,
    healing => l10n.catHealingDetail,
    provision => l10n.catProvisionDetail,
    family => l10n.catFamilyDetail,
    addiction => l10n.catAddictionDetail,
    direction => l10n.catDirectionDetail,
    other => l10n.catOtherDetail,
  };
}

enum CombatStatus { active, victory, abandoned }

class DaySummary {
  const DaySummary({required this.day, required this.available, required this.completed, this.theme});

  factory DaySummary.fromJson(Map<String, dynamic> j) => DaySummary(
    day: j['day'] as int,
    available: j['available'] as bool? ?? false,
    completed: j['completed'] as bool? ?? false,
    theme: j['theme'] as String?,
  );

  final int day;
  final bool available;
  final bool completed;
  final String? theme;
}

class Combat {
  const Combat({
    required this.id,
    required this.category,
    required this.title,
    required this.intention,
    required this.durationDays,
    required this.startedOn,
    required this.status,
    required this.currentDay,
    required this.daysCompleted,
    required this.streak,
    required this.days,
    this.victoryAt,
    this.testimony = '',
  });

  factory Combat.fromJson(Map<String, dynamic> j) => Combat(
    id: j['id'] as int,
    category: CombatCategory.parse(j['category'] as String?),
    title: j['title'] as String,
    intention: (j['intention'] as String?) ?? '',
    durationDays: j['duration_days'] as int,
    startedOn: DateTime.parse(j['started_on'] as String),
    status: CombatStatus.values.asNameMap()[j['status']] ?? CombatStatus.active,
    currentDay: j['current_day'] as int,
    daysCompleted: j['days_completed'] as int,
    streak: j['streak'] as int? ?? 0,
    days: [for (final d in (j['days'] as List? ?? const [])) DaySummary.fromJson(d as Map<String, dynamic>)],
    victoryAt: j['victory_at'] == null ? null : DateTime.parse(j['victory_at'] as String).toLocal(),
    testimony: (j['testimony'] as String?) ?? '',
  );

  final int id;
  final CombatCategory category;
  final String title;
  final String intention;
  final int durationDays;
  final DateTime startedOn;
  final CombatStatus status;
  final int currentDay;
  final int daysCompleted;
  final int streak;
  final List<DaySummary> days;
  final DateTime? victoryAt;
  final String testimony;

  bool get isActive => status == CombatStatus.active;

  /// Le jour en cours est-il déjà accompli ?
  bool get todayDone => days.length >= currentDay && days[currentDay - 1].completed;

  /// Part de la muraille tombée (1 quand la victoire est proclamée).
  double get progress => status == CombatStatus.victory ? 1 : daysCompleted / durationDays;
}

/// Étapes à cocher chaque jour, dans l'ordre d'affichage.
enum DayStep { verse, meditation, prayer, action }

/// Les 5 temps de la prière, dans l'ordre où elle se prie.
enum PrayerPart { praise, repentance, proclamation, warfare, thanksgiving }

class CombatVerse {
  const CombatVerse({
    required this.bookId,
    required this.chapter,
    required this.verseStart,
    required this.verseEnd,
    required this.text,
  });

  factory CombatVerse.fromJson(Map<String, dynamic> j) => CombatVerse(
    bookId: j['book_id'] as int,
    chapter: j['chapter'] as int,
    verseStart: j['verse_start'] as int,
    verseEnd: j['verse_end'] as int,
    text: j['text'] as String,
  );

  final int bookId;
  final int chapter;
  final int verseStart;
  final int verseEnd;
  final String text;

  String get span => verseEnd == verseStart ? '$verseStart' : '$verseStart-$verseEnd';
}

class CombatDay {
  const CombatDay({
    required this.day,
    required this.theme,
    required this.verse,
    required this.meditation,
    required this.prayer,
    required this.declaration,
    required this.action,
    required this.isFallback,
    required this.steps,
    required this.completed,
  });

  factory CombatDay.fromJson(Map<String, dynamic> j) {
    final c = j['content'] as Map<String, dynamic>;
    final prayer = (c['prayer'] as Map?)?.cast<String, dynamic>() ?? const {};
    final steps = (j['steps'] as Map?)?.cast<String, dynamic>() ?? const {};
    return CombatDay(
      day: j['day'] as int,
      theme: (c['theme'] as String?) ?? '',
      verse: c['verse'] == null ? null : CombatVerse.fromJson(c['verse'] as Map<String, dynamic>),
      meditation: (c['meditation'] as String?) ?? '',
      prayer: {for (final p in PrayerPart.values) p: (prayer[p.name] as String?) ?? ''},
      declaration: (c['declaration'] as String?) ?? '',
      action: (c['action'] as String?) ?? '',
      isFallback: j['is_fallback'] as bool? ?? false,
      steps: {for (final s in DayStep.values) s: steps[s.name] == true},
      completed: j['completed'] as bool? ?? false,
    );
  }

  final int day;
  final String theme;
  final CombatVerse? verse;
  final String meditation;
  final Map<PrayerPart, String> prayer;
  final String declaration;
  final String action;
  final bool isFallback;
  final Map<DayStep, bool> steps;
  final bool completed;

  /// La prière entière, d'un seul tenant, pour la lecture à voix haute.
  String get fullPrayer => PrayerPart.values.map((p) => prayer[p]).where((t) => t != null && t.isNotEmpty).join('\n\n');
}

enum JournalKind { sign, progress, note }

class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.kind,
    required this.text,
    required this.createdAt,
    this.dayNumber,
  });

  factory JournalEntry.fromJson(Map<String, dynamic> j) => JournalEntry(
    id: j['id'] as int,
    kind: JournalKind.values.asNameMap()[j['kind']] ?? JournalKind.note,
    text: j['text'] as String,
    createdAt: DateTime.parse(j['created_at'] as String).toLocal(),
    dayNumber: j['day_number'] as int?,
  );

  final int id;
  final JournalKind kind;
  final String text;
  final DateTime createdAt;
  final int? dayNumber;
}
