import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/storage/user_store_provider.dart';
import 'devotion_models.dart';

/// Un chant du téléphone, copié dans l'application : il reste lisible même si
/// l'original est déplacé, et hors ligne.
class MySong {
  const MySong({required this.id, required this.title, required this.path});

  factory MySong.fromJson(Map<String, dynamic> j) =>
      MySong(id: j['id'] as String, title: j['title'] as String, path: j['path'] as String);

  final String id;
  final String title;
  final String path;

  Map<String, Object> toJson() => {'id': id, 'title': title, 'path': path};

  MySong copyWith({String? title}) => MySong(id: id, title: title ?? this.title, path: path);
}

/// Titre lisible d'un fichier : « 03 - Mon_chant.mp3 » → « Mon chant ».
String songTitleFromFile(String name) {
  var t = p.basenameWithoutExtension(name).replaceAll('_', ' ');
  t = t.replaceFirst(RegExp(r'^\d{1,3}\s*[-.)]\s*'), '');
  t = t.replaceAll(RegExp(r'\s+'), ' ').trim();
  return t.isEmpty ? p.basenameWithoutExtension(name) : t;
}

/// Le chant de la personne proposé pour un rendez-vous : un autre chaque jour,
/// et pas le même le matin et le soir. [shift] : « Autre chant ».
MySong? mySongOfTheDay(List<MySong> songs, DevotionSlot slot, DateTime day, {int shift = 0}) {
  if (songs.isEmpty) return null;
  final n = DateTime.utc(day.year, day.month, day.day).difference(DateTime.utc(2026)).inDays;
  // Le soir prend le chant « en face » dans la liste, le jour d'après tout avance d'un cran.
  return songs[(n + slot.index * (songs.length ~/ 2) + shift) % songs.length];
}

final mySongsProvider = NotifierProvider<MySongs, List<MySong>>(MySongs.new);

class MySongs extends Notifier<List<MySong>> {
  static const _key = 'worship.mySongs';

  @override
  List<MySong> build() {
    final store = ref.read(userStoreProvider);
    final raw = store.getSetting(_key);
    if (raw == null) return _legacy();
    try {
      return [
        for (final j in (jsonDecode(raw) as List).cast<Map<String, dynamic>>())
          if (File(j['path'] as String).existsSync()) MySong.fromJson(j),
      ];
    } on FormatException {
      return const [];
    }
  }

  /// Avant la liste, on ne pouvait choisir qu'un chant : on le reprend.
  List<MySong> _legacy() {
    final raw = ref.read(userStoreProvider).getSetting('devotion.music');
    if (raw == null) return const [];
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      final file = j['file'] as String?;
      if (file == null || !File(file).existsSync()) return const [];
      final song = MySong(id: 'legacy', title: songTitleFromFile('${j['fileName'] ?? file}'), path: file);
      ref.read(userStoreProvider).setSetting(_key, jsonEncode([song.toJson()]));
      return [song];
    } on FormatException {
      return const [];
    }
  }

  void _save(List<MySong> songs) {
    ref.read(userStoreProvider).setSetting(_key, jsonEncode([for (final s in songs) s.toJson()]));
    state = songs;
  }

  /// Copie les fichiers choisis dans l'application. Rend le nombre de chants ajoutés
  /// (un chant déjà présent, même nom et même taille, n'est pas ajouté deux fois).
  Future<int> add(List<({String path, String name})> files) async {
    final dir = Directory(p.join((await getApplicationSupportDirectory()).path, 'worship', 'songs'));
    await dir.create(recursive: true);
    final sizes = {for (final s in state) s.title: await File(s.path).length()};
    final added = <MySong>[];
    for (final (i, f) in files.indexed) {
      final source = File(f.path);
      if (!source.existsSync()) continue;
      final title = songTitleFromFile(f.name);
      final size = await source.length();
      if (sizes[title] == size) continue;
      final id = '${DateTime.now().microsecondsSinceEpoch}$i';
      final copy = await source.copy(p.join(dir.path, '$id${p.extension(f.name).toLowerCase()}'));
      added.add(MySong(id: id, title: title, path: copy.path));
      sizes[title] = size;
    }
    if (added.isNotEmpty) _save([...state, ...added]);
    return added.length;
  }

  Future<void> remove(String id) async {
    final song = state.where((s) => s.id == id).firstOrNull;
    if (song == null) return;
    _save([
      for (final s in state)
        if (s.id != id) s,
    ]);
    final file = File(song.path);
    if (await file.exists()) await file.delete();
  }

  void rename(String id, String title) {
    final t = title.trim();
    if (t.isEmpty) return;
    _save([for (final s in state) s.id == id ? s.copyWith(title: t) : s]);
  }

  /// Déplace un chant : [to] est sa place une fois retiré de [from].
  void move(int from, int to) {
    final list = [...state];
    final song = list.removeAt(from);
    list.insert(to.clamp(0, list.length), song);
    _save(list);
  }
}
