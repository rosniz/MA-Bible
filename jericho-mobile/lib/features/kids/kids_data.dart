import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/language.dart';
import '../../core/storage/user_store_provider.dart';
import '../bible/bible_providers.dart';
import '../bible/data/bible_models.dart';

// ── Histoires ───────────────────────────────────────────────────────────────

/// Une histoire biblique racontée aux enfants (assets/kids/stories.json).
class KidsStory {
  const KidsStory({
    required this.id,
    required this.icon,
    required this.colors,
    required this.passage,
    required this.passageEnd,
    required this.memory,
    required this.memoryExcerpt,
    required this.title,
    required this.paragraphs,
    required this.question,
    required this.prayer,
  });

  factory KidsStory.fromJson(Map<String, dynamic> j, String lang) {
    final t = (j[lang] ?? j['fr']) as Map<String, dynamic>;
    final p = j['passage'] as Map<String, dynamic>;
    final m = j['memory'] as Map<String, dynamic>;
    Color hex(String s) => Color(int.parse('FF${s.substring(1)}', radix: 16));
    return KidsStory(
      id: j['id'] as String,
      icon: j['icon'] as String,
      colors: [for (final c in j['colors'] as List) hex(c as String)],
      passage: (bookId: p['book'] as int, chapter: p['chapter'] as int, verse: p['from'] as int),
      passageEnd: p['to'] as int,
      memory: (bookId: m['book'] as int, chapter: m['chapter'] as int, verse: m['verse'] as int),
      memoryExcerpt: _capitalize((m[lang] ?? m['fr']) as String),
      title: t['title'] as String,
      paragraphs: (t['text'] as String).split('\n\n'),
      question: t['question'] as String,
      prayer: t['prayer'] as String,
    );
  }

  final String id;
  final String icon;
  final List<Color> colors;

  /// Passage de la Bible (numérotation Segond).
  final VerseRef passage;
  final int passageEnd;

  /// Verset à apprendre (numérotation Segond) et l'extrait retenu, mot pour mot.
  final VerseRef memory;
  final String memoryExcerpt;

  final String title;
  final List<String> paragraphs;
  final String question;
  final String prayer;

  static String _capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  IconData get iconData => switch (icon) {
    'creation' => Icons.public_rounded,
    'noah' => Icons.sailing_rounded,
    'stars' => Icons.auto_awesome_rounded,
    'joseph' => Icons.checkroom_rounded,
    'basket' => Icons.shopping_basket_rounded,
    'waves' => Icons.waves_rounded,
    'walls' => Icons.fort_rounded,
    'ear' => Icons.hearing_rounded,
    'sling' => Icons.sports_handball_rounded,
    'lion' => Icons.pets_rounded,
    'fish' => Icons.set_meal_rounded,
    'star' => Icons.star_rounded,
    'temple' => Icons.account_balance_rounded,
    'heart' => Icons.volunteer_activism_rounded,
    'storm' => Icons.thunderstorm_rounded,
    'bread' => Icons.bakery_dining_rounded,
    'tree' => Icons.park_rounded,
    'sheep' => Icons.cruelty_free_rounded,
    'children' => Icons.diversity_3_rounded,
    'sunrise' => Icons.wb_twilight_rounded,
    _ => Icons.menu_book_rounded,
  };
}

final kidsStoriesProvider = FutureProvider<List<KidsStory>>((ref) async {
  final lang = ref.watch(appLocaleProvider).languageCode == 'en' ? 'en' : 'fr';
  final raw = jsonDecode(await rootBundle.loadString('assets/kids/stories.json')) as List;
  return [for (final s in raw) KidsStory.fromJson(s as Map<String, dynamic>, lang)];
});

final kidsStoryProvider = FutureProvider.family<KidsStory?, String>((ref, id) async {
  for (final s in await ref.watch(kidsStoriesProvider.future)) {
    if (s.id == id) return s;
  }
  return null;
});

/// L'histoire du jour : elle change chaque jour, dans l'ordre de la liste.
KidsStory storyOfTheDay(List<KidsStory> stories, DateTime day) =>
    stories[DateTime.utc(day.year, day.month, day.day).difference(DateTime.utc(2026)).inDays % stories.length];

/// Référence lisible du verset à apprendre, dans la Bible affichée (« Psaumes 56:3 »).
final kidsMemoryRefProvider = FutureProvider.family<String, VerseRef>((ref, lsg) async {
  final repo = await ref.watch(bibleRepositoryProvider.future);
  final r = repo.fromLsg(lsg);
  final locale = ref.watch(appLocaleProvider);
  return '${repo.book(r.bookId).name(locale)} ${r.chapter}:${r.verse}';
});

// ── Mode enfant et verrou parent ────────────────────────────────────────────

final kidsModeProvider = NotifierProvider<KidsMode, bool>(KidsMode.new);

/// Mode enfant : accueil des enfants (histoires, jeu du verset, étoiles) et réglages du
/// compte protégés par un code parent à 4 chiffres. Seule l'empreinte du code est gardée.
class KidsMode extends Notifier<bool> {
  static const _onKey = 'kids.enabled';
  static const _pinKey = 'kids.pin';

  @override
  bool build() => ref.read(userStoreProvider).getSetting(_onKey) == '1';

  static String _hash(String salt, String pin) => sha256.convert(utf8.encode('$salt:$pin')).toString();

