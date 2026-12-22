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

  @override
  String get favorite => 'Favori';

  @override
  String get favoriteAdded => 'Ajouté aux favoris';

  @override
  String get favoriteRemoved => 'Retiré des favoris';

  @override
  String get noteHint => 'Ce que ce verset te dit…';

  @override
  String get save => 'Enregistrer';

  @override
  String get delete => 'Supprimer';

  @override
  String get hasNote => 'Note personnelle';

  @override
  String get isFavorite => 'Favori';

  @override
  String get welcomeTagline => 'Jusqu\'à ce que les murs tombent';

  @override
  String get welcomeBody =>
      'La Parole, la méditation et la prière pour mener tes combats spirituels jusqu\'à la victoire.';

  @override
  String get start => 'Commencer';

  @override
  String get haveAccount => 'J\'ai déjà un compte';

  @override
  String stepOf(int step, int total) {
    return 'Étape $step sur $total';
  }

  @override
  String get profileTitle => 'Qui es-tu ?';

  @override
  String get profileBody =>
      'Jéricho adapte ses prières, ses méditations et son langage à ta vie.';

  @override
  String get profileChild => 'Enfant';

  @override
  String get profileChildDetail =>
      'Des mots simples, des histoires et des couleurs';

  @override
  String get profileYouth => 'Jeune';

  @override
  String get profileYouthDetail => 'Études, identité, relations, avenir';

  @override
  String get profileAdult => 'Adulte';

  @override
  String get profileAdultDetail => 'Travail, foyer, combats personnels';

  @override
  String get profileFamily => 'Famille';

  @override
  String get profileFamilyDetail =>
      'Prier et lire ensemble, parents et enfants';

  @override
  String get profileMinistry => 'Ministère';

  @override
  String get profileMinistryDetail => 'Prêtre, pasteur, prophète, intercesseur';

  @override
  String get continueLabel => 'Continuer';

  @override
  String get accountTitle => 'Crée ton compte';

  @override
  String get accountBody =>
      'Pour retrouver tes combats, tes notes et tes prières sur tous tes appareils.';

  @override
  String get loginTitle => 'Content de te revoir';

  @override
  String get loginBody => 'Connecte-toi pour retrouver ton parcours.';

  @override
  String get firstName => 'Prénom';

  @override
  String get email => 'Email';

  @override
  String get password => 'Mot de passe';

  @override
  String get passwordHelp =>
      '8 caractères minimum, pas uniquement des chiffres';

  @override
  String get showPassword => 'Afficher le mot de passe';

  @override
  String get hidePassword => 'Masquer le mot de passe';

  @override
  String get createAccount => 'Créer mon compte';

  @override
  String get login => 'Se connecter';

  @override
  String get noAccountYet => 'Pas encore de compte ? En créer un';

  @override
  String get alreadyAccount => 'Déjà un compte ? Se connecter';

  @override
  String get skipAccount => 'Continuer sans compte';

  @override
  String get networkError =>
      'Pas de connexion internet. Vérifie ton réseau et réessaie.';

  @override
  String get fieldRequired => 'Ce champ est obligatoire';

  @override
  String get invalidEmail => 'Adresse email invalide';

  @override
  String get passwordTooShort => '8 caractères minimum';

  @override
  String greetingName(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get myProfile => 'Mon profil';

  @override
  String get account => 'Compte';

  @override
  String get notSignedIn =>
      'Tu utilises Jéricho sans compte. Tes données restent sur ce téléphone.';

  @override
  String get logout => 'Se déconnecter';

  @override
  String favoritesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versets favoris',
      one: '1 verset favori',
      zero: 'Aucun favori',
    );
    return '$_temp0';
  }

  @override
  String notesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes',
      one: '1 note',
      zero: 'Aucune note',
    );
    return '$_temp0';
  }

  @override
  String get change => 'Modifier';
}
