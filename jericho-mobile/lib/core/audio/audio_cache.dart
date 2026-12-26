import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';

/// Nom fixe du dossier où audioplayers copie les sons de l'application.
const audioCacheId = 'sons';

/// Par défaut, audioplayers copie les sons (ambiances, instrumentaux) dans un
/// nouveau dossier à chaque lancement, et ne les réutilise jamais : le cache
/// grossit chaque jour. Avec un nom fixe, les mêmes copies servent toujours ;
/// les anciens dossiers (nom aléatoire contenant « audio/ ») sont supprimés.
Future<void> setUpAudioCache() async {
  AudioCache.instance = AudioCache(cacheId: audioCacheId);
  try {
    final tmp = await getTemporaryDirectory();
    final uuid = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$');
    await for (final dir in tmp.list()) {
      final name = dir.uri.pathSegments.where((s) => s.isNotEmpty).last;
      if (dir is Directory && uuid.hasMatch(name) && Directory('${dir.path}/audio').existsSync()) {
        await dir.delete(recursive: true);
      }
    }
  } on FileSystemException {
    // Le ménage se refera au prochain lancement.
  }
}
