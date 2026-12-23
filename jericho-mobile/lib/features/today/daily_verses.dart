import '../bible/data/bible_models.dart';

/// 365 versets du jour, choisis pour encourager, fortifier et équiper au combat.
/// Les thèmes alternent d'un jour à l'autre (courage, victoire, paix, provision, guérison,
/// amour, foi, direction, grâce, espérance, prière, louange, identité, Saint-Esprit, famille).
/// Numérotation de la Bible de l'app (Psaumes « à l'anglaise » : titre fusionné au verset 1).
const dailyVerses = <VerseRef>[
  (bookId: 6, chapter: 1, verse: 9), // courage · Josué 1:9
  (bookId: 6, chapter: 6, verse: 20), // victoire · Josué 6:20
  (bookId: 43, chapter: 14, verse: 27), // paix · Jean 14:27
  (bookId: 50, chapter: 4, verse: 19), // provision · Philippiens 4:19
  (bookId: 23, chapter: 53, verse: 5), // guerison · Ésaïe 53:5
  (bookId: 43, chapter: 3, verse: 16), // amour · Jean 3:16
  (bookId: 58, chapter: 11, verse: 1), // foi · Hébreux 11:1
  (bookId: 19, chapter: 32, verse: 8), // direction · Psaumes 32:8
  (bookId: 62, chapter: 1, verse: 9), // grace · 1 Jean 1:9
  (bookId: 45, chapter: 8, verse: 28), // esperance · Romains 8:28
  (bookId: 52, chapter: 5, verse: 17), // priere · 1 Thessaloniciens 5:17
  (bookId: 19, chapter: 34, verse: 3), // louange · Psaumes 34:3
  (bookId: 47, chapter: 5, verse: 17), // identite · 2 Corinthiens 5:17
  (bookId: 44, chapter: 1, verse: 8), // esprit · Actes 1:8
  (bookId: 6, chapter: 24, verse: 15), // famille · Josué 24:15
  (bookId: 5, chapter: 31, verse: 6), // courage · Deutéronome 31:6
  (bookId: 6, chapter: 6, verse: 2), // victoire · Josué 6:2
  (bookId: 43, chapter: 16, verse: 33), // paix · Jean 16:33
  (bookId: 40, chapter: 6, verse: 33), // provision · Matthieu 6:33
  (bookId: 24, chapter: 30, verse: 17), // guerison · Jérémie 30:17
  (bookId: 45, chapter: 5, verse: 8), // amour · Romains 5:8
  (bookId: 58, chapter: 11, verse: 6), // foi · Hébreux 11:6
  (bookId: 19, chapter: 119, verse: 105), // direction · Psaumes 119:105
  (bookId: 19, chapter: 32, verse: 7), // grace · Psaumes 32:7
  (bookId: 45, chapter: 5, verse: 5), // esperance · Romains 5:5
  (bookId: 52, chapter: 5, verse: 18), // priere · 1 Thessaloniciens 5:18
  (bookId: 19, chapter: 100, verse: 4), // louange · Psaumes 100:4
  (bookId: 49, chapter: 2, verse: 10), // identite · Éphésiens 2:10
  (bookId: 44, chapter: 2, verse: 4), // esprit · Actes 2:4
  (bookId: 44, chapter: 16, verse: 31), // famille · Actes 16:31
  (bookId: 5, chapter: 31, verse: 8), // courage · Deutéronome 31:8
  (bookId: 2, chapter: 14, verse: 14), // victoire · Exode 14:14
  (bookId: 50, chapter: 4, verse: 6), // paix · Philippiens 4:6
  (bookId: 40, chapter: 6, verse: 26), // provision · Matthieu 6:26
  (bookId: 24, chapter: 17, verse: 14), // guerison · Jérémie 17:14
  (bookId: 45, chapter: 8, verse: 38), // amour · Romains 8:38
  (bookId: 45, chapter: 10, verse: 17), // foi · Romains 10:17
  (bookId: 19, chapter: 25, verse: 4), // direction · Psaumes 25:4
  (bookId: 19, chapter: 32, verse: 5), // grace · Psaumes 32:5
  (bookId: 45, chapter: 12, verse: 12), // esperance · Romains 12:12
  (bookId: 40, chapter: 18, verse: 19), // priere · Matthieu 18:19
  (bookId: 19, chapter: 100, verse: 5), // louange · Psaumes 100:5
  (bookId: 49, chapter: 1, verse: 3), // identite · Éphésiens 1:3
  (bookId: 44, chapter: 2, verse: 17), // esprit · Actes 2:17
  (bookId: 19, chapter: 127, verse: 1), // famille · Psaumes 127:1
  (bookId: 23, chapter: 41, verse: 10), // courage · Ésaïe 41:10
  (bookId: 5, chapter: 20, verse: 4), // victoire · Deutéronome 20:4
  (bookId: 50, chapter: 4, verse: 7), // paix · Philippiens 4:7
  (bookId: 40, chapter: 7, verse: 7), // provision · Matthieu 7:7
  (bookId: 2, chapter: 15, verse: 26), // guerison · Exode 15:26
  (bookId: 45, chapter: 8, verse: 39), // amour · Romains 8:39
  (bookId: 41, chapter: 11, verse: 22), // foi · Marc 11:22
  (bookId: 19, chapter: 25, verse: 5), // direction · Psaumes 25:5
  (bookId: 19, chapter: 51, verse: 10), // grace · Psaumes 51:10
  (bookId: 45, chapter: 15, verse: 4), // esperance · Romains 15:4
  (bookId: 40, chapter: 18, verse: 20), // priere · Matthieu 18:20
  (bookId: 19, chapter: 103, verse: 1), // louange · Psaumes 103:1
  (bookId: 49, chapter: 1, verse: 4), // identite · Éphésiens 1:4
  (bookId: 43, chapter: 14, verse: 16), // esprit · Jean 14:16
  (bookId: 19, chapter: 127, verse: 3), // famille · Psaumes 127:3
  (bookId: 23, chapter: 41, verse: 13), // courage · Ésaïe 41:13
  (bookId: 14, chapter: 20, verse: 15), // victoire · 2 Chroniques 20:15
  (bookId: 40, chapter: 11, verse: 28), // paix · Matthieu 11:28
  (bookId: 40, chapter: 7, verse: 11), // provision · Matthieu 7:11
  (bookId: 19, chapter: 103, verse: 2), // guerison · Psaumes 103:2
  (bookId: 62, chapter: 4, verse: 9), // amour · 1 Jean 4:9
  (bookId: 41, chapter: 11, verse: 23), // foi · Marc 11:23
  (bookId: 19, chapter: 37, verse: 23), // direction · Psaumes 37:23
  (bookId: 19, chapter: 51, verse: 12), // grace · Psaumes 51:12
  (bookId: 25, chapter: 3, verse: 24), // esperance · Lamentations 3:24
  (bookId: 40, chapter: 21, verse: 22), // priere · Matthieu 21:22
  (bookId: 19, chapter: 113, verse: 3), // louange · Psaumes 113:3
  (bookId: 49, chapter: 1, verse: 5), // identite · Éphésiens 1:5
  (bookId: 43, chapter: 14, verse: 26), // esprit · Jean 14:26
  (bookId: 19, chapter: 128, verse: 3), // famille · Psaumes 128:3
  (bookId: 19, chapter: 27, verse: 1), // courage · Psaumes 27:1
  (bookId: 14, chapter: 20, verse: 17), // victoire · 2 Chroniques 20:17
  (bookId: 40, chapter: 11, verse: 29), // paix · Matthieu 11:29
  (bookId: 19, chapter: 23, verse: 1), // provision · Psaumes 23:1
  (bookId: 19, chapter: 103, verse: 3), // guerison · Psaumes 103:3
  (bookId: 62, chapter: 4, verse: 10), // amour · 1 Jean 4:10
  (bookId: 41, chapter: 11, verse: 24), // foi · Marc 11:24
  (bookId: 20, chapter: 16, verse: 3), // direction · Proverbes 16:3
  (bookId: 19, chapter: 103, verse: 12), // grace · Psaumes 103:12
  (bookId: 25, chapter: 3, verse: 25), // esperance · Lamentations 3:25
  (bookId: 43, chapter: 14, verse: 13), // priere · Jean 14:13
  (bookId: 19, chapter: 145, verse: 3), // louange · Psaumes 145:3
  (bookId: 45, chapter: 8, verse: 16), // identite · Romains 8:16
  (bookId: 43, chapter: 16, verse: 7), // esprit · Jean 16:7
  (bookId: 20, chapter: 22, verse: 6), // famille · Proverbes 22:6
  (bookId: 19, chapter: 27, verse: 14), // courage · Psaumes 27:14
  (bookId: 9, chapter: 17, verse: 47), // victoire · 1 Samuel 17:47
  (bookId: 40, chapter: 6, verse: 34), // paix · Matthieu 6:34
  (bookId: 19, chapter: 34, verse: 10), // provision · Psaumes 34:10
  (bookId: 19, chapter: 147, verse: 3), // guerison · Psaumes 147:3
  (bookId: 62, chapter: 4, verse: 16), // amour · 1 Jean 4:16
  (bookId: 41, chapter: 9, verse: 23), // foi · Marc 9:23
  (bookId: 20, chapter: 16, verse: 9), // direction · Proverbes 16:9
  (bookId: 19, chapter: 130, verse: 4), // grace · Psaumes 130:4
  (bookId: 25, chapter: 3, verse: 26), // esperance · Lamentations 3:26
  (bookId: 43, chapter: 14, verse: 14), // priere · Jean 14:14
  (bookId: 19, chapter: 146, verse: 2), // louange · Psaumes 146:2
  (bookId: 45, chapter: 8, verse: 17), // identite · Romains 8:17
  (bookId: 45, chapter: 8, verse: 11), // esprit · Romains 8:11
  (bookId: 20, chapter: 14, verse: 1), // famille · Proverbes 14:1
  (bookId: 19, chapter: 31, verse: 24), // courage · Psaumes 31:24
  (bookId: 19, chapter: 18, verse: 30), // victoire · Psaumes 18:30
  (bookId: 60, chapter: 5, verse: 7), // paix · 1 Pierre 5:7
  (bookId: 19, chapter: 37, verse: 25), // provision · Psaumes 37:25
  (bookId: 19, chapter: 30, verse: 2), // guerison · Psaumes 30:2
  (bookId: 62, chapter: 4, verse: 19), // amour · 1 Jean 4:19
  (bookId: 40, chapter: 17, verse: 20), // foi · Matthieu 17:20
  (bookId: 20, chapter: 19, verse: 21), // direction · Proverbes 19:21
  (bookId: 23, chapter: 1, verse: 18), // grace · Ésaïe 1:18
  (bookId: 19, chapter: 42, verse: 11), // esperance · Psaumes 42:11
  (bookId: 43, chapter: 15, verse: 7), // priere · Jean 15:7
  (bookId: 19, chapter: 150, verse: 6), // louange · Psaumes 150:6
  (bookId: 43, chapter: 1, verse: 12), // identite · Jean 1:12
  (bookId: 45, chapter: 8, verse: 14), // esprit · Romains 8:14
  (bookId: 20, chapter: 31, verse: 10), // famille · Proverbes 31:10
  (bookId: 19, chapter: 56, verse: 3), // courage · Psaumes 56:3
  (bookId: 19, chapter: 44, verse: 6), // victoire · Psaumes 44:6
  (bookId: 19, chapter: 4, verse: 8), // paix · Psaumes 4:8
  (bookId: 19, chapter: 84, verse: 11), // provision · Psaumes 84:11
  (bookId: 19, chapter: 41, verse: 3), // guerison · Psaumes 41:3
  (bookId: 62, chapter: 3, verse: 1), // amour · 1 Jean 3:1
  (bookId: 20, chapter: 3, verse: 5), // foi · Proverbes 3:5
  (bookId: 23, chapter: 30, verse: 21), // direction · Ésaïe 30:21
  (bookId: 23, chapter: 43, verse: 25), // grace · Ésaïe 43:25
  (bookId: 19, chapter: 39, verse: 7), // esperance · Psaumes 39:7
  (bookId: 43, chapter: 16, verse: 24), // priere · Jean 16:24
  (bookId: 19, chapter: 95, verse: 1), // louange · Psaumes 95:1
  (bookId: 43, chapter: 15, verse: 16), // identite · Jean 15:16
  (bookId: 45, chapter: 14, verse: 17), // esprit · Romains 14:17
  (bookId: 20, chapter: 31, verse: 30), // famille · Proverbes 31:30
  (bookId: 19, chapter: 118, verse: 6), // courage · Psaumes 118:6
  (bookId: 19, chapter: 60, verse: 12), // victoire · Psaumes 60:12
  (bookId: 19, chapter: 55, verse: 22), // paix · Psaumes 55:22
  (bookId: 39, chapter: 3, verse: 10), // provision · Malachie 3:10
  (bookId: 19, chapter: 107, verse: 20), // guerison · Psaumes 107:20
  (bookId: 24, chapter: 31, verse: 3), // amour · Jérémie 31:3
  (bookId: 20, chapter: 3, verse: 6), // foi · Proverbes 3:6
  (bookId: 23, chapter: 48, verse: 17), // direction · Ésaïe 48:17
  (bookId: 23, chapter: 44, verse: 22), // grace · Ésaïe 44:22
  (bookId: 19, chapter: 71, verse: 5), // esperance · Psaumes 71:5
  (bookId: 62, chapter: 5, verse: 14), // priere · 1 Jean 5:14
  (bookId: 19, chapter: 95, verse: 6), // louange · Psaumes 95:6
  (bookId: 43, chapter: 15, verse: 15), // identite · Jean 15:15
  (bookId: 48, chapter: 5, verse: 22), // esprit · Galates 5:22
  (bookId: 20, chapter: 17, verse: 6), // famille · Proverbes 17:6
  (bookId: 19, chapter: 46, verse: 10), // courage · Psaumes 46:10
  (bookId: 19, chapter: 91, verse: 1), // victoire · Psaumes 91:1
  (bookId: 19, chapter: 94, verse: 19), // paix · Psaumes 94:19
  (bookId: 5, chapter: 8, verse: 18), // provision · Deutéronome 8:18
  (bookId: 59, chapter: 5, verse: 15), // guerison · Jacques 5:15
  (bookId: 19, chapter: 103, verse: 13), // amour · Psaumes 103:13
  (bookId: 19, chapter: 37, verse: 5), // foi · Psaumes 37:5
  (bookId: 23, chapter: 42, verse: 16), // direction · Ésaïe 42:16
  (bookId: 33, chapter: 7, verse: 18), // grace · Michée 7:18
  (bookId: 19, chapter: 130, verse: 5), // esperance · Psaumes 130:5
  (bookId: 62, chapter: 5, verse: 15), // priere · 1 Jean 5:15
  (bookId: 19, chapter: 96, verse: 1), // louange · Psaumes 96:1
  (bookId: 60, chapter: 2, verse: 9), // identite · 1 Pierre 2:9
  (bookId: 48, chapter: 5, verse: 23), // esprit · Galates 5:23
  (bookId: 23, chapter: 54, verse: 13), // famille · Ésaïe 54:13
  (bookId: 19, chapter: 23, verse: 4), // courage · Psaumes 23:4
  (bookId: 19, chapter: 91, verse: 2), // victoire · Psaumes 91:2
  (bookId: 19, chapter: 34, verse: 4), // paix · Psaumes 34:4
  (bookId: 5, chapter: 28, verse: 12), // provision · Deutéronome 28:12
  (bookId: 59, chapter: 5, verse: 16), // guerison · Jacques 5:16
  (bookId: 19, chapter: 136, verse: 1), // amour · Psaumes 136:1
  (bookId: 19, chapter: 37, verse: 3), // foi · Psaumes 37:3
  (bookId: 24, chapter: 29, verse: 11), // direction · Jérémie 29:11
  (bookId: 33, chapter: 7, verse: 19), // grace · Michée 7:19
  (bookId: 19, chapter: 147, verse: 11), // esperance · Psaumes 147:11
  (bookId: 45, chapter: 8, verse: 26), // priere · Romains 8:26
  (bookId: 19, chapter: 92, verse: 2), // louange · Psaumes 92:2
  (bookId: 46, chapter: 6, verse: 19), // identite · 1 Corinthiens 6:19
  (bookId: 48, chapter: 5, verse: 16), // esprit · Galates 5:16
  (bookId: 23, chapter: 59, verse: 21), // famille · Ésaïe 59:21
  (bookId: 23, chapter: 43, verse: 1), // courage · Ésaïe 43:1
  (bookId: 19, chapter: 91, verse: 4), // victoire · Psaumes 91:4
  (bookId: 19, chapter: 62, verse: 5), // paix · Psaumes 62:5
  (bookId: 20, chapter: 3, verse: 9), // provision · Proverbes 3:9
  (bookId: 60, chapter: 2, verse: 24), // guerison · 1 Pierre 2:24
  (bookId: 49, chapter: 2, verse: 4), // amour · Éphésiens 2:4
  (bookId: 19, chapter: 37, verse: 4), // foi · Psaumes 37:4
  (bookId: 24, chapter: 33, verse: 3), // direction · Jérémie 33:3
  (bookId: 45, chapter: 8, verse: 1), // grace · Romains 8:1
  (bookId: 20, chapter: 23, verse: 18), // esperance · Proverbes 23:18
  (bookId: 49, chapter: 6, verse: 18), // priere · Éphésiens 6:18
  (bookId: 19, chapter: 63, verse: 4), // louange · Psaumes 63:4
  (bookId: 46, chapter: 3, verse: 16), // identite · 1 Corinthiens 3:16
  (bookId: 48, chapter: 5, verse: 25), // esprit · Galates 5:25
  (bookId: 19, chapter: 103, verse: 17), // famille · Psaumes 103:17
  (bookId: 23, chapter: 43, verse: 2), // courage · Ésaïe 43:2
  (bookId: 19, chapter: 91, verse: 7), // victoire · Psaumes 91:7
  (bookId: 19, chapter: 62, verse: 6), // paix · Psaumes 62:6
  (bookId: 20, chapter: 3, verse: 10), // provision · Proverbes 3:10
  (bookId: 39, chapter: 4, verse: 2), // guerison · Malachie 4:2
  (bookId: 49, chapter: 2, verse: 5), // amour · Éphésiens 2:5
  (bookId: 19, chapter: 9, verse: 10), // foi · Psaumes 9:10
  (bookId: 59, chapter: 1, verse: 5), // direction · Jacques 1:5
  (bookId: 45, chapter: 3, verse: 23), // grace · Romains 3:23
  (bookId: 20, chapter: 24, verse: 14), // esperance · Proverbes 24:14
  (bookId: 51, chapter: 4, verse: 2), // priere · Colossiens 4:2
  (bookId: 19, chapter: 8, verse: 2), // louange · Psaumes 8:2
  (bookId: 51, chapter: 2, verse: 10), // identite · Colossiens 2:10
  (bookId: 49, chapter: 3, verse: 16), // esprit · Éphésiens 3:16
  (bookId: 19, chapter: 112, verse: 2), // famille · Psaumes 112:2
  (bookId: 23, chapter: 35, verse: 4), // courage · Ésaïe 35:4
  (bookId: 19, chapter: 91, verse: 11), // victoire · Psaumes 91:11
  (bookId: 19, chapter: 116, verse: 7), // paix · Psaumes 116:7
  (bookId: 20, chapter: 10, verse: 22), // provision · Proverbes 10:22
  (bookId: 40, chapter: 8, verse: 17), // guerison · Matthieu 8:17
  (bookId: 49, chapter: 3, verse: 18), // amour · Éphésiens 3:18
  (bookId: 19, chapter: 20, verse: 7), // foi · Psaumes 20:7
  (bookId: 20, chapter: 2, verse: 6), // direction · Proverbes 2:6
  (bookId: 45, chapter: 3, verse: 24), // grace · Romains 3:24
  (bookId: 33, chapter: 7, verse: 7), // esperance · Michée 7:7
  (bookId: 19, chapter: 145, verse: 18), // priere · Psaumes 145:18
  (bookId: 19, chapter: 9, verse: 2), // louange · Psaumes 9:2
  (bookId: 51, chapter: 3, verse: 3), // identite · Colossiens 3:3
  (bookId: 49, chapter: 3, verse: 20), // esprit · Éphésiens 3:20
  (bookId: 5, chapter: 6, verse: 6), // famille · Deutéronome 6:6
  (bookId: 23, chapter: 40, verse: 29), // courage · Ésaïe 40:29
  (bookId: 23, chapter: 54, verse: 17), // victoire · Ésaïe 54:17
  (bookId: 23, chapter: 26, verse: 3), // paix · Ésaïe 26:3
  (bookId: 47, chapter: 9, verse: 8), // provision · 2 Corinthiens 9:8
  (bookId: 40, chapter: 9, verse: 35), // guerison · Matthieu 9:35
  (bookId: 49, chapter: 3, verse: 19), // amour · Éphésiens 3:19
  (bookId: 19, chapter: 125, verse: 1), // foi · Psaumes 125:1
  (bookId: 20, chapter: 4, verse: 7), // direction · Proverbes 4:7
  (bookId: 45, chapter: 6, verse: 23), // grace · Romains 6:23
  (bookId: 58, chapter: 6, verse: 19), // esperance · Hébreux 6:19
  (bookId: 19, chapter: 34, verse: 15), // priere · Psaumes 34:15
  (bookId: 19, chapter: 47, verse: 2), // louange · Psaumes 47:2
  (bookId: 19, chapter: 139, verse: 14), // identite · Psaumes 139:14
  (bookId: 49, chapter: 5, verse: 18), // esprit · Éphésiens 5:18
  (bookId: 5, chapter: 6, verse: 7), // famille · Deutéronome 6:7
  (bookId: 23, chapter: 40, verse: 31), // courage · Ésaïe 40:31
  (bookId: 23, chapter: 59, verse: 19), // victoire · Ésaïe 59:19
  (bookId: 23, chapter: 26, verse: 12), // paix · Ésaïe 26:12
  (bookId: 42, chapter: 6, verse: 38), // provision · Luc 6:38
  (bookId: 41, chapter: 5, verse: 34), // guerison · Marc 5:34
  (bookId: 43, chapter: 15, verse: 9), // amour · Jean 15:9
  (bookId: 23, chapter: 12, verse: 2), // foi · Ésaïe 12:2
  (bookId: 20, chapter: 9, verse: 10), // direction · Proverbes 9:10
  (bookId: 49, chapter: 1, verse: 7), // grace · Éphésiens 1:7
  (bookId: 60, chapter: 1, verse: 3), // esperance · 1 Pierre 1:3
  (bookId: 19, chapter: 34, verse: 17), // priere · Psaumes 34:17
  (bookId: 19, chapter: 57, verse: 10), // louange · Psaumes 57:10
  (bookId: 19, chapter: 139, verse: 13), // identite · Psaumes 139:13
  (bookId: 46, chapter: 2, verse: 9), // esprit · 1 Corinthiens 2:9
  (bookId: 49, chapter: 6, verse: 1), // famille · Éphésiens 6:1
  (bookId: 50, chapter: 4, verse: 13), // courage · Philippiens 4:13
  (bookId: 45, chapter: 8, verse: 37), // victoire · Romains 8:37
  (bookId: 23, chapter: 32, verse: 17), // paix · Ésaïe 32:17
  (bookId: 1, chapter: 22, verse: 14), // provision · Genèse 22:14
  (bookId: 42, chapter: 8, verse: 48), // guerison · Luc 8:48
  (bookId: 43, chapter: 15, verse: 13), // amour · Jean 15:13
  (bookId: 24, chapter: 17, verse: 7), // foi · Jérémie 17:7
  (bookId: 20, chapter: 11, verse: 14), // direction · Proverbes 11:14
  (bookId: 51, chapter: 1, verse: 13), // grace · Colossiens 1:13
  (bookId: 47, chapter: 4, verse: 17), // esperance · 2 Corinthiens 4:17
  (bookId: 19, chapter: 50, verse: 15), // priere · Psaumes 50:15
  (bookId: 19, chapter: 98, verse: 4), // louange · Psaumes 98:4
  (bookId: 24, chapter: 1, verse: 5), // identite · Jérémie 1:5
  (bookId: 46, chapter: 2, verse: 10), // esprit · 1 Corinthiens 2:10
  (bookId: 49, chapter: 6, verse: 4), // famille · Éphésiens 6:4
  (bookId: 55, chapter: 1, verse: 7), // courage · 2 Timothée 1:7
  (bookId: 45, chapter: 8, verse: 31), // victoire · Romains 8:31
  (bookId: 4, chapter: 6, verse: 24), // paix · Nombres 6:24
  (bookId: 19, chapter: 145, verse: 15), // provision · Psaumes 145:15
  (bookId: 44, chapter: 10, verse: 38), // guerison · Actes 10:38
  (bookId: 23, chapter: 49, verse: 15), // amour · Ésaïe 49:15
  (bookId: 24, chapter: 17, verse: 8), // foi · Jérémie 17:8
  (bookId: 20, chapter: 15, verse: 22), // direction · Proverbes 15:22
  (bookId: 51, chapter: 1, verse: 14), // grace · Colossiens 1:14
  (bookId: 47, chapter: 4, verse: 18), // esperance · 2 Corinthiens 4:18
  (bookId: 19, chapter: 66, verse: 19), // priere · Psaumes 66:19
  (bookId: 19, chapter: 118, verse: 24), // louange · Psaumes 118:24
  (bookId: 23, chapter: 43, verse: 4), // identite · Ésaïe 43:4
  (bookId: 46, chapter: 12, verse: 7), // esprit · 1 Corinthiens 12:7
  (bookId: 49, chapter: 5, verse: 25), // famille · Éphésiens 5:25
  (bookId: 46, chapter: 16, verse: 13), // courage · 1 Corinthiens 16:13
  (bookId: 46, chapter: 15, verse: 57), // victoire · 1 Corinthiens 15:57
  (bookId: 4, chapter: 6, verse: 26), // paix · Nombres 6:26
  (bookId: 19, chapter: 145, verse: 16), // provision · Psaumes 145:16
  (bookId: 20, chapter: 4, verse: 20), // guerison · Proverbes 4:20
  (bookId: 23, chapter: 49, verse: 16), // amour · Ésaïe 49:16
  (bookId: 45, chapter: 4, verse: 20), // foi · Romains 4:20
  (bookId: 19, chapter: 16, verse: 11), // direction · Psaumes 16:11
  (bookId: 58, chapter: 4, verse: 16), // grace · Hébreux 4:16
  (bookId: 47, chapter: 4, verse: 16), // esperance · 2 Corinthiens 4:16
  (bookId: 19, chapter: 86, verse: 7), // priere · Psaumes 86:7
  (bookId: 19, chapter: 118, verse: 1), // louange · Psaumes 118:1
  (bookId: 23, chapter: 62, verse: 3), // identite · Ésaïe 62:3
  (bookId: 55, chapter: 1, verse: 14), // esprit · 2 Timothée 1:14
  (bookId: 49, chapter: 4, verse: 2), // famille · Éphésiens 4:2
  (bookId: 49, chapter: 6, verse: 10), // courage · Éphésiens 6:10
  (bookId: 47, chapter: 2, verse: 14), // victoire · 2 Corinthiens 2:14
  (bookId: 45, chapter: 5, verse: 1), // paix · Romains 5:1
  (bookId: 64, chapter: 1, verse: 2), // provision · 3 Jean 1:2
  (bookId: 20, chapter: 4, verse: 22), // guerison · Proverbes 4:22
  (bookId: 23, chapter: 54, verse: 10), // amour · Ésaïe 54:10
  (bookId: 45, chapter: 4, verse: 21), // foi · Romains 4:21
  (bookId: 19, chapter: 143, verse: 8), // direction · Psaumes 143:8
  (bookId: 58, chapter: 8, verse: 12), // grace · Hébreux 8:12
  (bookId: 50, chapter: 1, verse: 6), // esperance · Philippiens 1:6
  (bookId: 19, chapter: 116, verse: 1), // priere · Psaumes 116:1
  (bookId: 19, chapter: 22, verse: 3), // louange · Psaumes 22:3
  (bookId: 48, chapter: 3, verse: 26), // identite · Galates 3:26
  (bookId: 42, chapter: 11, verse: 13), // esprit · Luc 11:13
  (bookId: 49, chapter: 4, verse: 3), // famille · Éphésiens 4:3
  (bookId: 16, chapter: 8, verse: 10), // courage · Néhémie 8:10
  (bookId: 47, chapter: 10, verse: 4), // victoire · 2 Corinthiens 10:4
  (bookId: 45, chapter: 15, verse: 13), // paix · Romains 15:13
  (bookId: 23, chapter: 58, verse: 11), // provision · Ésaïe 58:11
  (bookId: 20, chapter: 17, verse: 22), // guerison · Proverbes 17:22
  (bookId: 25, chapter: 3, verse: 22), // amour · Lamentations 3:22
  (bookId: 47, chapter: 5, verse: 7), // foi · 2 Corinthiens 5:7
  (bookId: 19, chapter: 143, verse: 10), // direction · Psaumes 143:10
  (bookId: 44, chapter: 3, verse: 19), // grace · Actes 3:19
  (bookId: 50, chapter: 3, verse: 13), // esperance · Philippiens 3:13
  (bookId: 23, chapter: 65, verse: 24), // priere · Ésaïe 65:24
  (bookId: 58, chapter: 13, verse: 15), // louange · Hébreux 13:15
  (bookId: 48, chapter: 4, verse: 7), // identite · Galates 4:7
  (bookId: 26, chapter: 36, verse: 26), // esprit · Ézéchiel 36:26
  (bookId: 51, chapter: 3, verse: 14), // famille · Colossiens 3:14
  (bookId: 19, chapter: 18, verse: 32), // courage · Psaumes 18:32
  (bookId: 49, chapter: 6, verse: 11), // victoire · Éphésiens 6:11
  (bookId: 51, chapter: 3, verse: 15), // paix · Colossiens 3:15
  (bookId: 19, chapter: 65, verse: 11), // provision · Psaumes 65:11
  (bookId: 23, chapter: 58, verse: 8), // guerison · Ésaïe 58:8
  (bookId: 25, chapter: 3, verse: 23), // amour · Lamentations 3:23
  (bookId: 48, chapter: 2, verse: 16), // foi · Galates 2:16
  (bookId: 19, chapter: 48, verse: 14), // direction · Psaumes 48:14
  (bookId: 42, chapter: 15, verse: 20), // grace · Luc 15:20
  (bookId: 50, chapter: 3, verse: 14), // esperance · Philippiens 3:14
  (bookId: 42, chapter: 18, verse: 1), // priere · Luc 18:1
  (bookId: 49, chapter: 5, verse: 19), // louange · Éphésiens 5:19
  (bookId: 50, chapter: 3, verse: 20), // identite · Philippiens 3:20
  (bookId: 26, chapter: 36, verse: 27), // esprit · Ézéchiel 36:27
  (bookId: 51, chapter: 3, verse: 20), // famille · Colossiens 3:20
  (bookId: 19, chapter: 28, verse: 7), // courage · Psaumes 28:7
  (bookId: 49, chapter: 6, verse: 13), // victoire · Éphésiens 6:13
  (bookId: 53, chapter: 3, verse: 16), // paix · 2 Thessaloniciens 3:16
  (bookId: 29, chapter: 2, verse: 26), // provision · Joël 2:26
  (bookId: 24, chapter: 33, verse: 6), // guerison · Jérémie 33:6
  (bookId: 19, chapter: 36, verse: 7), // amour · Psaumes 36:7
  (bookId: 49, chapter: 2, verse: 8), // foi · Éphésiens 2:8
  (bookId: 51, chapter: 3, verse: 16), // direction · Colossiens 3:16
  (bookId: 47, chapter: 12, verse: 9), // grace · 2 Corinthiens 12:9
  (bookId: 66, chapter: 21, verse: 5), // esperance · Apocalypse 21:5
  (bookId: 14, chapter: 7, verse: 14), // priere · 2 Chroniques 7:14
  (bookId: 51, chapter: 3, verse: 17), // louange · Colossiens 3:17
  (bookId: 62, chapter: 5, verse: 12), // identite · 1 Jean 5:12
  (bookId: 29, chapter: 2, verse: 28), // esprit · Joël 2:28
  (bookId: 46, chapter: 13, verse: 4), // famille · 1 Corinthiens 13:4
  (bookId: 19, chapter: 73, verse: 26), // courage · Psaumes 73:26
  (bookId: 59, chapter: 4, verse: 7), // victoire · Jacques 4:7
  (bookId: 19, chapter: 37, verse: 7), // paix · Psaumes 37:7
  (bookId: 19, chapter: 68, verse: 19), // provision · Psaumes 68:19
  (bookId: 19, chapter: 6, verse: 2), // guerison · Psaumes 6:2
];
