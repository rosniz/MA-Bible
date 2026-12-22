// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class L10nFr extends L10n {
  L10nFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Jéricho';

  @override
  String get navToday => 'Aujourd\'hui';

  @override
  String get navBible => 'Bible';

  @override
  String get navMeditate => 'Méditer';

  @override
  String get navCombats => 'Combats';

  @override
  String get navMe => 'Moi';

  @override
  String get greetingMorning => 'Bonjour';

  @override
  String get greetingEvening => 'Bonsoir';

  @override
  String get verseOfTheDay => 'VERSET DU JOUR';

  @override
  String get continueReading => 'Reprendre la lecture';

  @override
  String get read => 'Lire';

  @override
  String get offline => 'Hors ligne';

  @override
  String get chooseBook => 'Choisir un livre';

  @override
  String get oldTestament => 'Ancien Testament';

  @override
  String get newTestament => 'Nouveau Testament';

  @override
  String get chapter => 'Chapitre';

  @override
  String chaptersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapitres',
      one: '1 chapitre',
    );
    return '$_temp0';
  }

  @override
  String get previousChapter => 'Chapitre précédent';

  @override
  String get nextChapter => 'Chapitre suivant';

  @override
  String get textSize => 'Taille du texte';

  @override
  String get search => 'Rechercher';

  @override
  String get searchHint => 'Un mot, une phrase…';

  @override
  String get searchEmpty => 'Aucun verset trouvé';

  @override
  String searchResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versets',
      one: '1 verset',
    );
    return '$_temp0';
  }

  @override
  String get meditate => 'Méditer';

  @override
  String get listen => 'Écouter';

  @override
  String get note => 'Note';

  @override
  String get copy => 'Copier';

  @override
  String get share => 'Partager';

  @override
  String get copied => 'Verset copié';

  @override
  String get highlightGold => 'Surligner en or';

  @override
  String get highlightBlue => 'Surligner en bleu';

  @override
  String get highlightRose => 'Surligner en rose';

  @override
  String get highlightGreen => 'Surligner en vert';

  @override
  String get removeHighlight => 'Retirer le surlignage';

  @override
  String get comingSoon => 'Bientôt disponible';

  @override
  String get comingSoonBody =>
      'Cet espace arrive dans une prochaine étape du développement.';

  @override
  String get meditateIntro =>
      'Médite la Parole avec l\'IA, pose tes questions et prie à voix haute, les yeux fermés.';

  @override
  String get combatsIntro =>
      'Choisis la muraille à faire tomber et marche jour après jour jusqu\'à la victoire.';

  @override
  String get meIntro => 'Tes favoris, notes, journal de prière et réglages.';

  @override
  String get loadingBible => 'Préparation de la Bible…';

  @override
  String get errorGeneric => 'Une erreur est survenue';
}
