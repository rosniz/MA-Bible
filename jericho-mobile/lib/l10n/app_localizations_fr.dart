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

  @override
  String get combatsSignInTitle => 'Un compte pour tes combats';

  @override
  String get combatsSignInBody =>
      'Chaque jour, une prière est préparée pour ton combat et gardée sur ton compte, pour ne rien perdre de ton parcours.';

  @override
  String get combatsEmptyTitle => 'Quelle muraille veux-tu voir tomber ?';

  @override
  String get combatsEmptyBody =>
      'Choisis un combat, marche 7, 21 ou 40 jours avec la Parole et la prière, et regarde la muraille tomber pierre après pierre.';

  @override
  String get startCombat => 'Commencer un combat';

  @override
  String get activeCombats => 'En cours';

  @override
  String get victories => 'Victoires';

  @override
  String dayOf(int day, int total) {
    return 'Jour $day sur $total';
  }

  @override
  String dayN(int day) {
    return 'Jour $day';
  }

  @override
  String stonesFallen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pierres tombées',
      one: '1 pierre tombée',
      zero: 'Aucune pierre tombée',
    );
    return '$_temp0';
  }

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours d\'affilée',
      one: '1 jour d\'affilée',
    );
    return '$_temp0';
  }

  @override
  String get prayToday => 'Prier aujourd\'hui';

  @override
  String get todayDone => 'Aujourd\'hui est accompli';

  @override
  String get myCombat => 'Mon combat en cours';

  @override
  String get newCombatTitle => 'Nouveau combat';

  @override
  String get newCombatCategory => 'Quel est ton combat ?';

  @override
  String get newCombatDetails => 'Dis-le avec tes mots';

  @override
  String get combatTitleLabel => 'Titre du combat';

  @override
  String get combatTitleHint =>
      'Ex. Briser le cycle des échecs dans ma famille';

  @override
  String get combatIntentionLabel => 'La situation (facultatif)';

  @override
  String get combatIntentionHint =>
      'Décris ce que tu vis. Ce texte sert uniquement à préparer tes prières.';

  @override
  String get newCombatDuration => 'Combien de jours ?';

  @override
  String durationDays(int count) {
    return '$count jours';
  }

  @override
  String get duration7Detail => 'Sept tours, comme autour de Jéricho';

  @override
  String get duration21Detail => 'Persévérer comme Daniel';

  @override
  String get duration40Detail => 'Un temps de consécration';

  @override
  String get launchCombat => 'Commencer le combat';

  @override
  String get catAltars => 'Briser les autels';

  @override
  String get catBlockages => 'Lever les blocages';

  @override
  String get catGenerational => 'Briser les liens familiaux';

  @override
  String get catDeliverance => 'Délivrance';

  @override
  String get catHealing => 'Guérison';

  @override
  String get catProvision => 'Provision et finances';

  @override
  String get catFamily => 'Foyer et famille';

  @override
  String get catAddiction => 'Liberté face aux dépendances';

  @override
  String get catDirection => 'Direction et appel';

  @override
  String get catOther => 'Autre combat';

  @override
  String get stepVerse => 'Lire la Parole';

  @override
  String get stepMeditation => 'Méditer';

  @override
  String get stepPrayer => 'Prier';

  @override
  String get stepAction => 'Agir';

  @override
  String get meditation => 'Méditation';

  @override
  String get prayer => 'Prière';

  @override
  String get prayerPraise => 'Louange';

  @override
  String get prayerRepentance => 'Repentance';

  @override
  String get prayerProclamation => 'Proclamation';

  @override
  String get prayerWarfare => 'Combat';

  @override
  String get prayerThanksgiving => 'Action de grâce';

  @override
  String get declaration => 'Déclare à voix haute';

  @override
  String get todayAction => 'Action du jour';

  @override
  String get prayEyesClosed => 'Prier les yeux fermés';

  @override
  String get done => 'Fait';

  @override
  String get markDone => 'C\'est fait';

  @override
  String get stoneFell => 'Une pierre est tombée !';

  @override
  String get preparingPrayer => 'Préparation de ta prière…';

  @override
  String get fallbackNotice =>
      'L\'IA n\'a pas répondu : voici une prière simple. Une prière personnalisée sera préparée à ta prochaine visite.';

  @override
  String get retry => 'Réessayer';

  @override
  String get loadError => 'Impossible de charger. Vérifie ta connexion.';

  @override
  String get offlineCopy => 'Hors ligne : dernière version enregistrée.';

  @override
  String get openInBible => 'Lire dans la Bible';

  @override
  String get journal => 'Journal des signes';

  @override
  String get journalEmpty =>
      'Note ici les signes, les réponses et les avancées. Les relire fortifiera ta foi.';

  @override
  String get journalAdd => 'Ajouter au journal';

  @override
  String get journalHint => 'Qu\'as-tu vu ou reçu ?';

  @override
  String get kindSign => 'Signe';

  @override
  String get kindProgress => 'Avancée';

  @override
  String get kindNote => 'Note';

  @override
  String get wallFell => 'La muraille est tombée';

  @override
  String get victoryTitle => 'La muraille est tombée !';

  @override
  String get victoryBody =>
      'Rends gloire à Dieu. Raconte ce qu\'il a fait : ton témoignage fortifiera ta foi.';

  @override
  String get testimonyHint => 'Mon témoignage…';

  @override
  String get proclaimVictory => 'Proclamer la victoire';

  @override
  String victoryOn(String date) {
    return 'Victoire le $date';
  }

  @override
  String get abandon => 'Abandonner';

  @override
  String get abandonConfirm =>
      'Abandonner ce combat ? Tu pourras en commencer un autre quand tu veux.';

  @override
  String get cancel => 'Annuler';

  @override
  String get dayLocked => 'Ce jour arrive bientôt';

  @override
  String get seeAll => 'Voir tout';

  @override
  String get statDay => 'jour';

  @override
  String get statStones => 'pierres tombées';

  @override
  String get statStreak => 'jours d\'affilée';

  @override
  String get reminderChannel => 'Rappel de prière';

  @override
  String get reminderChannelDescription => 'Le rappel quotidien de ton combat';

  @override
  String reminderBody(int day, int total) {
    return 'Jour $day sur $total : un moment avec la Parole et la prière, et une pierre de plus peut tomber.';
  }

  @override
  String get reminderTitle => 'Rappel chaque jour';

  @override
  String get reminderOff => 'Désactivé';

  @override
  String reminderAt(String time) {
    return 'À $time';
  }

  @override
  String get reminderDenied =>
      'Autorise les notifications de Jéricho dans les réglages d\'Android.';

  @override
  String get meditateSignInTitle => 'Méditer avec un guide';

  @override
  String get meditateSignInBody =>
      'Le guide de Jéricho t\'accompagne dans la Parole : il écoute, éclaire un passage, pose les bonnes questions et prie avec toi. Un compte garde tes méditations.';

  @override
  String get meditateHeroTitle => 'Qu\'as-tu sur le cœur ?';

  @override
  String get meditateHeroHint =>
      'Une question, une situation, un verset… écris ou parle.';

  @override
  String get meditateVerseOfDay => 'Méditer le verset du jour';

  @override
  String get meditateMyCombat => 'Méditer sur mon combat';

  @override
  String get meditateThisCombat => 'Méditer sur ce combat';

  @override
  String get recentMeditations => 'Méditations récentes';

  @override
  String get newMeditation => 'Nouvelle méditation';

  @override
  String get messageHint => 'Écris ou parle…';

  @override
  String get guideThinking => 'Le guide médite avec toi…';

  @override
  String get listening => 'Je t\'écoute…';

  @override
  String get micUnavailable =>
      'La dictée vocale n\'est pas disponible sur ce téléphone.';

  @override
  String get micDenied =>
      'Autorise le micro de Jéricho pour parler au lieu d\'écrire.';

  @override
  String get deleteMeditation => 'Supprimer la méditation';

  @override
  String get deleteMeditationConfirm =>
      'Supprimer cette méditation et ses messages ?';

  @override
  String get starterVerse1 => 'Que me dit ce passage aujourd\'hui ?';

  @override
  String get starterVerse2 => 'Comment le vivre concrètement ?';

  @override
  String get starterVerse3 => 'Prie ce passage avec moi';

  @override
  String get starterCombat1 => 'Je me sens découragé dans ce combat';

  @override
  String get starterCombat2 => 'Quelle promesse tenir aujourd\'hui ?';

  @override
  String get starterCombat3 => 'Prie avec moi pour ce combat';

  @override
  String get starterFree1 => 'Je traverse un moment difficile';

  @override
  String get starterFree2 => 'J\'ai besoin de paix';

  @override
  String get starterFree3 => 'Je veux grandir dans la prière';

  @override
  String get aiDisclaimer =>
      'Le guide est une IA : il peut se tromper. La Bible reste la référence.';

  @override
  String get send => 'Envoyer';

  @override
  String get partIntro => 'Recueillement';

  @override
  String get partVerse => 'La Parole';

  @override
  String get voiceFemale => 'Voix féminine';

  @override
  String get voiceMale => 'Voix masculine';

  @override
  String get preparingVoice => 'Préparation de la voix…';

  @override
  String get preparingVoiceBody =>
      'La première fois, cela peut prendre jusqu\'à une minute. Ensuite, la prière reste sur ton téléphone, même hors ligne.';

  @override
  String get closeEyes => 'Ferme les yeux. La voix te guide.';

  @override
  String get amen => 'Amen';

  @override
  String get prayerDone => 'Ta prière est montée vers Dieu.';

  @override
  String get back => 'Retour';

  @override
  String get showText => 'Afficher le texte';

  @override
  String get hideText => 'Masquer le texte';

  @override
  String get voiceUnavailable =>
      'La voix n\'est pas disponible pour le moment.';

  @override
  String get nextPart => 'Partie suivante';

  @override
  String get rewind10 => 'Reculer de 10 secondes';

  @override
  String get pause => 'Pause';

  @override
  String get play => 'Lecture';

  @override
  String get audioChannel => 'Prière';

  @override
  String get widgetPray => 'Prier';

  @override
  String get widgetDone => '✓ Fait';

  @override
  String get wallpaperTitle => 'Fond d\'écran Jéricho';

  @override
  String get wallpaperBody => 'Les versets défilent sur ton écran verrouillé';

  @override
  String get wallpaperUnavailable =>
      'Ton téléphone ne propose pas les fonds d\'écran animés.';

  @override
  String get shareSquare => 'Carré';

  @override
  String get shareStory => 'Story';

  @override
  String get shareFailed => 'Le partage n\'a pas pu se faire.';

  @override
  String get shareEyebrowWord => 'La Parole';

  @override
  String get shareEyebrowDeclaration => 'Déclaration';

  @override
  String get shareEyebrowVictory => 'Victoire';

  @override
  String get shareVictory => 'Partager ma victoire';

  @override
  String victoryShareHeadline(int days) {
    return '$days jours de combat';
  }

  @override
  String get victoryShareBody =>
      'La muraille est tombée. À Dieu soit la gloire !';

  @override
  String get plansTitle => 'Plans de lecture';

  @override
  String get plansIntro =>
      'Avance dans la Parole, un jour après l\'autre, à ton rythme.';

  @override
  String get plansActive => 'En cours';

  @override
  String get plansAll => 'Tous les plans';

  @override
  String planSummary(int days, int chapters) {
    return '$days jours · $chapters chapitres';
  }

  @override
  String planProgress(int done, int total) {
    return '$done sur $total jours lus';
  }

  @override
  String get planStart => 'Commencer ce plan';

  @override
  String get planStop => 'Arrêter ce plan';

  @override
  String get planStopConfirm => 'Ta progression sur ce plan sera effacée.';

  @override
  String get planToday => 'Lecture du jour';

  @override
  String get planMarkRead => 'J\'ai lu';

  @override
  String get planMarkUnread => 'Lu · marquer comme non lu';

  @override
  String get planMeditate => 'Méditer ce passage';

  @override
  String get planFinished =>
      'Plan terminé ! Que la Parole porte du fruit en toi.';

  @override
  String planDayDone(int day) {
    return 'Jour $day lu. Continue demain !';
  }

  @override
  String verseForCombat(String title) {
    return 'Pour ton combat : $title';
  }

  @override
  String get languageTitle => 'Langue';

  @override
  String get languageSystem => 'Langue du téléphone';

  @override
  String get guestTry => 'Essayer sans compte';

  @override
  String get guestTryHint => '3 messages gratuits par jour, sans inscription.';

  @override
  String get guestBannerStart =>
      'Mode invité : 3 messages gratuits aujourd\'hui. Rien n\'est enregistré.';

  @override
  String guestBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mode invité : encore $count messages gratuits aujourd\'hui.',
      one: 'Mode invité : encore 1 message gratuit aujourd\'hui.',
      zero: 'Mode invité : c\'était ton dernier message gratuit aujourd\'hui.',
    );
    return '$_temp0';
  }

  @override
  String get guestLimitTitle =>
      'Tes méditations gratuites du jour sont utilisées';

  @override
  String get guestLimitBody =>
      'Crée un compte gratuit pour continuer à méditer, garder tes méditations et lancer tes combats. Sinon, reviens demain.';

  @override
  String get searchAll => 'Tout';

  @override
  String get oldTestamentShort => 'AT';

  @override
  String get newTestamentShort => 'NT';

  @override
  String get todayBlessing =>
      'Que le Seigneur fortifie ta foi aujourd’hui et te donne la victoire.';

  @override
  String get readPassage => 'Lire le passage';

  @override
  String get combatsHeroTitle => 'Mes combats spirituels';

  @override
  String get combatsHeroSubtitle =>
      'Engage-toi dans la prière avec un objectif clair et vois Dieu agir.';

  @override
  String get combatsQuote =>
      'Les armes avec lesquelles nous combattons ne sont pas charnelles ; mais elles sont puissantes, par la vertu de Dieu, pour renverser des forteresses.';

  @override
  String get combatsQuoteRef => '2 Corinthiens 10:4';

  @override
  String get meditateHeaderTitle => 'Prends un temps avec Dieu';

  @override
  String get meditateHeaderSubtitle =>
      'Médite la Parole, écoute Sa voix et laisse-la transformer ta vie.';

  @override
  String chapterOf(int chapter, int total) {
    return 'Chapitre $chapter sur $total';
  }

  @override
  String selectedVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versets sélectionnés',
      one: 'verset sélectionné',
    );
    return '$_temp0';
  }

  @override
  String get bibleBooks => 'Livres de la Bible';

  @override
  String get startNewCombat => 'Commencer un nouveau combat';

  @override
  String activeCombatsCount(int count) {
    return 'Mes combats en cours ($count)';
  }

  @override
  String get discoverCombats => 'Combats à découvrir';

  @override
  String get statusActive => 'En cours';

  @override
  String get catAltarsDetail => 'Briser les autels et influences spirituelles.';

  @override
  String get catBlockagesDetail => 'Faire tomber les obstacles et résistances.';

  @override
  String get catGenerationalDetail =>
      'Rompre les schémas hérités de la lignée.';

  @override
  String get catDeliveranceDetail => 'Être libéré des liens et oppressions.';

  @override
  String get catHealingDetail => 'Recevoir la guérison du corps et de l’âme.';

  @override
  String get catProvisionDetail => 'Voir Dieu pourvoir à mes besoins.';

  @override
  String get catFamilyDetail => 'Bénir, restaurer et protéger mon foyer.';

  @override
  String get catAddictionDetail => 'Être libre de ce qui me tient captif.';

  @override
  String get catDirectionDetail =>
      'Recevoir la sagesse et la direction de Dieu.';

  @override
  String get catOtherDetail => 'Un autre domaine, selon ton besoin.';

  @override
  String get stepCombat => 'Combat';

  @override
  String get stepIntention => 'Intention';

  @override
  String get stepConfirm => 'Confirmation';

  @override
  String get newCombatChooseTitle => 'Choisis ton combat spirituel';

  @override
  String get newCombatChooseSubtitle =>
      'Identifie le domaine où tu veux voir Dieu agir avec puissance.';

  @override
  String get chooseDuration => 'Choisis la durée du combat';

  @override
  String get chooseDurationHint =>
      'Engage-toi sur une période de prière et de persévérance.';

  @override
  String get confirmCombatTitle => 'Prêt pour le combat ?';

  @override
  String stonesToFall(int count) {
    return '$count pierres à faire tomber';
  }

  @override
  String meditateTopicPrompt(String topic) {
    return 'Aide-moi à méditer sur $topic.';
  }

  @override
  String get keyVerse => 'Verset clé';

  @override
  String get meditationIdeas => 'Idées de méditation';

  @override
  String get myMeditations => 'Mes méditations';

  @override
  String get guidedTitle => 'Commencer une méditation guidée';

  @override
  String get guidedSubtitle =>
      'Laisse-toi conduire par Dieu sur un sujet qui te concerne.';

  @override
  String get ideaFaith => 'la foi';

  @override
  String get ideaPatience => 'la patience';

  @override
  String get ideaDeliverance => 'la délivrance';

  @override
  String get ideaFamily => 'ma famille';

  @override
  String get ideaForgiveness => 'le pardon';

  @override
  String get ideaDirection => 'la direction de Dieu';

  @override
  String get ideaPeace => 'la paix';

  @override
  String get ideaFear => 'la peur';

  @override
  String get pray => 'Prier';

  @override
  String get statDuration => 'Durée';

  @override
  String get statOngoing => 'En cours';

  @override
  String get statEngagement => 'Engagement';

  @override
  String get myProgress => 'Ma progression';

  @override
  String daysProgress(int done, int total) {
    return '$done / $total jours';
  }

  @override
  String get tabPath => 'Parcours';

  @override
  String get tabVerses => 'Versets';

  @override
  String get tabNotes => 'Notes';

  @override
  String myPath(int count) {
    return 'Mon parcours ($count jours)';
  }

  @override
  String get showLess => 'Voir moins';

  @override
  String startDayN(int day) {
    return 'Commencer le jour $day';
  }

  @override
  String get versesEmpty =>
      'Les versets apparaissent au fil des jours ouverts.';

  @override
  String get previousDay => 'Jour précédent';

  @override
  String get nextDay => 'Jour suivant';

  @override
  String get dayCompleted => 'Jour accompli';

  @override
  String get markCompleted => 'Marquer comme complété';

  @override
  String get myTodayAction => 'Mon action du jour';

  @override
  String get readBible => 'Lire la Bible';

  @override
  String get takeNote => 'Prendre une note';

  @override
  String get listenPrayer => 'Écouter la prière';

  @override
  String get shareDay => 'Partager ce jour';

  @override
  String get stepDone => 'Étape faite';

  @override
  String get themeOfDay => 'Thème du jour';

  @override
  String get prayWithFaith => 'Prie avec foi';

  @override
  String get prayWithFaithBody =>
      'Ferme les yeux, calme ton cœur et laisse-toi conduire dans la prière.';

  @override
  String get prayerContent => 'Contenu de la prière';

  @override
  String get prayerTip =>
      'Astuce : mets des écouteurs, ferme les yeux et concentre-toi sur la voix et la présence de Dieu.';

  @override
  String get markPrayerDone => 'Marquer la prière comme faite';

  @override
  String get prayerMarked => 'Prière faite';

  @override
  String guidedPrayerMinutes(int minutes) {
    return 'Prière guidée · $minutes min';
  }

  @override
  String get forward10 => 'Avancer de 10 secondes';

  @override
  String get previousPart => 'Partie précédente';

  @override
  String get playbackSpeed => 'Vitesse de lecture';

  @override
  String get prayerVoice => 'Voix de la prière';

  @override
  String get victoryHeadline => 'Victoire !';

  @override
  String get combatCompleted => 'Combat complété';

  @override
  String get daysDone => 'Jours accomplis';

  @override
  String get victoryVerse =>
      'Lorsque le peuple entendit le son de la trompette, il poussa de grands cris, et la muraille s’écroula.';

  @override
  String get victoryVerseRef => 'Josué 6:20';

  @override
  String get myReview => 'Mon bilan';

  @override
  String get reviewShown => 'Ce que Dieu m’a montré';

  @override
  String get reviewShownBody => 'Ses vérités, ses directions, mes blocages…';

  @override
  String get reviewAnswered => 'Mes prières exaucées';

  @override
  String get reviewAnsweredBody => 'Les réponses et changements observés…';

  @override
  String get reviewResolutions => 'Mes résolutions pour la suite';

  @override
  String get reviewResolutionsBody =>
      'Les habitudes à garder et les prochains combats…';

  @override
  String get reviewCombat => 'Revoir ce combat';

  @override
  String get myTestimony => 'Mon témoignage';

  @override
  String get seeMyVictory => 'Voir ma victoire';

  @override
  String get pwRuleLength => 'Au moins 8 caractères';

  @override
  String get pwRuleNotNumeric => 'Pas uniquement des chiffres';

  @override
  String get pwRuleStrong => 'Un chiffre et un caractère spécial (conseillé)';

  @override
  String get passwordNumeric =>
      'Le mot de passe ne peut pas être uniquement des chiffres';

  @override
  String get meTitle => 'Moi — Mon profil';

  @override
  String get meSubtitle => 'Mon parcours, mes combats et mes paramètres';

  @override
  String get editProfile => 'Modifier le profil';

  @override
  String get withoutAccount => 'Sans compte';

  @override
  String get statCombatsLed => 'Combats menés';

  @override
  String get statVictories => 'Victoires';

  @override
  String get statPrayerDays => 'Jours de prière';

  @override
  String get statFavorites => 'Favoris';

  @override
  String get statNotes => 'Notes';

  @override
  String get spiritualJourney => 'Mon parcours spirituel';

  @override
  String get spiritualJourneyBody =>
      'Voir mes combats, mes victoires et mon journal';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get myAccount => 'Mon compte';

  @override
  String get myVerses => 'Mes versets';

  @override
  String get aboutJericho => 'À propos de Jéricho';

  @override
  String aboutBody(String version) {
    return 'Version $version, licences';
  }

  @override
  String get aboutLegalese => 'La Parole pour faire tomber les murailles.';

  @override
  String get forgotPassword => 'Mot de passe oublié ?';

  @override
  String get forgotTitle => 'Mot de passe oublié';

  @override
  String get forgotBody =>
      'Indique l\'adresse e-mail de ton compte : nous t\'envoyons un code pour choisir un nouveau mot de passe.';

  @override
  String get sendCode => 'Recevoir un code';

  @override
  String get resetTitle => 'Nouveau mot de passe';

  @override
  String resetBody(String email) {
    return 'Saisis le code à 6 chiffres envoyé à $email, puis choisis ton nouveau mot de passe.';
  }

  @override
  String get resetCode => 'Code reçu par e-mail';

  @override
  String get codeInvalid => 'Le code fait 6 chiffres';

  @override
  String get newPassword => 'Nouveau mot de passe';

  @override
  String get savePasswordLogin => 'Enregistrer et me connecter';

  @override
  String get resendCode => 'Renvoyer le code';

  @override
  String get codeSent =>
      'Code envoyé. Pense à regarder dans les courriers indésirables.';

  @override
  String get changeEmail => 'Changer d\'adresse';

  @override
  String get deleteAccount => 'Supprimer mon compte';

  @override
  String get deleteAccountTitle => 'Supprimer ton compte ?';

  @override
  String get deleteAccountBody =>
      'Ton compte, tes combats, tes méditations et ton journal seront effacés définitivement. Tes favoris et tes notes restent sur ce téléphone. Saisis ton mot de passe pour confirmer.';

  @override
  String get deleteForever => 'Supprimer définitivement';

  @override
  String get accountDeleted => 'Ton compte a été supprimé.';

  @override
  String get undo => 'Annuler';

  @override
  String get favoritesEmpty =>
      'Aucun favori pour l\'instant. Dans la Bible, touche un verset puis l\'étoile pour le garder ici.';

  @override
  String get notesEmpty =>
      'Aucune note pour l\'instant. Dans la Bible, touche un verset puis « Note » pour écrire ce qu\'il te dit.';

  @override
  String get removeFavorite => 'Retirer des favoris';

  @override
  String get deleteNote => 'Supprimer la note';

  @override
  String get noteDeleted => 'Note supprimée';

  @override
  String get changeFirstName => 'Changer mon prénom';

  @override
  String get changePassword => 'Changer mon mot de passe';

  @override
  String get currentPassword => 'Mot de passe actuel';

  @override
  String get firstNameSaved => 'Prénom enregistré';

  @override
  String get passwordChanged => 'Mot de passe modifié';

  @override
  String get readAloud => 'Lire à voix haute';

  @override
  String get stopReading => 'Arrêter la lecture';

  @override
  String readingVerse(int verse) {
    return 'Verset $verse';
  }

  @override
  String get noTtsVoice =>
      'Aucune voix n\'est installée pour cette langue. Ajoute-la dans les réglages Android, rubrique « Synthèse vocale ».';

  @override
  String get ambience => 'Ambiance musicale';

  @override
  String get ambienceHint =>
      'Une musique douce, jouée en boucle sous ta lecture ou ta prière.';

  @override
  String get ambienceDawn => 'Aube';

  @override
  String get ambienceDawnBody => 'Nappes lumineuses et apaisées';

  @override
  String get ambienceOrgan => 'Orgue';

  @override
  String get ambienceOrganBody => 'Accords d\'orgue, lents et recueillis';

  @override
  String get ambienceBreeze => 'Brise';

  @override
  String get ambienceBreezeBody => 'Souffle du vent et carillons lointains';

  @override
  String get ambiencePlay => 'Jouer la musique';

  @override
  String get volume => 'Volume';

  @override
  String get offlineTitle => 'Hors ligne';

  @override
  String get offlineHint =>
      'Le jour en cours de tes combats est préparé à l\'avance : tu peux le lire, prier et cocher tes étapes sans réseau. Elles seront envoyées au retour de la connexion.';

  @override
  String get offlineDownloadTitle => 'Télécharger la prière lue à l\'avance';

  @override
  String get offlineWifi => 'En Wi-Fi seulement';

  @override
  String get offlineAlways => 'En Wi-Fi et données mobiles';

  @override
  String get offlineNever => 'Jamais';

  @override
  String offlineStorage(String size) {
    return 'Prières enregistrées : $size';
  }

  @override
  String get offlineClear => 'Libérer l\'espace';

  @override
  String get offlineCleared => 'Espace libéré';

  @override
  String get stepSavedOffline =>
      'Enregistré sur le téléphone : ce sera envoyé au retour du réseau.';

  @override
  String get continueWithGoogle => 'Continuer avec Google';

  @override
  String get orWithEmail => 'ou avec ton e-mail';

  @override
  String get googleUnavailable =>
      'La connexion Google n\'est pas encore disponible. Utilise ton e-mail pour l\'instant.';

  @override
  String get choosePassword => 'Choisir un mot de passe';

  @override
  String get confirmWithEmail => 'Retape ton adresse e-mail';

  @override
  String get deleteAccountBodyGoogle =>
      'Ton compte, tes combats, tes méditations et ton journal seront effacés définitivement. Tes favoris et tes notes restent sur ce téléphone. Retape ton adresse e-mail pour confirmer.';

  @override
  String get readerAppearance => 'Affichage de la lecture';

  @override
  String get readerTheme => 'Thème';

  @override
  String get themeNight => 'Nuit';

  @override
  String get themeSepia => 'Sépia';

  @override
  String get themeDay => 'Jour';

  @override
  String get readerFont => 'Police';

  @override
  String get fontClassic => 'Classique';

  @override
  String get fontModern => 'Moderne';

  @override
  String get lineSpacing => 'Interligne';

  @override
  String get spacingCompact => 'Serré';

  @override
  String get spacingNormal => 'Normal';

  @override
  String get spacingAiry => 'Aéré';

  @override
  String get previewVerse =>
      'Au commencement, Dieu créa les cieux et la terre.';

  @override
  String get readerAppearanceBody =>
      'Thème, police et taille du texte biblique';

  @override
  String get chapterRead => 'Lu';

  @override
  String get markChapterRead => 'Marquer comme lu';

  @override
  String get bookRead => 'Lu en entier';

  @override
  String chaptersReadOf(int read, int total) {
    return '$read chapitres lus sur $total';
  }

  @override
  String chapterReadLabel(int chapter) {
    return 'Chapitre $chapter, lu';
  }

  @override
  String get validate => 'Valider';

  @override
  String get parentPinWrong => 'Ce n\'est pas le bon code.';

  @override
  String get parentPinMismatch =>
      'Les deux codes ne sont pas pareils. Recommence.';

  @override
  String get kidsModeTitle => 'Mode enfant';

  @override
  String get kidsModeBody =>
      'Histoires, jeu du verset et étoiles, avec un code parent';

  @override
  String get kidsModeLeave => 'Quitter le mode enfant';

  @override
  String get kidsModeLeaveBody => 'Le code parent est demandé';

  @override
  String get kidsModeOff => 'Le mode enfant est désactivé.';

  @override
  String get parentPinTitle => 'Code parent';

  @override
  String get parentPinBody =>
      'Entre le code parent à 4 chiffres pour continuer.';

  @override
  String get kidsModeIntro =>
      'L\'onglet Aujourd\'hui devient l\'espace des enfants : des histoires de la Bible lues à voix haute, un jeu pour apprendre les versets et des étoiles à gagner. Le compte est protégé par un code parent.\n\nChoisis un code à 4 chiffres.';

  @override
  String get parentPinConfirm => 'Entre le même code encore une fois.';

  @override
  String get parentPinNew => 'Nouveau code';

  @override
  String get parentPinLabel => 'Code';

  @override
  String get parentPinForgot =>
      'Code oublié ? Dans les réglages Android, Applications › Jéricho › Stockage, « Vider les données » remet l\'application à zéro. Ce qui est sur ton compte revient quand tu te reconnectes.';

  @override
  String get kidsHello => 'Bonjour !';

  @override
  String kidsHelloName(String name) {
    return 'Bonjour $name !';
  }

  @override
  String get kidsSubtitle => 'Viens découvrir une histoire de la Bible';

  @override
  String get kidsAllStories => 'Toutes les histoires';

  @override
  String kidsStoriesHeard(int heard, int total) {
    return '$heard sur $total écoutées';
  }

  @override
  String kidsStarsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n étoiles',
      one: '1 étoile',
      zero: 'Aucune étoile',
    );
    return '$_temp0';
  }

  @override
  String kidsStarsWon(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tu gagnes $n étoiles !',
      one: 'Tu gagnes 1 étoile !',
    );
    return '$_temp0';
  }

  @override
  String get kidsStoryOfTheDay => 'L\'histoire du jour';

  @override
  String get kidsListenStory => 'Écouter l\'histoire';

  @override
  String get kidsStop => 'Arrêter';

  @override
  String get kidsVerseGame => 'Le jeu du verset';

  @override
  String kidsStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n jours d\'affilée avec Dieu',
      one: '1 jour avec Dieu',
    );
    return '$_temp0';
  }

  @override
  String get kidsStreakStart => 'Commence ta série aujourd\'hui';

  @override
  String get kidsSeeBadges => 'Voir mes étoiles et mes badges';

  @override
  String get kidsThink => 'Réfléchis';

  @override
  String get kidsLetsPray => 'Prions ensemble';

  @override
  String get kidsIPrayed => 'J\'ai prié';

  @override
  String get kidsVerseToRemember => 'Le verset à retenir';

  @override
  String get kidsPlayWithVerse => 'Jouer avec ce verset';

  @override
  String get kidsReadInBible => 'Lire dans la Bible';

  @override
  String get kidsIReadIt => 'J\'ai fini !';

  @override
  String get kidsStoryDone => 'Histoire finie';

  @override
  String get kidsOrderTitle => 'Remets les mots dans l\'ordre';

  @override
  String get kidsOrderHint => 'Touche les mots dans l\'ordre du verset.';

  @override
  String get kidsMissingTitle => 'Quel mot manque ?';

  @override
  String get kidsTryAgain => 'Essaie encore !';

  @override
  String get kidsBravo => 'Bravo !';

  @override
  String get kidsAlreadyToday =>
      'Tu as déjà gagné tes étoiles pour ce verset aujourd\'hui.';

  @override
  String get kidsFinish => 'Terminer';

  @override
  String get kidsPlayAgain => 'Rejouer';

  @override
  String get kidsBadgesTitle => 'Mes étoiles';

  @override
  String get kidsStarsLabel => 'étoiles';

  @override
  String kidsDaysInARow(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'jours d\'affilée',
      one: 'jour d\'affilée',
    );
    return '$_temp0';
  }

  @override
  String get kidsStoriesLabel => 'histoires';

  @override
  String get kidsVersesLabel => 'versets appris';

  @override
  String kidsBadgesCount(int earned, int total) {
    return 'Badges : $earned sur $total';
  }

  @override
  String get kidsBadgeEarned => 'Gagné';

  @override
  String get kidsBadgeLocked => 'Pas encore gagné';

  @override
  String get kidsHowToEarn =>
      'Écouter une histoire : 3 étoiles. Prier : 2 étoiles. Apprendre un nouveau verset : 5 étoiles, puis 1 étoile quand tu rejoues. Chaque action rapporte une fois par jour.';

  @override
  String get badgeFirstStory => 'Petit lecteur';

  @override
  String get badgeFirstStoryBody => 'Écouter une première histoire';

  @override
  String get badgeFiveStories => 'Grand lecteur';

  @override
  String get badgeFiveStoriesBody => 'Écouter 5 histoires différentes';

  @override
  String get badgeAllStories => 'Ami de la Bible';

  @override
  String get badgeAllStoriesBody => 'Écouter toutes les histoires';

  @override
  String get badgeFirstVerse => 'Mémoire d\'or';

  @override
  String get badgeFirstVerseBody => 'Apprendre un premier verset';

  @override
  String get badgeFiveVerses => 'Trésor caché';

  @override
  String get badgeFiveVersesBody => 'Apprendre 5 versets';

  @override
  String get badgeStars50 => '50 étoiles';

  @override
  String get badgeStars50Body => 'Gagner 50 étoiles';

  @override
  String get badgeStars100 => '100 étoiles';

  @override
  String get badgeStars100Body => 'Gagner 100 étoiles';

  @override
  String get badgeStreak3 => 'Fidèle';

  @override
  String get badgeStreak3Body => '3 jours d\'affilée';

  @override
  String get badgeStreak7 => 'Toute une semaine';

  @override
  String get badgeStreak7Body => '7 jours d\'affilée';

  @override
  String get badgePrayer7 => 'Cœur qui prie';

  @override
  String get badgePrayer7Body => 'Prier 7 jours';

  @override
  String get kidsNotThisOne =>
      'Pas celui-là ! Cherche le mot qui vient ensuite.';

  @override
  String parentPinWait(int seconds) {
    return 'Trop d\'essais. Réessaie dans $seconds s.';
  }

  @override
  String get close => 'Fermer';

  @override
  String get devotionsTitle => 'Mes rendez-vous avec Dieu';

  @override
  String get devotionsShort => 'Mes rendez-vous';

  @override
  String get devotionsSubtitle =>
      'Commence ta journée dans sa présence, et termine-la dans sa paix : louange, Parole et prière, guidées pas à pas.';

  @override
  String get devotionMorning => 'Mon rendez-vous du matin';

  @override
  String get devotionEvening => 'Mon rendez-vous du soir';

  @override
  String get devotionMorningBody =>
      'Louange, adoration, la Parole et la prière pour confier ta journée à Dieu.';

  @override
  String get devotionEveningBody =>
      'Dépose tes fardeaux, remercie Dieu et endors-toi dans sa paix.';

  @override
  String get devotionStart => 'Commencer';

  @override
  String get devotionAgain => 'Refaire';

  @override
  String get devotionFinish => 'Terminer';

  @override
  String get devotionLength => 'Durée';

  @override
  String get devotionShort => 'Court';

  @override
  String get devotionFull => 'Complet';

  @override
  String minutesAbout(int n) {
    return '~$n min';
  }

  @override
  String minutesShort(int n) {
    return '$n min';
  }

  @override
  String get devotionLoadError =>
      'Le rendez-vous n\'a pas pu être chargé. Vérifie ta connexion : une fois préparé, il marche hors ligne.';

  @override
  String get devotionPreparing =>
      'La voix se prépare… La première fois de la journée, cela peut prendre une minute.';

  @override
  String get devotionNoVoice =>
      'La voix n\'est pas disponible : lis le texte à ton rythme, puis continue.';

  @override
  String get devotionCalendarTitle => 'Mes rendez-vous';

  @override
  String devotionCalendarCount(int n, int weeks) {
    return '$n rendez-vous ces $weeks dernières semaines';
  }

  @override
  String get morning => 'Matin';

  @override
  String get evening => 'Soir';

  @override
  String get morningDoneBody =>
      'Ta journée est confiée à Dieu. Avance dans sa paix.';

  @override
  String get eveningDoneBody =>
      'Tout est remis entre ses mains. Repose-toi en paix.';

  @override
  String get stepPraise => 'Louange';

  @override
  String get stepAdoration => 'Adoration';

  @override
  String get stepGratitude => 'Reconnaissance';

  @override
  String get stepExamen => 'Examen de conscience';

  @override
  String get stepWord => 'La Parole';

  @override
  String get stepMorningPrayer => 'Prière du matin';

  @override
  String get stepEveningPrayer => 'Prière du soir';

  @override
  String get stepDeclaration => 'Déclaration';

  @override
  String get stepBlessing => 'Bénédiction';

  @override
  String get stepRest => 'Silence et repos';

  @override
  String get praiseIntro =>
      'Entre dans sa présence par la louange. Chante, lis ou écoute simplement.';

  @override
  String get eveningAdorationIntro =>
      'Laisse la journée derrière toi. Adore le Seigneur en silence ou avec ce chant.';

  @override
  String get hintAdoration =>
      'Reste dans sa présence. Adore-le avec tes propres mots.';

  @override
  String get hintGratitude => 'Remercie Dieu pour trois choses de ta journée.';

  @override
  String get hintExamen =>
      'Prends le temps de répondre dans ton cœur. Dieu t\'écoute avec amour.';

  @override
  String get hintSilence => 'Un moment de silence avec Dieu.';

  @override
  String get restBody =>
      'Laisse la musique t\'accompagner. Respire lentement, et repose-toi en Dieu.';

  @override
  String get nextStep => 'Étape suivante';

  @override
  String get previousStep => 'Étape précédente';

  @override
  String nextStepIn(int m, String s) {
    return 'Étape suivante dans $m:$s';
  }

  @override
  String get musicVolume => 'Volume de la musique';

  @override
  String get sleepTimer => 'Minuterie sommeil';

  @override
  String get sleepTimerOff => 'Désactivée';

  @override
  String sleepTimerAt(String time) {
    return 'La musique s\'arrêtera à $time';
  }

  @override
  String get singAlong =>
      'Chante avec la musique, ou lis les paroles dans ton cœur.';

  @override
  String get readOrPray => 'Lis-le à voix haute ou prie-le dans ton cœur.';

  @override
  String get refrainLabel => 'Refrain';

  @override
  String get psalmLabel => 'Psaume';

  @override
  String get worshipTitle => 'Louange & Adoration';

  @override
  String get worshipSubtitle =>
      'Instrumentaux, cantiques et psaumes pour adorer Dieu';

  @override
  String get worshipIntro =>
      'Des musiques composées pour Jéricho et des chants à chanter ou prier, pour entrer dans la présence de Dieu.';

  @override
  String get worshipInstrumentals => 'Instrumentaux';

  @override
  String get worshipEvening => 'Pour le soir';

  @override
  String get trackPraise => 'Louange';

  @override
  String get trackAdoration => 'Adoration';

  @override
  String get trackThanks => 'Reconnaissance';

  @override
  String get trackPresence => 'Présence de Dieu';

  @override
  String get playMusic => 'Écouter';

  @override
  String get stopMusic => 'Arrêter la musique';

  @override
  String get worshipMusic => 'Musique de louange';

  @override
  String get worshipMusicBody => 'La musique du premier temps du rendez-vous.';

  @override
  String get worshipMusicJericho => 'Les instrumentaux de Jéricho';

  @override
  String get worshipMusicFile => 'Mes chants du téléphone';

  @override
  String get worshipMusicLink => 'Un lien (YouTube, Spotify…)';

  @override
  String get myWorshipFile => 'Mon chant';

  @override
  String get myWorshipLink => 'Mon lien de louange';

  @override
  String get openMySong => 'Ouvrir mon chant';

  @override
  String get reminderMorning => 'Rappel du matin';

  @override
  String get reminderEvening => 'Rappel du soir';

  @override
  String get devotionReminderChannel => 'Rendez-vous avec Dieu';

  @override
  String get devotionReminderChannelDescription =>
      'Les rappels des rendez-vous du matin et du soir';

  @override
  String get devotionReminderMorningBody =>
      'Il est temps de prendre quelques minutes avec Dieu. Viens lui confier ta journée.';

  @override
  String get devotionReminderEveningBody =>
      'Avant de dormir, dépose ta journée entre ses mains.';

  @override
  String get devotionLengthHint =>
      'Court : environ 7 minutes. Complet : environ 15 minutes.';

  @override
  String get worshipShort => 'Louange';

  @override
  String get mySongs => 'Mes chants';

  @override
  String get mySongsIntro =>
      'Les chants de louange de ton téléphone, copiés dans Jéricho : ils se lisent même hors ligne, et le fichier d\'origine ne change pas.';

  @override
  String get mySongsEmpty =>
      'Aucun chant pour l\'instant. Ajoute tes chants de louange préférés depuis ton téléphone.';

  @override
  String get mySongsAdd => 'Ajouter des chants';

  @override
  String get mySongsAdding => 'Copie des chants…';

  @override
  String mySongsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chants ajoutés',
      one: '1 chant ajouté',
      zero: 'Ces chants sont déjà dans ta liste',
    );
    return '$_temp0';
  }

  @override
  String mySongsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chants',
      one: '1 chant',
      zero: 'Aucun chant',
    );
    return '$_temp0';
  }

  @override
  String get mySongsForDevotions => 'Pour la louange de mes rendez-vous';

  @override
  String get mySongsForDevotionsHint =>
      'Un chant différent chaque jour, le matin et le soir.';

  @override
  String get mySongsManage => 'Gérer';

  @override
  String get mySongsPlayAll => 'Tout écouter';

  @override
  String get mySongsReorderHint =>
      'Maintiens un chant puis fais-le glisser pour changer l\'ordre.';

  @override
  String get mySongRename => 'Renommer';

  @override
  String get mySongRemove => 'Retirer de la liste';

  @override
  String mySongRemoveTitle(String title) {
    return 'Retirer « $title » ?';
  }

  @override
  String get mySongRemoveBody =>
      'Le chant est retiré de Jéricho. Le fichier de ton téléphone ne change pas.';

  @override
  String get mySongsNoneForDevotion =>
      'Ta liste de chants est vide : la musique de Jéricho t\'accompagne.';

  @override
  String get otherSong => 'Autre chant';

  @override
  String get nextSong => 'Chant suivant';

  @override
  String get supportTitle => 'Soutenir Jéricho';

  @override
  String get supportSubtitle => 'Gratuite pour tous, portée par vos dons';

  @override
  String get supportTileBody =>
      'Jéricho est gratuite : un don nous aide à continuer';

  @override
  String get supportBody =>
      'Jéricho est et restera gratuite, sans publicité ni abonnement. Les serveurs, la voix et le guide coûtent chaque mois : si l\'application te fait du bien, tu peux nous aider à la garder ouverte à tous par un don, du montant que tu veux.';

  @override
  String get supportCopy => 'Copier le numéro';

  @override
  String get supportNumberCopied => 'Numéro copié';

  @override
  String supportOpenMenu(String code) {
    return 'Ouvrir $code';
  }

  @override
  String get supportHowTo =>
      'Ouvre le menu de ton opérateur, choisis « Transfert d\'argent », colle le numéro et entre le montant. Vérifie le nom du bénéficiaire avant de valider.';

  @override
  String get supportThanks =>
      'Merci pour ton soutien. Que le Seigneur te bénisse !';
}
