import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/user_store_provider.dart';
import '../reminders/reminder_plan.dart';
import 'devotion_models.dart';
import 'my_songs.dart';

// ── Durée ───────────────────────────────────────────────────────────────────

final devotionLengthProvider = NotifierProvider<DevotionLengthSetting, DevotionLength>(DevotionLengthSetting.new);

class DevotionLengthSetting extends Notifier<DevotionLength> {
  static const _key = 'devotion.length';

  @override
  DevotionLength build() =>
      DevotionLength.values.asNameMap()[ref.read(userStoreProvider).getSetting(_key)] ?? DevotionLength.full;

  void set(DevotionLength length) {
    ref.read(userStoreProvider).setSetting(_key, length.name);
    state = length;
  }
}

// ── Musique de louange ──────────────────────────────────────────────────────

enum WorshipSourceKind { jericho, file, link }

/// Musique du premier temps du rendez-vous : celle de Jéricho, les chants du
/// téléphone ([mySongsProvider], un par jour) ou un lien (YouTube, Spotify…) ouvert à part.
/// [WorshipSourceKind.file] : « Mes chants » ; `file` et `fileName` ne servent plus qu'à
/// reprendre le chant unique des premières versions.
typedef WorshipSource = ({WorshipSourceKind kind, String? file, String? fileName, String? link});

final worshipSourceProvider = NotifierProvider<WorshipSourceSetting, WorshipSource>(WorshipSourceSetting.new);

class WorshipSourceSetting extends Notifier<WorshipSource> {
  static const _key = 'devotion.music';

  @override
  WorshipSource build() {
    final raw = ref.read(userStoreProvider).getSetting(_key);
    if (raw == null) return _jericho;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      final kind = WorshipSourceKind.values.asNameMap()[j['kind']] ?? WorshipSourceKind.jericho;
      return (kind: kind, file: j['file'] as String?, fileName: j['fileName'] as String?, link: j['link'] as String?);
    } on FormatException {
      return _jericho;
    }
  }

  static const WorshipSource _jericho = (kind: WorshipSourceKind.jericho, file: null, fileName: null, link: null);

  void _save(WorshipSource s) {
    ref
        .read(userStoreProvider)
        .setSetting(_key, jsonEncode({'kind': s.kind.name, 'file': s.file, 'fileName': s.fileName, 'link': s.link}));
    state = s;
  }

  void useJericho() =>
      _save((kind: WorshipSourceKind.jericho, file: state.file, fileName: state.fileName, link: state.link));

  /// Les chants du téléphone (voir [mySongsProvider]).
  void useMySongs() =>
      _save((kind: WorshipSourceKind.file, file: state.file, fileName: state.fileName, link: state.link));

  void useLink(String link) =>
      _save((kind: WorshipSourceKind.link, file: state.file, fileName: state.fileName, link: link.trim()));
}

// ── Rappels du matin et du soir ─────────────────────────────────────────────

typedef DevotionReminders = ({ReminderTime? morning, ReminderTime? evening});

final devotionRemindersProvider = NotifierProvider<DevotionRemindersSetting, DevotionReminders>(
  DevotionRemindersSetting.new,
);

class DevotionRemindersSetting extends Notifier<DevotionReminders> {
  static const _key = 'devotion.reminders';

  @override
  DevotionReminders build() {
    final raw = ref.read(userStoreProvider).getSetting(_key);
    ReminderTime? parse(Object? v) {
      final parts = '${v ?? ''}'.split(':');
      if (parts.length != 2) return null;
      final h = int.tryParse(parts[0]), m = int.tryParse(parts[1]);
      return h == null || m == null ? null : (hour: h, minute: m);
    }

    if (raw == null) return (morning: null, evening: null);
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return (morning: parse(j['morning']), evening: parse(j['evening']));
    } on FormatException {
      return (morning: null, evening: null);
    }
  }

  void set(DevotionSlot slot, ReminderTime? time) {
    state = slot == DevotionSlot.morning
        ? (morning: time, evening: state.evening)
        : (morning: state.morning, evening: time);
    String? fmt(ReminderTime? t) => t == null ? null : '${t.hour}:${t.minute}';
    ref
        .read(userStoreProvider)
        .setSetting(_key, jsonEncode({'morning': fmt(state.morning), 'evening': fmt(state.evening)}));
  }
}

// ── Rendez-vous faits ───────────────────────────────────────────────────────

/// Les rendez-vous faits (« aaaa-mm-jj:morning »), gardés sur le téléphone.
final devotionHistoryProvider = NotifierProvider<DevotionHistory, Set<String>>(DevotionHistory.new);

class DevotionHistory extends Notifier<Set<String>> {
  static const _key = 'devotion.history';

  @override
  Set<String> build() {
    final raw = ref.read(userStoreProvider).getSetting(_key);
    if (raw == null) return const {};
    try {
      return {for (final v in jsonDecode(raw) as List) '$v'};
    } on FormatException {
      return const {};
    }
  }

  static String key(DateTime day, DevotionSlot slot) => '${devotionDay(day)}:${slot.name}';

  bool isDone(DateTime day, DevotionSlot slot) => state.contains(key(day, slot));

  void markDone(DateTime day, DevotionSlot slot) {
    if (isDone(day, slot)) return;
    // On garde un an d'historique.
    final limit = devotionDay(day.subtract(const Duration(days: 370)));
    state = {...state.where((k) => k.compareTo(limit) >= 0), key(day, slot)};
    ref.read(userStoreProvider).setSetting(_key, jsonEncode(state.toList()..sort()));
  }
}

/// Moment conseillé : le matin jusqu'à 15 h, le soir ensuite.
DevotionSlot slotFor(DateTime now) => now.hour < 15 ? DevotionSlot.morning : DevotionSlot.evening;