  /// Active le mode enfant avec un nouveau code parent.
  void enable(String pin) {
    final rnd = Random.secure();
    final salt = List.generate(16, (_) => rnd.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
    ref.read(userStoreProvider)
      ..setSetting(_pinKey, '$salt:${_hash(salt, pin)}')
      ..setSetting(_onKey, '1');
    state = true;
  }

  bool checkPin(String pin) {
    final saved = ref.read(userStoreProvider).getSetting(_pinKey);
    if (saved == null) return true;
    final i = saved.indexOf(':');
    return _hash(saved.substring(0, i), pin) == saved.substring(i + 1);
  }

  /// Quitte le mode enfant (le code a été vérifié par l'appelant).
  void disable() {
    ref.read(userStoreProvider)
      ..setSetting(_onKey, null)
      ..setSetting(_pinKey, null);
    state = false;
  }
}

// ── Étoiles et badges ───────────────────────────────────────────────────────

enum KidsBadge {
  firstStory(Icons.menu_book_rounded),
  fiveStories(Icons.local_library_rounded),
  allStories(Icons.workspace_premium_rounded),
  firstVerse(Icons.psychology_rounded),
  fiveVerses(Icons.emoji_objects_rounded),
  stars50(Icons.star_half_rounded),
  stars100(Icons.stars_rounded),
  streak3(Icons.local_fire_department_rounded),
  streak7(Icons.whatshot_rounded),
  prayer7(Icons.front_hand_rounded);

  const KidsBadge(this.icon);
  final IconData icon;
}

/// Ce que l'enfant a fait. Les étoiles ne se gagnent qu'une fois par action et par jour.
class KidsRewardsState {
  const KidsRewardsState({
    this.stars = 0,
    this.earned = const {},
    this.days = const {},
    this.stories = const {},
    this.verses = const {},
    this.prayerDays = const {},
  });

  factory KidsRewardsState.fromJson(Map<String, dynamic> j) {
    Set<String> set(String k) => {for (final v in (j[k] as List? ?? const [])) v as String};
    return KidsRewardsState(
      stars: j['stars'] as int? ?? 0,
      earned: set('earned'),
      days: set('days'),
      stories: set('stories'),
      verses: set('verses'),
      prayerDays: set('prayerDays'),
    );
  }

  final int stars;
  final Set<String> earned;

  /// Jours où l'enfant a gagné au moins une étoile (yyyy-mm-dd).
  final Set<String> days;
  final Set<String> stories;
  final Set<String> verses;
  final Set<String> prayerDays;

  Map<String, dynamic> toJson() => {
    'stars': stars,
    'earned': earned.toList(),
    'days': days.toList(),
    'stories': stories.toList(),
    'verses': verses.toList(),
    'prayerDays': prayerDays.toList(),
  };

  /// Jours d'affilée jusqu'à aujourd'hui (ou hier, si rien n'est encore fait aujourd'hui).
  int streak(DateTime today) {
    var day = DateTime(today.year, today.month, today.day);
    if (!days.contains(kidsDay(day))) day = day.subtract(const Duration(days: 1));
    var n = 0;
    while (days.contains(kidsDay(day))) {
      n++;
      day = day.subtract(const Duration(days: 1));
    }
    return n;
  }

  Set<KidsBadge> badges(DateTime today, int storyCount) {
    final s = streak(today);
    return {
      if (stories.isNotEmpty) KidsBadge.firstStory,
      if (stories.length >= 5) KidsBadge.fiveStories,
      if (storyCount > 0 && stories.length >= storyCount) KidsBadge.allStories,
      if (verses.isNotEmpty) KidsBadge.firstVerse,
      if (verses.length >= 5) KidsBadge.fiveVerses,
      if (stars >= 50) KidsBadge.stars50,
      if (stars >= 100) KidsBadge.stars100,
      if (s >= 3) KidsBadge.streak3,
      if (s >= 7) KidsBadge.streak7,
      if (prayerDays.length >= 7) KidsBadge.prayer7,
    };
  }
}

String kidsDay(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

final kidsRewardsProvider = NotifierProvider<KidsRewards, KidsRewardsState>(KidsRewards.new);

class KidsRewards extends Notifier<KidsRewardsState> {
  static const _key = 'kids.rewards';

  @override
  KidsRewardsState build() {
    final raw = ref.read(userStoreProvider).getSetting(_key);
    if (raw == null) return const KidsRewardsState();
    try {
      return KidsRewardsState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      return const KidsRewardsState();
    }
  }

  /// Ajoute [stars] étoiles si [key] n'a pas déjà rapporté. Renvoie les étoiles gagnées.
  int _earn(
    String key,
    int stars, {
    Set<String> Function(KidsRewardsState s)? story,
    Set<String> Function(KidsRewardsState s)? verse,
    bool prayer = false,
  }) {
    final s = state;
    if (s.earned.contains(key)) return 0;
    final today = kidsDay(DateTime.now());
    state = KidsRewardsState(
      stars: s.stars + stars,
      earned: {...s.earned, key},
      days: {...s.days, today},
      stories: story?.call(s) ?? s.stories,
      verses: verse?.call(s) ?? s.verses,
      prayerDays: prayer ? {...s.prayerDays, today} : s.prayerDays,
    );
    ref.read(userStoreProvider).setSetting(_key, jsonEncode(state.toJson()));
    return stars;
  }

  int storyHeard(String id) => _earn('story:$id:${kidsDay(DateTime.now())}', 3, story: (s) => {...s.stories, id});

  int prayed() => _earn('prayer:${kidsDay(DateTime.now())}', 2, prayer: true);

  /// Verset remis dans l'ordre : 5 étoiles la première fois, 1 ensuite (une fois par jour).
  int verseLearned(String id) {
    final first = !state.verses.contains(id);
    return first
        ? _earn('verse:$id', 5, verse: (s) => {...s.verses, id})
        : _earn('verse:$id:${kidsDay(DateTime.now())}', 1);
  }
}
