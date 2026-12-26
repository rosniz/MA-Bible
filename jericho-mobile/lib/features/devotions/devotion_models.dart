/// Rendez-vous du matin et du soir.
enum DevotionSlot { morning, evening }

enum DevotionLength { short, full }

/// Le rendez-vous d'un jour, tel que le serveur l'a écrit.
class Devotion {
  const Devotion({
    required this.date,
    required this.slot,
    required this.length,
    required this.title,
    required this.theme,
    required this.adoration,
    required this.verseReference,
    required this.verseText,
    required this.prayer,
    this.meditation = '',
    this.declaration = '',
    this.gratitude = '',
    this.examen = const [],
    this.blessing = '',
    this.isFallback = false,
  });

  factory Devotion.fromJson(Map<String, dynamic> j) {
    final verse = (j['verse'] as Map?)?.cast<String, dynamic>() ?? const {};
    String s(String k) => (j[k] as String? ?? '').trim();
    return Devotion(
      date: DateTime.parse(j['date'] as String),
      slot: DevotionSlot.values.byName(j['slot'] as String),
      length: DevotionLength.values.asNameMap()[j['length']] ?? DevotionLength.full,
      title: s('title'),
      theme: s('theme'),
      adoration: s('adoration'),
      verseReference: (verse['reference'] as String? ?? '').trim(),
      verseText: (verse['text'] as String? ?? '').trim(),
      prayer: s('prayer'),
      meditation: s('meditation'),
      declaration: s('declaration'),
      gratitude: s('gratitude'),
      examen: [for (final q in (j['examen'] as List? ?? const [])) '$q'],
      blessing: s('blessing'),
      isFallback: j['is_fallback'] as bool? ?? false,
    );
  }

  final DateTime date;
  final DevotionSlot slot;
  final DevotionLength length;
  final String title;
  final String theme;
  final String adoration;
  final String verseReference;
  final String verseText;
  final String prayer;
  final String meditation;
  final String declaration;
  final String gratitude;
  final List<String> examen;
  final String blessing;
  final bool isFallback;

  /// Texte affiché pendant une partie lue (clé de partie du serveur).
  String textOf(String part) => switch (part) {
    'adoration' => adoration,
    'gratitude' => gratitude,
    'examen' => examen.join('\n\n'),
    'verse' => verseText,
    'meditation' => meditation,
    'prayer' => prayer,
    'declaration' => declaration,
    'blessing' => blessing,
    _ => '',
  };
}

/// Jour local au format du serveur (aaaa-mm-jj).
String devotionDay(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Thème du jour (comme sur le serveur), affiché sans attendre le réseau.
String devotionTheme(DevotionSlot slot, DateTime day, String lang) {
  const morning = [
    ('Confier sa semaine à Dieu', 'Entrusting the week to God'),
    ('Demander la sagesse', 'Asking for wisdom'),
    ('La protection divine', "God's protection"),
    ('Le travail et la réussite', 'Work and fruitfulness'),
    ('La foi et la persévérance', 'Faith and perseverance'),
    ('La famille et les bénédictions', 'Family and blessings'),
    ('Reconnaissance et communion avec Dieu', 'Gratitude and communion with God'),
  ];
  const evening = [
    ('Déposer ses inquiétudes', 'Laying down our worries'),
    ('La protection durant la nuit', 'Protection through the night'),
    ('Prier pour sa famille', 'Praying for our family'),
    ('Le pardon reçu et donné', 'Forgiveness received and given'),
    ('Retrouver la paix intérieure', 'Finding inner peace'),
    ('Reconnaissance pour la semaine', 'Thankful for the week'),
    ('Le repos en Dieu', 'Resting in God'),
  ];
  final t = (slot == DevotionSlot.morning ? morning : evening)[day.weekday - 1];
  return lang == 'en' ? t.$2 : t.$1;
}

/// Durée approximative, en minutes.
int devotionMinutes(DevotionSlot slot, DevotionLength length) => switch ((slot, length)) {
  (DevotionSlot.morning, DevotionLength.full) => 16,
  (DevotionSlot.evening, DevotionLength.full) => 15,
  _ => 7,
};
