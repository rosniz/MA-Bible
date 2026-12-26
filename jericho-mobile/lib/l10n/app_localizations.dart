import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L10n
/// returned by `L10n.of(context)`.
///
/// Applications need to include `L10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L10n.localizationsDelegates,
///   supportedLocales: L10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L10n.supportedLocales
/// property.
abstract class L10n {
  L10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L10n of(BuildContext context) {
    return Localizations.of<L10n>(context, L10n)!;
  }

  static const LocalizationsDelegate<L10n> delegate = _L10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appName.
  ///
  /// In fr, this message translates to:
  /// **'Jéricho'**
  String get appName;

  /// No description provided for @navToday.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get navToday;

  /// No description provided for @navBible.
  ///
  /// In fr, this message translates to:
  /// **'Bible'**
  String get navBible;

  /// No description provided for @navMeditate.
  ///
  /// In fr, this message translates to:
  /// **'Méditer'**
  String get navMeditate;

  /// No description provided for @navCombats.
  ///
  /// In fr, this message translates to:
  /// **'Combats'**
  String get navCombats;

  /// No description provided for @navMe.
  ///
  /// In fr, this message translates to:
  /// **'Moi'**
  String get navMe;

  /// No description provided for @greetingMorning.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour'**
  String get greetingMorning;

  /// No description provided for @greetingEvening.
  ///
  /// In fr, this message translates to:
  /// **'Bonsoir'**
  String get greetingEvening;

  /// No description provided for @verseOfTheDay.
  ///
  /// In fr, this message translates to:
  /// **'VERSET DU JOUR'**
  String get verseOfTheDay;

  /// No description provided for @continueReading.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre la lecture'**
  String get continueReading;

  /// No description provided for @read.
  ///
  /// In fr, this message translates to:
  /// **'Lire'**
  String get read;

  /// No description provided for @offline.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne'**
  String get offline;

  /// No description provided for @chooseBook.
  ///
  /// In fr, this message translates to:
  /// **'Choisir un livre'**
  String get chooseBook;

  /// No description provided for @oldTestament.
  ///
  /// In fr, this message translates to:
  /// **'Ancien Testament'**
  String get oldTestament;

  /// No description provided for @newTestament.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau Testament'**
  String get newTestament;

  /// No description provided for @chapter.
  ///
  /// In fr, this message translates to:
  /// **'Chapitre'**
  String get chapter;

  /// No description provided for @chaptersCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 chapitre} other{{count} chapitres}}'**
  String chaptersCount(int count);

  /// No description provided for @previousChapter.
  ///
  /// In fr, this message translates to:
  /// **'Chapitre précédent'**
  String get previousChapter;

  /// No description provided for @nextChapter.
  ///
  /// In fr, this message translates to:
  /// **'Chapitre suivant'**
  String get nextChapter;

  /// No description provided for @textSize.
  ///
  /// In fr, this message translates to:
  /// **'Taille du texte'**
  String get textSize;

  /// No description provided for @search.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher'**
  String get search;

  /// No description provided for @searchHint.
  ///
  /// In fr, this message translates to:
  /// **'Un mot, une phrase…'**
  String get searchHint;

  /// No description provided for @searchEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun verset trouvé'**
  String get searchEmpty;

  /// No description provided for @searchResults.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 verset} other{{count} versets}}'**
  String searchResults(int count);

  /// No description provided for @meditate.
  ///
  /// In fr, this message translates to:
  /// **'Méditer'**
  String get meditate;

  /// No description provided for @listen.
  ///
  /// In fr, this message translates to:
  /// **'Écouter'**
  String get listen;

  /// No description provided for @note.
  ///
  /// In fr, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @copy.
  ///
  /// In fr, this message translates to:
  /// **'Copier'**
  String get copy;

  /// No description provided for @share.
  ///
  /// In fr, this message translates to:
  /// **'Partager'**
  String get share;

  /// No description provided for @copied.
  ///
  /// In fr, this message translates to:
  /// **'Verset copié'**
  String get copied;

  /// No description provided for @highlightGold.
  ///
  /// In fr, this message translates to:
  /// **'Surligner en or'**
  String get highlightGold;

  /// No description provided for @highlightBlue.
  ///
  /// In fr, this message translates to:
  /// **'Surligner en bleu'**
  String get highlightBlue;

  /// No description provided for @highlightRose.
  ///
  /// In fr, this message translates to:
  /// **'Surligner en rose'**
  String get highlightRose;

  /// No description provided for @highlightGreen.
  ///
  /// In fr, this message translates to:
  /// **'Surligner en vert'**
  String get highlightGreen;

  /// No description provided for @removeHighlight.
  ///
  /// In fr, this message translates to:
  /// **'Retirer le surlignage'**
  String get removeHighlight;

  /// No description provided for @comingSoon.
  ///
  /// In fr, this message translates to:
  /// **'Bientôt disponible'**
  String get comingSoon;

  /// No description provided for @comingSoonBody.
  ///
  /// In fr, this message translates to:
  /// **'Cet espace arrive dans une prochaine étape du développement.'**
  String get comingSoonBody;

  /// No description provided for @meditateIntro.
  ///
  /// In fr, this message translates to:
  /// **'Médite la Parole avec l\'IA, pose tes questions et prie à voix haute, les yeux fermés.'**
  String get meditateIntro;

  /// No description provided for @combatsIntro.
  ///
  /// In fr, this message translates to:
  /// **'Choisis la muraille à faire tomber et marche jour après jour jusqu\'à la victoire.'**
  String get combatsIntro;

  /// No description provided for @meIntro.
  ///
  /// In fr, this message translates to:
  /// **'Tes favoris, notes, journal de prière et réglages.'**
  String get meIntro;

  /// No description provided for @loadingBible.
  ///
  /// In fr, this message translates to:
  /// **'Préparation de la Bible…'**
  String get loadingBible;

  /// No description provided for @errorGeneric.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue'**
  String get errorGeneric;

  /// No description provided for @favorite.
  ///
  /// In fr, this message translates to:
  /// **'Favori'**
  String get favorite;

  /// No description provided for @favoriteAdded.
  ///
  /// In fr, this message translates to:
  /// **'Ajouté aux favoris'**
  String get favoriteAdded;

  /// No description provided for @favoriteRemoved.
  ///
  /// In fr, this message translates to:
  /// **'Retiré des favoris'**
  String get favoriteRemoved;

  /// No description provided for @noteHint.
  ///
  /// In fr, this message translates to:
  /// **'Ce que ce verset te dit…'**
  String get noteHint;

  /// No description provided for @save.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get delete;

  /// No description provided for @hasNote.
  ///
  /// In fr, this message translates to:
  /// **'Note personnelle'**
  String get hasNote;

  /// No description provided for @isFavorite.
  ///
  /// In fr, this message translates to:
  /// **'Favori'**
  String get isFavorite;

  /// No description provided for @welcomeTagline.
  ///
  /// In fr, this message translates to:
  /// **'Jusqu\'à ce que les murs tombent'**
  String get welcomeTagline;

  /// No description provided for @welcomeBody.
  ///
  /// In fr, this message translates to:
  /// **'La Parole, la méditation et la prière pour mener tes combats spirituels jusqu\'à la victoire.'**
  String get welcomeBody;

  /// No description provided for @start.
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get start;

  /// No description provided for @haveAccount.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai déjà un compte'**
  String get haveAccount;

  /// No description provided for @stepOf.
  ///
  /// In fr, this message translates to:
  /// **'Étape {step} sur {total}'**
  String stepOf(int step, int total);

  /// No description provided for @profileTitle.
  ///
  /// In fr, this message translates to:
  /// **'Qui es-tu ?'**
  String get profileTitle;

  /// No description provided for @profileBody.
  ///
  /// In fr, this message translates to:
  /// **'Jéricho adapte ses prières, ses méditations et son langage à ta vie.'**
  String get profileBody;

  /// No description provided for @profileChild.
  ///
  /// In fr, this message translates to:
  /// **'Enfant'**
  String get profileChild;

  /// No description provided for @profileChildDetail.
  ///
  /// In fr, this message translates to:
  /// **'Des mots simples, des histoires et des couleurs'**
  String get profileChildDetail;

  /// No description provided for @profileYouth.
  ///
  /// In fr, this message translates to:
  /// **'Jeune'**
  String get profileYouth;

  /// No description provided for @profileYouthDetail.
  ///
  /// In fr, this message translates to:
  /// **'Études, identité, relations, avenir'**
  String get profileYouthDetail;

  /// No description provided for @profileAdult.
  ///
  /// In fr, this message translates to:
  /// **'Adulte'**
  String get profileAdult;

  /// No description provided for @profileAdultDetail.
  ///
  /// In fr, this message translates to:
  /// **'Travail, foyer, combats personnels'**
  String get profileAdultDetail;

  /// No description provided for @profileFamily.
  ///
  /// In fr, this message translates to:
  /// **'Famille'**
  String get profileFamily;

  /// No description provided for @profileFamilyDetail.
  ///
  /// In fr, this message translates to:
  /// **'Prier et lire ensemble, parents et enfants'**
  String get profileFamilyDetail;

  /// No description provided for @profileMinistry.
  ///
  /// In fr, this message translates to:
  /// **'Ministère'**
  String get profileMinistry;

  /// No description provided for @profileMinistryDetail.
  ///
  /// In fr, this message translates to:
  /// **'Prêtre, pasteur, prophète, intercesseur'**
  String get profileMinistryDetail;

  /// No description provided for @continueLabel.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get continueLabel;

  /// No description provided for @accountTitle.
  ///
  /// In fr, this message translates to:
  /// **'Crée ton compte'**
  String get accountTitle;

  /// No description provided for @accountBody.
  ///
  /// In fr, this message translates to:
  /// **'Pour retrouver tes combats, tes notes et tes prières sur tous tes appareils.'**
  String get accountBody;

  /// No description provided for @loginTitle.
  ///
  /// In fr, this message translates to:
  /// **'Content de te revoir'**
  String get loginTitle;

  /// No description provided for @loginBody.
  ///
  /// In fr, this message translates to:
  /// **'Connecte-toi pour retrouver ton parcours.'**
  String get loginBody;

  /// No description provided for @firstName.
  ///
  /// In fr, this message translates to:
  /// **'Prénom'**
  String get firstName;

  /// No description provided for @email.
  ///
  /// In fr, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get password;

  /// No description provided for @passwordHelp.
  ///
  /// In fr, this message translates to:
  /// **'8 caractères minimum, pas uniquement des chiffres'**
  String get passwordHelp;

  /// No description provided for @showPassword.
  ///
  /// In fr, this message translates to:
  /// **'Afficher le mot de passe'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In fr, this message translates to:
  /// **'Masquer le mot de passe'**
  String get hidePassword;

  /// No description provided for @createAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créer mon compte'**
  String get createAccount;

  /// No description provided for @login.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get login;

  /// No description provided for @noAccountYet.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de compte ? En créer un'**
  String get noAccountYet;

  /// No description provided for @alreadyAccount.
  ///
  /// In fr, this message translates to:
  /// **'Déjà un compte ? Se connecter'**
  String get alreadyAccount;

  /// No description provided for @skipAccount.
  ///
  /// In fr, this message translates to:
  /// **'Continuer sans compte'**
  String get skipAccount;

  /// No description provided for @networkError.
  ///
  /// In fr, this message translates to:
  /// **'Pas de connexion internet. Vérifie ton réseau et réessaie.'**
  String get networkError;

  /// No description provided for @fieldRequired.
  ///
  /// In fr, this message translates to:
  /// **'Ce champ est obligatoire'**
  String get fieldRequired;

  /// No description provided for @invalidEmail.
  ///
  /// In fr, this message translates to:
  /// **'Adresse email invalide'**
  String get invalidEmail;

  /// No description provided for @passwordTooShort.
  ///
  /// In fr, this message translates to:
  /// **'8 caractères minimum'**
  String get passwordTooShort;

  /// No description provided for @greetingName.
  ///
  /// In fr, this message translates to:
  /// **'{greeting}, {name}'**
  String greetingName(String greeting, String name);

  /// No description provided for @myProfile.
  ///
  /// In fr, this message translates to:
  /// **'Mon profil'**
  String get myProfile;

  /// No description provided for @account.
  ///
  /// In fr, this message translates to:
  /// **'Compte'**
  String get account;

  /// No description provided for @notSignedIn.
  ///
  /// In fr, this message translates to:
  /// **'Tu utilises Jéricho sans compte. Tes données restent sur ce téléphone.'**
  String get notSignedIn;

  /// No description provided for @logout.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get logout;

  /// No description provided for @favoritesCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun favori} =1{1 verset favori} other{{count} versets favoris}}'**
  String favoritesCount(int count);

  /// No description provided for @notesCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune note} =1{1 note} other{{count} notes}}'**
  String notesCount(int count);

  /// No description provided for @change.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get change;

  /// No description provided for @combatsSignInTitle.
  ///
  /// In fr, this message translates to:
  /// **'Un compte pour tes combats'**
  String get combatsSignInTitle;

  /// No description provided for @combatsSignInBody.
  ///
  /// In fr, this message translates to:
  /// **'Chaque jour, une prière est préparée pour ton combat et gardée sur ton compte, pour ne rien perdre de ton parcours.'**
  String get combatsSignInBody;

  /// No description provided for @combatsEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Quelle muraille veux-tu voir tomber ?'**
  String get combatsEmptyTitle;

  /// No description provided for @combatsEmptyBody.
  ///
  /// In fr, this message translates to:
  /// **'Choisis un combat, marche 7, 21 ou 40 jours avec la Parole et la prière, et regarde la muraille tomber pierre après pierre.'**
  String get combatsEmptyBody;

  /// No description provided for @startCombat.
  ///
  /// In fr, this message translates to:
  /// **'Commencer un combat'**
  String get startCombat;

  /// No description provided for @activeCombats.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get activeCombats;

  /// No description provided for @victories.
  ///
  /// In fr, this message translates to:
  /// **'Victoires'**
  String get victories;

  /// No description provided for @dayOf.
  ///
  /// In fr, this message translates to:
  /// **'Jour {day} sur {total}'**
  String dayOf(int day, int total);

  /// No description provided for @dayN.
  ///
  /// In fr, this message translates to:
  /// **'Jour {day}'**
  String dayN(int day);

  /// No description provided for @stonesFallen.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune pierre tombée} =1{1 pierre tombée} other{{count} pierres tombées}}'**
  String stonesFallen(int count);

  /// No description provided for @streakDays.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 jour d\'affilée} other{{count} jours d\'affilée}}'**
  String streakDays(int count);

  /// No description provided for @prayToday.
  ///
  /// In fr, this message translates to:
  /// **'Prier aujourd\'hui'**
  String get prayToday;

  /// No description provided for @todayDone.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui est accompli'**
  String get todayDone;

  /// No description provided for @myCombat.
  ///
  /// In fr, this message translates to:
  /// **'Mon combat en cours'**
  String get myCombat;

  /// No description provided for @newCombatTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau combat'**
  String get newCombatTitle;

  /// No description provided for @newCombatCategory.
  ///
  /// In fr, this message translates to:
  /// **'Quel est ton combat ?'**
  String get newCombatCategory;

  /// No description provided for @newCombatDetails.
  ///
  /// In fr, this message translates to:
  /// **'Dis-le avec tes mots'**
  String get newCombatDetails;

  /// No description provided for @combatTitleLabel.
  ///
  /// In fr, this message translates to:
  /// **'Titre du combat'**
  String get combatTitleLabel;

  /// No description provided for @combatTitleHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. Briser le cycle des échecs dans ma famille'**
  String get combatTitleHint;

  /// No description provided for @combatIntentionLabel.
  ///
  /// In fr, this message translates to:
  /// **'La situation (facultatif)'**
  String get combatIntentionLabel;

  /// No description provided for @combatIntentionHint.
  ///
  /// In fr, this message translates to:
  /// **'Décris ce que tu vis. Ce texte sert uniquement à préparer tes prières.'**
  String get combatIntentionHint;

  /// No description provided for @newCombatDuration.
  ///
  /// In fr, this message translates to:
  /// **'Combien de jours ?'**
  String get newCombatDuration;

  /// No description provided for @durationDays.
  ///
  /// In fr, this message translates to:
  /// **'{count} jours'**
  String durationDays(int count);

  /// No description provided for @duration7Detail.
  ///
  /// In fr, this message translates to:
  /// **'Sept tours, comme autour de Jéricho'**
  String get duration7Detail;

  /// No description provided for @duration21Detail.
  ///
  /// In fr, this message translates to:
  /// **'Persévérer comme Daniel'**
  String get duration21Detail;

  /// No description provided for @duration40Detail.
  ///
  /// In fr, this message translates to:
  /// **'Un temps de consécration'**
  String get duration40Detail;

  /// No description provided for @launchCombat.
  ///
  /// In fr, this message translates to:
  /// **'Commencer le combat'**
  String get launchCombat;

  /// No description provided for @catAltars.
  ///
  /// In fr, this message translates to:
  /// **'Briser les autels'**
  String get catAltars;

  /// No description provided for @catBlockages.
  ///
  /// In fr, this message translates to:
  /// **'Lever les blocages'**
  String get catBlockages;

  /// No description provided for @catGenerational.
  ///
  /// In fr, this message translates to:
  /// **'Briser les liens familiaux'**
  String get catGenerational;

  /// No description provided for @catDeliverance.
  ///
  /// In fr, this message translates to:
  /// **'Délivrance'**
  String get catDeliverance;

  /// No description provided for @catHealing.
  ///
  /// In fr, this message translates to:
  /// **'Guérison'**
  String get catHealing;

  /// No description provided for @catProvision.
  ///
  /// In fr, this message translates to:
  /// **'Provision et finances'**
  String get catProvision;

  /// No description provided for @catFamily.
  ///
  /// In fr, this message translates to:
  /// **'Foyer et famille'**
  String get catFamily;

  /// No description provided for @catAddiction.
  ///
  /// In fr, this message translates to:
  /// **'Liberté face aux dépendances'**
  String get catAddiction;

  /// No description provided for @catDirection.
  ///
  /// In fr, this message translates to:
  /// **'Direction et appel'**
  String get catDirection;

  /// No description provided for @catOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre combat'**
  String get catOther;

  /// No description provided for @stepVerse.
  ///
  /// In fr, this message translates to:
  /// **'Lire la Parole'**
  String get stepVerse;

  /// No description provided for @stepMeditation.
  ///
  /// In fr, this message translates to:
  /// **'Méditer'**
  String get stepMeditation;

  /// No description provided for @stepPrayer.
  ///
  /// In fr, this message translates to:
  /// **'Prier'**
  String get stepPrayer;

  /// No description provided for @stepAction.
  ///
  /// In fr, this message translates to:
  /// **'Agir'**
  String get stepAction;

  /// No description provided for @meditation.
  ///
  /// In fr, this message translates to:
  /// **'Méditation'**
  String get meditation;

  /// No description provided for @prayer.
  ///
  /// In fr, this message translates to:
  /// **'Prière'**
  String get prayer;

  /// No description provided for @prayerPraise.
  ///
  /// In fr, this message translates to:
  /// **'Louange'**
  String get prayerPraise;

  /// No description provided for @prayerRepentance.
  ///
  /// In fr, this message translates to:
  /// **'Repentance'**
  String get prayerRepentance;

  /// No description provided for @prayerProclamation.
  ///
  /// In fr, this message translates to:
  /// **'Proclamation'**
  String get prayerProclamation;

  /// No description provided for @prayerWarfare.
  ///
  /// In fr, this message translates to:
  /// **'Combat'**
  String get prayerWarfare;

  /// No description provided for @prayerThanksgiving.
  ///
  /// In fr, this message translates to:
  /// **'Action de grâce'**
  String get prayerThanksgiving;

  /// No description provided for @declaration.
  ///
  /// In fr, this message translates to:
  /// **'Déclare à voix haute'**
  String get declaration;

  /// No description provided for @todayAction.
  ///
  /// In fr, this message translates to:
  /// **'Action du jour'**
  String get todayAction;

  /// No description provided for @prayEyesClosed.
  ///
  /// In fr, this message translates to:
  /// **'Prier les yeux fermés'**
  String get prayEyesClosed;

  /// No description provided for @done.
  ///
  /// In fr, this message translates to:
  /// **'Fait'**
  String get done;

  /// No description provided for @markDone.
  ///
  /// In fr, this message translates to:
  /// **'C\'est fait'**
  String get markDone;

  /// No description provided for @stoneFell.
  ///
  /// In fr, this message translates to:
  /// **'Une pierre est tombée !'**
  String get stoneFell;

  /// No description provided for @preparingPrayer.
  ///
  /// In fr, this message translates to:
  /// **'Préparation de ta prière…'**
  String get preparingPrayer;

  /// No description provided for @fallbackNotice.
  ///
  /// In fr, this message translates to:
  /// **'L\'IA n\'a pas répondu : voici une prière simple. Une prière personnalisée sera préparée à ta prochaine visite.'**
  String get fallbackNotice;

  /// No description provided for @retry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get retry;

  /// No description provided for @loadError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger. Vérifie ta connexion.'**
  String get loadError;

  /// No description provided for @offlineCopy.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne : dernière version enregistrée.'**
  String get offlineCopy;

  /// No description provided for @openInBible.
  ///
  /// In fr, this message translates to:
  /// **'Lire dans la Bible'**
  String get openInBible;

  /// No description provided for @journal.
  ///
  /// In fr, this message translates to:
  /// **'Journal des signes'**
  String get journal;

  /// No description provided for @journalEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Note ici les signes, les réponses et les avancées. Les relire fortifiera ta foi.'**
  String get journalEmpty;

  /// No description provided for @journalAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter au journal'**
  String get journalAdd;

  /// No description provided for @journalHint.
  ///
  /// In fr, this message translates to:
  /// **'Qu\'as-tu vu ou reçu ?'**
  String get journalHint;

  /// No description provided for @kindSign.
  ///
  /// In fr, this message translates to:
  /// **'Signe'**
  String get kindSign;

  /// No description provided for @kindProgress.
  ///
  /// In fr, this message translates to:
  /// **'Avancée'**
  String get kindProgress;

  /// No description provided for @kindNote.
  ///
  /// In fr, this message translates to:
  /// **'Note'**
  String get kindNote;

  /// No description provided for @wallFell.
  ///
  /// In fr, this message translates to:
  /// **'La muraille est tombée'**
  String get wallFell;

  /// No description provided for @victoryTitle.
  ///
  /// In fr, this message translates to:
  /// **'La muraille est tombée !'**
  String get victoryTitle;

  /// No description provided for @victoryBody.
  ///
  /// In fr, this message translates to:
  /// **'Rends gloire à Dieu. Raconte ce qu\'il a fait : ton témoignage fortifiera ta foi.'**
  String get victoryBody;

  /// No description provided for @testimonyHint.
  ///
  /// In fr, this message translates to:
  /// **'Mon témoignage…'**
  String get testimonyHint;

  /// No description provided for @proclaimVictory.
  ///
  /// In fr, this message translates to:
  /// **'Proclamer la victoire'**
  String get proclaimVictory;

  /// No description provided for @victoryOn.
  ///
  /// In fr, this message translates to:
  /// **'Victoire le {date}'**
  String victoryOn(String date);

  /// No description provided for @abandon.
  ///
  /// In fr, this message translates to:
  /// **'Abandonner'**
  String get abandon;

  /// No description provided for @abandonConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Abandonner ce combat ? Tu pourras en commencer un autre quand tu veux.'**
  String get abandonConfirm;

  /// No description provided for @cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// No description provided for @dayLocked.
  ///
  /// In fr, this message translates to:
  /// **'Ce jour arrive bientôt'**
  String get dayLocked;

  /// No description provided for @seeAll.
  ///
  /// In fr, this message translates to:
  /// **'Voir tout'**
  String get seeAll;

  /// No description provided for @statDay.
  ///
  /// In fr, this message translates to:
  /// **'jour'**
  String get statDay;

  /// No description provided for @statStones.
  ///
  /// In fr, this message translates to:
  /// **'pierres tombées'**
  String get statStones;

  /// No description provided for @statStreak.
  ///
  /// In fr, this message translates to:
  /// **'jours d\'affilée'**
  String get statStreak;

  /// No description provided for @reminderChannel.
  ///
  /// In fr, this message translates to:
  /// **'Rappel de prière'**
  String get reminderChannel;

  /// No description provided for @reminderChannelDescription.
  ///
  /// In fr, this message translates to:
  /// **'Le rappel quotidien de ton combat'**
  String get reminderChannelDescription;

  /// No description provided for @reminderBody.
  ///
  /// In fr, this message translates to:
  /// **'Jour {day} sur {total} : un moment avec la Parole et la prière, et une pierre de plus peut tomber.'**
  String reminderBody(int day, int total);

  /// No description provided for @reminderTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rappel chaque jour'**
  String get reminderTitle;

  /// No description provided for @reminderOff.
  ///
  /// In fr, this message translates to:
  /// **'Désactivé'**
  String get reminderOff;

  /// No description provided for @reminderAt.
  ///
  /// In fr, this message translates to:
  /// **'À {time}'**
  String reminderAt(String time);

  /// No description provided for @reminderDenied.
  ///
  /// In fr, this message translates to:
  /// **'Autorise les notifications de Jéricho dans les réglages d\'Android.'**
  String get reminderDenied;

  /// No description provided for @meditateSignInTitle.
  ///
  /// In fr, this message translates to:
  /// **'Méditer avec un guide'**
  String get meditateSignInTitle;

  /// No description provided for @meditateSignInBody.
  ///
  /// In fr, this message translates to:
  /// **'Le guide de Jéricho t\'accompagne dans la Parole : il écoute, éclaire un passage, pose les bonnes questions et prie avec toi. Un compte garde tes méditations.'**
  String get meditateSignInBody;

  /// No description provided for @meditateHeroTitle.
  ///
  /// In fr, this message translates to:
  /// **'Qu\'as-tu sur le cœur ?'**
  String get meditateHeroTitle;

  /// No description provided for @meditateHeroHint.
  ///
  /// In fr, this message translates to:
  /// **'Une question, une situation, un verset… écris ou parle.'**
  String get meditateHeroHint;

  /// No description provided for @meditateVerseOfDay.
  ///
  /// In fr, this message translates to:
  /// **'Méditer le verset du jour'**
  String get meditateVerseOfDay;

  /// No description provided for @meditateMyCombat.
  ///
  /// In fr, this message translates to:
  /// **'Méditer sur mon combat'**
  String get meditateMyCombat;

  /// No description provided for @meditateThisCombat.
  ///
  /// In fr, this message translates to:
  /// **'Méditer sur ce combat'**
  String get meditateThisCombat;

  /// No description provided for @recentMeditations.
  ///
  /// In fr, this message translates to:
  /// **'Méditations récentes'**
  String get recentMeditations;

  /// No description provided for @newMeditation.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle méditation'**
  String get newMeditation;

  /// No description provided for @messageHint.
  ///
  /// In fr, this message translates to:
  /// **'Écris ou parle…'**
  String get messageHint;

  /// No description provided for @guideThinking.
  ///
  /// In fr, this message translates to:
  /// **'Le guide médite avec toi…'**
  String get guideThinking;

  /// No description provided for @listening.
  ///
  /// In fr, this message translates to:
  /// **'Je t\'écoute…'**
  String get listening;

  /// No description provided for @micUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'La dictée vocale n\'est pas disponible sur ce téléphone.'**
  String get micUnavailable;

  /// No description provided for @micDenied.
  ///
  /// In fr, this message translates to:
  /// **'Autorise le micro de Jéricho pour parler au lieu d\'écrire.'**
  String get micDenied;

  /// No description provided for @deleteMeditation.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer la méditation'**
  String get deleteMeditation;

  /// No description provided for @deleteMeditationConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cette méditation et ses messages ?'**
  String get deleteMeditationConfirm;

  /// No description provided for @starterVerse1.
  ///
  /// In fr, this message translates to:
  /// **'Que me dit ce passage aujourd\'hui ?'**
  String get starterVerse1;

  /// No description provided for @starterVerse2.
  ///
  /// In fr, this message translates to:
  /// **'Comment le vivre concrètement ?'**
  String get starterVerse2;

  /// No description provided for @starterVerse3.
  ///
  /// In fr, this message translates to:
  /// **'Prie ce passage avec moi'**
  String get starterVerse3;

  /// No description provided for @starterCombat1.
  ///
  /// In fr, this message translates to:
  /// **'Je me sens découragé dans ce combat'**
  String get starterCombat1;

  /// No description provided for @starterCombat2.
  ///
  /// In fr, this message translates to:
  /// **'Quelle promesse tenir aujourd\'hui ?'**
  String get starterCombat2;

  /// No description provided for @starterCombat3.
  ///
  /// In fr, this message translates to:
  /// **'Prie avec moi pour ce combat'**
  String get starterCombat3;

  /// No description provided for @starterFree1.
  ///
  /// In fr, this message translates to:
  /// **'Je traverse un moment difficile'**
  String get starterFree1;

  /// No description provided for @starterFree2.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai besoin de paix'**
  String get starterFree2;

  /// No description provided for @starterFree3.
  ///
  /// In fr, this message translates to:
  /// **'Je veux grandir dans la prière'**
  String get starterFree3;

  /// No description provided for @aiDisclaimer.
  ///
  /// In fr, this message translates to:
  /// **'Le guide est une IA : il peut se tromper. La Bible reste la référence.'**
  String get aiDisclaimer;

  /// No description provided for @send.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get send;

  /// No description provided for @partIntro.
  ///
  /// In fr, this message translates to:
  /// **'Recueillement'**
  String get partIntro;

  /// No description provided for @partVerse.
  ///
  /// In fr, this message translates to:
  /// **'La Parole'**
  String get partVerse;

  /// No description provided for @voiceFemale.
  ///
  /// In fr, this message translates to:
  /// **'Voix féminine'**
  String get voiceFemale;

  /// No description provided for @voiceMale.
  ///
  /// In fr, this message translates to:
  /// **'Voix masculine'**
  String get voiceMale;

  /// No description provided for @preparingVoice.
  ///
  /// In fr, this message translates to:
  /// **'Préparation de la voix…'**
  String get preparingVoice;

  /// No description provided for @preparingVoiceBody.
  ///
  /// In fr, this message translates to:
  /// **'La première fois, cela peut prendre jusqu\'à une minute. Ensuite, la prière reste sur ton téléphone, même hors ligne.'**
  String get preparingVoiceBody;

  /// No description provided for @closeEyes.
  ///
  /// In fr, this message translates to:
  /// **'Ferme les yeux. La voix te guide.'**
  String get closeEyes;

  /// No description provided for @amen.
  ///
  /// In fr, this message translates to:
  /// **'Amen'**
  String get amen;

  /// No description provided for @prayerDone.
  ///
  /// In fr, this message translates to:
  /// **'Ta prière est montée vers Dieu.'**
  String get prayerDone;

  /// No description provided for @back.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get back;

  /// No description provided for @showText.
  ///
  /// In fr, this message translates to:
  /// **'Afficher le texte'**
  String get showText;

  /// No description provided for @hideText.
  ///
  /// In fr, this message translates to:
  /// **'Masquer le texte'**
  String get hideText;

  /// No description provided for @voiceUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'La voix n\'est pas disponible pour le moment.'**
  String get voiceUnavailable;

  /// No description provided for @nextPart.
  ///
  /// In fr, this message translates to:
  /// **'Partie suivante'**
  String get nextPart;

  /// No description provided for @rewind10.
  ///
  /// In fr, this message translates to:
  /// **'Reculer de 10 secondes'**
  String get rewind10;

  /// No description provided for @pause.
  ///
  /// In fr, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @play.
  ///
  /// In fr, this message translates to:
  /// **'Lecture'**
  String get play;

  /// No description provided for @audioChannel.
  ///
  /// In fr, this message translates to:
  /// **'Prière'**
  String get audioChannel;

  /// No description provided for @widgetPray.
  ///
  /// In fr, this message translates to:
  /// **'Prier'**
  String get widgetPray;

  /// No description provided for @widgetDone.
  ///
  /// In fr, this message translates to:
  /// **'✓ Fait'**
  String get widgetDone;

  /// No description provided for @wallpaperTitle.
  ///
  /// In fr, this message translates to:
  /// **'Fond d\'écran Jéricho'**
  String get wallpaperTitle;

  /// No description provided for @wallpaperBody.
  ///
  /// In fr, this message translates to:
  /// **'Les versets défilent sur ton écran verrouillé'**
  String get wallpaperBody;

  /// No description provided for @wallpaperUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Ton téléphone ne propose pas les fonds d\'écran animés.'**
  String get wallpaperUnavailable;

  /// No description provided for @shareSquare.
  ///
  /// In fr, this message translates to:
  /// **'Carré'**
  String get shareSquare;

  /// No description provided for @shareStory.
  ///
  /// In fr, this message translates to:
  /// **'Story'**
  String get shareStory;

  /// No description provided for @shareFailed.
  ///
  /// In fr, this message translates to:
  /// **'Le partage n\'a pas pu se faire.'**
  String get shareFailed;

  /// No description provided for @shareEyebrowWord.
  ///
  /// In fr, this message translates to:
  /// **'La Parole'**
  String get shareEyebrowWord;

  /// No description provided for @shareEyebrowDeclaration.
  ///
  /// In fr, this message translates to:
  /// **'Déclaration'**
  String get shareEyebrowDeclaration;

  /// No description provided for @shareEyebrowVictory.
  ///
  /// In fr, this message translates to:
  /// **'Victoire'**
  String get shareEyebrowVictory;

  /// No description provided for @shareVictory.
  ///
  /// In fr, this message translates to:
  /// **'Partager ma victoire'**
  String get shareVictory;

  /// No description provided for @victoryShareHeadline.
  ///
  /// In fr, this message translates to:
  /// **'{days} jours de combat'**
  String victoryShareHeadline(int days);

  /// No description provided for @victoryShareBody.
  ///
  /// In fr, this message translates to:
  /// **'La muraille est tombée. À Dieu soit la gloire !'**
  String get victoryShareBody;

  /// No description provided for @plansTitle.
  ///
  /// In fr, this message translates to:
  /// **'Plans de lecture'**
  String get plansTitle;

  /// No description provided for @plansIntro.
  ///
  /// In fr, this message translates to:
  /// **'Avance dans la Parole, un jour après l\'autre, à ton rythme.'**
  String get plansIntro;

  /// No description provided for @plansActive.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get plansActive;

  /// No description provided for @plansAll.
  ///
  /// In fr, this message translates to:
  /// **'Tous les plans'**
  String get plansAll;

  /// No description provided for @planSummary.
  ///
  /// In fr, this message translates to:
  /// **'{days} jours · {chapters} chapitres'**
  String planSummary(int days, int chapters);

  /// No description provided for @planProgress.
  ///
  /// In fr, this message translates to:
  /// **'{done} sur {total} jours lus'**
  String planProgress(int done, int total);

  /// No description provided for @planStart.
  ///
  /// In fr, this message translates to:
  /// **'Commencer ce plan'**
  String get planStart;

  /// No description provided for @planStop.
  ///
  /// In fr, this message translates to:
  /// **'Arrêter ce plan'**
  String get planStop;

  /// No description provided for @planStopConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Ta progression sur ce plan sera effacée.'**
  String get planStopConfirm;

  /// No description provided for @planToday.
  ///
  /// In fr, this message translates to:
  /// **'Lecture du jour'**
  String get planToday;

  /// No description provided for @planMarkRead.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai lu'**
  String get planMarkRead;

  /// No description provided for @planMarkUnread.
  ///
  /// In fr, this message translates to:
  /// **'Lu · marquer comme non lu'**
  String get planMarkUnread;

  /// No description provided for @planMeditate.
  ///
  /// In fr, this message translates to:
  /// **'Méditer ce passage'**
  String get planMeditate;

  /// No description provided for @planFinished.
  ///
  /// In fr, this message translates to:
  /// **'Plan terminé ! Que la Parole porte du fruit en toi.'**
  String get planFinished;

  /// No description provided for @planDayDone.
  ///
  /// In fr, this message translates to:
  /// **'Jour {day} lu. Continue demain !'**
  String planDayDone(int day);

  /// No description provided for @verseForCombat.
  ///
  /// In fr, this message translates to:
  /// **'Pour ton combat : {title}'**
  String verseForCombat(String title);

  /// No description provided for @languageTitle.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get languageTitle;

  /// No description provided for @languageSystem.
  ///
  /// In fr, this message translates to:
  /// **'Langue du téléphone'**
  String get languageSystem;

  /// No description provided for @guestTry.
  ///
  /// In fr, this message translates to:
  /// **'Essayer sans compte'**
  String get guestTry;

  /// No description provided for @guestTryHint.
  ///
  /// In fr, this message translates to:
  /// **'3 messages gratuits par jour, sans inscription.'**
  String get guestTryHint;

  /// No description provided for @guestBannerStart.
  ///
  /// In fr, this message translates to:
  /// **'Mode invité : 3 messages gratuits aujourd\'hui. Rien n\'est enregistré.'**
  String get guestBannerStart;

  /// No description provided for @guestBanner.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Mode invité : c\'était ton dernier message gratuit aujourd\'hui.} =1{Mode invité : encore 1 message gratuit aujourd\'hui.} other{Mode invité : encore {count} messages gratuits aujourd\'hui.}}'**
  String guestBanner(int count);

  /// No description provided for @guestLimitTitle.
  ///
  /// In fr, this message translates to:
  /// **'Tes méditations gratuites du jour sont utilisées'**
  String get guestLimitTitle;

  /// No description provided for @guestLimitBody.
  ///
  /// In fr, this message translates to:
  /// **'Crée un compte gratuit pour continuer à méditer, garder tes méditations et lancer tes combats. Sinon, reviens demain.'**
  String get guestLimitBody;

  /// No description provided for @searchAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout'**
  String get searchAll;

  /// No description provided for @oldTestamentShort.
  ///
  /// In fr, this message translates to:
  /// **'AT'**
  String get oldTestamentShort;

  /// No description provided for @newTestamentShort.
  ///
  /// In fr, this message translates to:
  /// **'NT'**
  String get newTestamentShort;

  /// No description provided for @todayBlessing.
  ///
  /// In fr, this message translates to:
  /// **'Que le Seigneur fortifie ta foi aujourd’hui et te donne la victoire.'**
  String get todayBlessing;

  /// No description provided for @readPassage.
  ///
  /// In fr, this message translates to:
  /// **'Lire le passage'**
  String get readPassage;

  /// No description provided for @combatsHeroTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes combats spirituels'**
  String get combatsHeroTitle;

  /// No description provided for @combatsHeroSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Engage-toi dans la prière avec un objectif clair et vois Dieu agir.'**
  String get combatsHeroSubtitle;

  /// No description provided for @combatsQuote.
  ///
  /// In fr, this message translates to:
  /// **'Les armes avec lesquelles nous combattons ne sont pas charnelles ; mais elles sont puissantes, par la vertu de Dieu, pour renverser des forteresses.'**
  String get combatsQuote;

  /// No description provided for @combatsQuoteRef.
  ///
  /// In fr, this message translates to:
  /// **'2 Corinthiens 10:4'**
  String get combatsQuoteRef;

  /// No description provided for @meditateHeaderTitle.
  ///
  /// In fr, this message translates to:
  /// **'Prends un temps avec Dieu'**
  String get meditateHeaderTitle;

  /// No description provided for @meditateHeaderSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Médite la Parole, écoute Sa voix et laisse-la transformer ta vie.'**
  String get meditateHeaderSubtitle;

  /// No description provided for @chapterOf.
  ///
  /// In fr, this message translates to:
  /// **'Chapitre {chapter} sur {total}'**
  String chapterOf(int chapter, int total);

  /// No description provided for @selectedVerses.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{verset sélectionné} other{{count} versets sélectionnés}}'**
  String selectedVerses(int count);

  /// No description provided for @bibleBooks.
  ///
  /// In fr, this message translates to:
  /// **'Livres de la Bible'**
  String get bibleBooks;

  /// No description provided for @startNewCombat.
  ///
  /// In fr, this message translates to:
  /// **'Commencer un nouveau combat'**
  String get startNewCombat;

  /// No description provided for @activeCombatsCount.
  ///
  /// In fr, this message translates to:
  /// **'Mes combats en cours ({count})'**
  String activeCombatsCount(int count);

  /// No description provided for @discoverCombats.
  ///
  /// In fr, this message translates to:
  /// **'Combats à découvrir'**
  String get discoverCombats;

  /// No description provided for @statusActive.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get statusActive;

  /// No description provided for @catAltarsDetail.
  ///
  /// In fr, this message translates to:
  /// **'Briser les autels et influences spirituelles.'**
  String get catAltarsDetail;

  /// No description provided for @catBlockagesDetail.
  ///
  /// In fr, this message translates to:
  /// **'Faire tomber les obstacles et résistances.'**
  String get catBlockagesDetail;

  /// No description provided for @catGenerationalDetail.
  ///
  /// In fr, this message translates to:
  /// **'Rompre les schémas hérités de la lignée.'**
  String get catGenerationalDetail;

  /// No description provided for @catDeliveranceDetail.
  ///
  /// In fr, this message translates to:
  /// **'Être libéré des liens et oppressions.'**
  String get catDeliveranceDetail;

  /// No description provided for @catHealingDetail.
  ///
  /// In fr, this message translates to:
  /// **'Recevoir la guérison du corps et de l’âme.'**
  String get catHealingDetail;

  /// No description provided for @catProvisionDetail.
  ///
  /// In fr, this message translates to:
  /// **'Voir Dieu pourvoir à mes besoins.'**
  String get catProvisionDetail;

  /// No description provided for @catFamilyDetail.
  ///
  /// In fr, this message translates to:
  /// **'Bénir, restaurer et protéger mon foyer.'**
  String get catFamilyDetail;

  /// No description provided for @catAddictionDetail.
  ///
  /// In fr, this message translates to:
  /// **'Être libre de ce qui me tient captif.'**
  String get catAddictionDetail;

  /// No description provided for @catDirectionDetail.
  ///
  /// In fr, this message translates to:
  /// **'Recevoir la sagesse et la direction de Dieu.'**
  String get catDirectionDetail;

  /// No description provided for @catOtherDetail.
  ///
  /// In fr, this message translates to:
  /// **'Un autre domaine, selon ton besoin.'**
  String get catOtherDetail;

  /// No description provided for @stepCombat.
  ///
  /// In fr, this message translates to:
  /// **'Combat'**
  String get stepCombat;

  /// No description provided for @stepIntention.
  ///
  /// In fr, this message translates to:
  /// **'Intention'**
  String get stepIntention;

  /// No description provided for @stepConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmation'**
  String get stepConfirm;

  /// No description provided for @newCombatChooseTitle.
  ///
  /// In fr, this message translates to:
  /// **'Choisis ton combat spirituel'**
  String get newCombatChooseTitle;

  /// No description provided for @newCombatChooseSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Identifie le domaine où tu veux voir Dieu agir avec puissance.'**
  String get newCombatChooseSubtitle;

  /// No description provided for @chooseDuration.
  ///
  /// In fr, this message translates to:
  /// **'Choisis la durée du combat'**
  String get chooseDuration;

  /// No description provided for @chooseDurationHint.
  ///
  /// In fr, this message translates to:
  /// **'Engage-toi sur une période de prière et de persévérance.'**
  String get chooseDurationHint;

  /// No description provided for @confirmCombatTitle.
  ///
  /// In fr, this message translates to:
  /// **'Prêt pour le combat ?'**
  String get confirmCombatTitle;

  /// No description provided for @stonesToFall.
  ///
  /// In fr, this message translates to:
  /// **'{count} pierres à faire tomber'**
  String stonesToFall(int count);

  /// No description provided for @meditateTopicPrompt.
  ///
  /// In fr, this message translates to:
  /// **'Aide-moi à méditer sur {topic}.'**
  String meditateTopicPrompt(String topic);

  /// No description provided for @keyVerse.
  ///
  /// In fr, this message translates to:
  /// **'Verset clé'**
  String get keyVerse;

  /// No description provided for @meditationIdeas.
  ///
  /// In fr, this message translates to:
  /// **'Idées de méditation'**
  String get meditationIdeas;

  /// No description provided for @myMeditations.
  ///
  /// In fr, this message translates to:
  /// **'Mes méditations'**
  String get myMeditations;

  /// No description provided for @guidedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commencer une méditation guidée'**
  String get guidedTitle;

  /// No description provided for @guidedSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Laisse-toi conduire par Dieu sur un sujet qui te concerne.'**
  String get guidedSubtitle;

  /// No description provided for @ideaFaith.
  ///
  /// In fr, this message translates to:
  /// **'la foi'**
  String get ideaFaith;

  /// No description provided for @ideaPatience.
  ///
  /// In fr, this message translates to:
  /// **'la patience'**
  String get ideaPatience;

  /// No description provided for @ideaDeliverance.
  ///
  /// In fr, this message translates to:
  /// **'la délivrance'**
  String get ideaDeliverance;

  /// No description provided for @ideaFamily.
  ///
  /// In fr, this message translates to:
  /// **'ma famille'**
  String get ideaFamily;

  /// No description provided for @ideaForgiveness.
  ///
  /// In fr, this message translates to:
  /// **'le pardon'**
  String get ideaForgiveness;

  /// No description provided for @ideaDirection.
  ///
  /// In fr, this message translates to:
  /// **'la direction de Dieu'**
  String get ideaDirection;

  /// No description provided for @ideaPeace.
  ///
  /// In fr, this message translates to:
  /// **'la paix'**
  String get ideaPeace;

  /// No description provided for @ideaFear.
  ///
  /// In fr, this message translates to:
  /// **'la peur'**
  String get ideaFear;

  /// No description provided for @pray.
  ///
  /// In fr, this message translates to:
  /// **'Prier'**
  String get pray;

  /// No description provided for @statDuration.
  ///
  /// In fr, this message translates to:
  /// **'Durée'**
  String get statDuration;

  /// No description provided for @statOngoing.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get statOngoing;

  /// No description provided for @statEngagement.
  ///
  /// In fr, this message translates to:
  /// **'Engagement'**
  String get statEngagement;

  /// No description provided for @myProgress.
  ///
  /// In fr, this message translates to:
  /// **'Ma progression'**
  String get myProgress;

  /// No description provided for @daysProgress.
  ///
  /// In fr, this message translates to:
  /// **'{done} / {total} jours'**
  String daysProgress(int done, int total);

  /// No description provided for @tabPath.
  ///
  /// In fr, this message translates to:
  /// **'Parcours'**
  String get tabPath;

  /// No description provided for @tabVerses.
  ///
  /// In fr, this message translates to:
  /// **'Versets'**
  String get tabVerses;

  /// No description provided for @tabNotes.
  ///
  /// In fr, this message translates to:
  /// **'Notes'**
  String get tabNotes;

  /// No description provided for @myPath.
  ///
  /// In fr, this message translates to:
  /// **'Mon parcours ({count} jours)'**
  String myPath(int count);

  /// No description provided for @showLess.
  ///
  /// In fr, this message translates to:
  /// **'Voir moins'**
  String get showLess;

  /// No description provided for @startDayN.
  ///
  /// In fr, this message translates to:
  /// **'Commencer le jour {day}'**
  String startDayN(int day);

  /// No description provided for @versesEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Les versets apparaissent au fil des jours ouverts.'**
  String get versesEmpty;

  /// No description provided for @previousDay.
  ///
  /// In fr, this message translates to:
  /// **'Jour précédent'**
  String get previousDay;

  /// No description provided for @nextDay.
  ///
  /// In fr, this message translates to:
  /// **'Jour suivant'**
  String get nextDay;

  /// No description provided for @dayCompleted.
  ///
  /// In fr, this message translates to:
  /// **'Jour accompli'**
  String get dayCompleted;

  /// No description provided for @markCompleted.
  ///
  /// In fr, this message translates to:
  /// **'Marquer comme complété'**
  String get markCompleted;

  /// No description provided for @myTodayAction.
  ///
  /// In fr, this message translates to:
  /// **'Mon action du jour'**
  String get myTodayAction;

  /// No description provided for @readBible.
  ///
  /// In fr, this message translates to:
  /// **'Lire la Bible'**
  String get readBible;

  /// No description provided for @takeNote.
  ///
  /// In fr, this message translates to:
  /// **'Prendre une note'**
  String get takeNote;

  /// No description provided for @listenPrayer.
  ///
  /// In fr, this message translates to:
  /// **'Écouter la prière'**
  String get listenPrayer;

  /// No description provided for @shareDay.
  ///
  /// In fr, this message translates to:
  /// **'Partager ce jour'**
  String get shareDay;

  /// No description provided for @stepDone.
  ///
  /// In fr, this message translates to:
  /// **'Étape faite'**
  String get stepDone;

  /// No description provided for @themeOfDay.
  ///
  /// In fr, this message translates to:
  /// **'Thème du jour'**
  String get themeOfDay;

  /// No description provided for @prayWithFaith.
  ///
  /// In fr, this message translates to:
  /// **'Prie avec foi'**
  String get prayWithFaith;

  /// No description provided for @prayWithFaithBody.
  ///
  /// In fr, this message translates to:
  /// **'Ferme les yeux, calme ton cœur et laisse-toi conduire dans la prière.'**
  String get prayWithFaithBody;

  /// No description provided for @prayerContent.
  ///
  /// In fr, this message translates to:
  /// **'Contenu de la prière'**
  String get prayerContent;

  /// No description provided for @prayerTip.
  ///
  /// In fr, this message translates to:
  /// **'Astuce : mets des écouteurs, ferme les yeux et concentre-toi sur la voix et la présence de Dieu.'**
  String get prayerTip;

  /// No description provided for @markPrayerDone.
  ///
  /// In fr, this message translates to:
  /// **'Marquer la prière comme faite'**
  String get markPrayerDone;

  /// No description provided for @prayerMarked.
  ///
  /// In fr, this message translates to:
  /// **'Prière faite'**
  String get prayerMarked;

  /// No description provided for @guidedPrayerMinutes.
  ///
  /// In fr, this message translates to:
  /// **'Prière guidée · {minutes} min'**
  String guidedPrayerMinutes(int minutes);

  /// No description provided for @forward10.
  ///
  /// In fr, this message translates to:
  /// **'Avancer de 10 secondes'**
  String get forward10;

  /// No description provided for @previousPart.
  ///
  /// In fr, this message translates to:
  /// **'Partie précédente'**
  String get previousPart;

  /// No description provided for @playbackSpeed.
  ///
  /// In fr, this message translates to:
  /// **'Vitesse de lecture'**
  String get playbackSpeed;

  /// No description provided for @prayerVoice.
  ///
  /// In fr, this message translates to:
  /// **'Voix de la prière'**
  String get prayerVoice;

  /// No description provided for @victoryHeadline.
  ///
  /// In fr, this message translates to:
  /// **'Victoire !'**
  String get victoryHeadline;

  /// No description provided for @combatCompleted.
  ///
  /// In fr, this message translates to:
  /// **'Combat complété'**
  String get combatCompleted;

  /// No description provided for @daysDone.
  ///
  /// In fr, this message translates to:
  /// **'Jours accomplis'**
  String get daysDone;

  /// No description provided for @victoryVerse.
  ///
  /// In fr, this message translates to:
  /// **'Lorsque le peuple entendit le son de la trompette, il poussa de grands cris, et la muraille s’écroula.'**
  String get victoryVerse;

  /// No description provided for @victoryVerseRef.
  ///
  /// In fr, this message translates to:
  /// **'Josué 6:20'**
  String get victoryVerseRef;

  /// No description provided for @myReview.
  ///
  /// In fr, this message translates to:
  /// **'Mon bilan'**
  String get myReview;

  /// No description provided for @reviewShown.
  ///
  /// In fr, this message translates to:
  /// **'Ce que Dieu m’a montré'**
  String get reviewShown;

  /// No description provided for @reviewShownBody.
  ///
  /// In fr, this message translates to:
  /// **'Ses vérités, ses directions, mes blocages…'**
  String get reviewShownBody;

  /// No description provided for @reviewAnswered.
  ///
  /// In fr, this message translates to:
  /// **'Mes prières exaucées'**
  String get reviewAnswered;

  /// No description provided for @reviewAnsweredBody.
  ///
  /// In fr, this message translates to:
  /// **'Les réponses et changements observés…'**
  String get reviewAnsweredBody;

  /// No description provided for @reviewResolutions.
  ///
  /// In fr, this message translates to:
  /// **'Mes résolutions pour la suite'**
  String get reviewResolutions;

  /// No description provided for @reviewResolutionsBody.
  ///
  /// In fr, this message translates to:
  /// **'Les habitudes à garder et les prochains combats…'**
  String get reviewResolutionsBody;

  /// No description provided for @reviewCombat.
  ///
  /// In fr, this message translates to:
  /// **'Revoir ce combat'**
  String get reviewCombat;

  /// No description provided for @myTestimony.
  ///
  /// In fr, this message translates to:
  /// **'Mon témoignage'**
  String get myTestimony;

  /// No description provided for @seeMyVictory.
  ///
  /// In fr, this message translates to:
  /// **'Voir ma victoire'**
  String get seeMyVictory;

  /// No description provided for @pwRuleLength.
  ///
  /// In fr, this message translates to:
  /// **'Au moins 8 caractères'**
  String get pwRuleLength;

  /// No description provided for @pwRuleNotNumeric.
  ///
  /// In fr, this message translates to:
  /// **'Pas uniquement des chiffres'**
  String get pwRuleNotNumeric;

  /// No description provided for @pwRuleStrong.
  ///
  /// In fr, this message translates to:
  /// **'Un chiffre et un caractère spécial (conseillé)'**
  String get pwRuleStrong;

  /// No description provided for @passwordNumeric.
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe ne peut pas être uniquement des chiffres'**
  String get passwordNumeric;

  /// No description provided for @meTitle.
  ///
  /// In fr, this message translates to:
  /// **'Moi — Mon profil'**
  String get meTitle;

  /// No description provided for @meSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Mon parcours, mes combats et mes paramètres'**
  String get meSubtitle;

  /// No description provided for @editProfile.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le profil'**
  String get editProfile;

  /// No description provided for @withoutAccount.
  ///
  /// In fr, this message translates to:
  /// **'Sans compte'**
  String get withoutAccount;

  /// No description provided for @statCombatsLed.
  ///
  /// In fr, this message translates to:
  /// **'Combats menés'**
  String get statCombatsLed;

  /// No description provided for @statVictories.
  ///
  /// In fr, this message translates to:
  /// **'Victoires'**
  String get statVictories;

  /// No description provided for @statPrayerDays.
  ///
  /// In fr, this message translates to:
  /// **'Jours de prière'**
  String get statPrayerDays;

  /// No description provided for @statFavorites.
  ///
  /// In fr, this message translates to:
  /// **'Favoris'**
  String get statFavorites;

  /// No description provided for @statNotes.
  ///
  /// In fr, this message translates to:
  /// **'Notes'**
  String get statNotes;

  /// No description provided for @spiritualJourney.
  ///
  /// In fr, this message translates to:
  /// **'Mon parcours spirituel'**
  String get spiritualJourney;

  /// No description provided for @spiritualJourneyBody.
  ///
  /// In fr, this message translates to:
  /// **'Voir mes combats, mes victoires et mon journal'**
  String get spiritualJourneyBody;

  /// No description provided for @settingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get settingsTitle;

  /// No description provided for @myAccount.
  ///
  /// In fr, this message translates to:
  /// **'Mon compte'**
  String get myAccount;

  /// No description provided for @myVerses.
  ///
  /// In fr, this message translates to:
  /// **'Mes versets'**
  String get myVerses;

  /// No description provided for @aboutJericho.
  ///
  /// In fr, this message translates to:
  /// **'À propos de Jéricho'**
  String get aboutJericho;

  /// No description provided for @aboutBody.
  ///
  /// In fr, this message translates to:
  /// **'Version {version}, licences'**
  String aboutBody(String version);

  /// No description provided for @aboutLegalese.
  ///
  /// In fr, this message translates to:
  /// **'La Parole pour faire tomber les murailles.'**
  String get aboutLegalese;

  /// No description provided for @forgotPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ?'**
  String get forgotPassword;

  /// No description provided for @forgotTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié'**
  String get forgotTitle;

  /// No description provided for @forgotBody.
  ///
  /// In fr, this message translates to:
  /// **'Indique l\'adresse e-mail de ton compte : nous t\'envoyons un code pour choisir un nouveau mot de passe.'**
  String get forgotBody;

  /// No description provided for @sendCode.
  ///
  /// In fr, this message translates to:
  /// **'Recevoir un code'**
  String get sendCode;

  /// No description provided for @resetTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mot de passe'**
  String get resetTitle;

  /// No description provided for @resetBody.
  ///
  /// In fr, this message translates to:
  /// **'Saisis le code à 6 chiffres envoyé à {email}, puis choisis ton nouveau mot de passe.'**
  String resetBody(String email);

  /// No description provided for @resetCode.
  ///
  /// In fr, this message translates to:
  /// **'Code reçu par e-mail'**
  String get resetCode;

  /// No description provided for @codeInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Le code fait 6 chiffres'**
  String get codeInvalid;

  /// No description provided for @newPassword.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mot de passe'**
  String get newPassword;

  /// No description provided for @savePasswordLogin.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer et me connecter'**
  String get savePasswordLogin;

  /// No description provided for @resendCode.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer le code'**
  String get resendCode;

  /// No description provided for @codeSent.
  ///
  /// In fr, this message translates to:
  /// **'Code envoyé. Pense à regarder dans les courriers indésirables.'**
  String get codeSent;

  /// No description provided for @changeEmail.
  ///
  /// In fr, this message translates to:
  /// **'Changer d\'adresse'**
  String get changeEmail;

  /// No description provided for @deleteAccount.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer mon compte'**
  String get deleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer ton compte ?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In fr, this message translates to:
  /// **'Ton compte, tes combats, tes méditations et ton journal seront effacés définitivement. Tes favoris et tes notes restent sur ce téléphone. Saisis ton mot de passe pour confirmer.'**
  String get deleteAccountBody;

  /// No description provided for @deleteForever.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer définitivement'**
  String get deleteForever;

  /// No description provided for @accountDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Ton compte a été supprimé.'**
  String get accountDeleted;

  /// No description provided for @undo.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get undo;

  /// No description provided for @favoritesEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun favori pour l\'instant. Dans la Bible, touche un verset puis l\'étoile pour le garder ici.'**
  String get favoritesEmpty;

  /// No description provided for @notesEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune note pour l\'instant. Dans la Bible, touche un verset puis « Note » pour écrire ce qu\'il te dit.'**
  String get notesEmpty;

  /// No description provided for @removeFavorite.
  ///
  /// In fr, this message translates to:
  /// **'Retirer des favoris'**
  String get removeFavorite;

  /// No description provided for @deleteNote.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer la note'**
  String get deleteNote;

  /// No description provided for @noteDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Note supprimée'**
  String get noteDeleted;

  /// No description provided for @changeFirstName.
  ///
  /// In fr, this message translates to:
  /// **'Changer mon prénom'**
  String get changeFirstName;

  /// No description provided for @changePassword.
  ///
  /// In fr, this message translates to:
  /// **'Changer mon mot de passe'**
  String get changePassword;

  /// No description provided for @currentPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe actuel'**
  String get currentPassword;

  /// No description provided for @firstNameSaved.
  ///
  /// In fr, this message translates to:
  /// **'Prénom enregistré'**
  String get firstNameSaved;

  /// No description provided for @passwordChanged.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe modifié'**
  String get passwordChanged;

  /// No description provided for @readAloud.
  ///
  /// In fr, this message translates to:
  /// **'Lire à voix haute'**
  String get readAloud;

  /// No description provided for @stopReading.
  ///
  /// In fr, this message translates to:
  /// **'Arrêter la lecture'**
  String get stopReading;

  /// No description provided for @readingVerse.
  ///
  /// In fr, this message translates to:
  /// **'Verset {verse}'**
  String readingVerse(int verse);

  /// No description provided for @noTtsVoice.
  ///
  /// In fr, this message translates to:
  /// **'Aucune voix n\'est installée pour cette langue. Ajoute-la dans les réglages Android, rubrique « Synthèse vocale ».'**
  String get noTtsVoice;

  /// No description provided for @ambience.
  ///
  /// In fr, this message translates to:
  /// **'Ambiance musicale'**
  String get ambience;

  /// No description provided for @ambienceHint.
  ///
  /// In fr, this message translates to:
  /// **'Une musique douce, jouée en boucle sous ta lecture ou ta prière.'**
  String get ambienceHint;

  /// No description provided for @ambienceDawn.
  ///
  /// In fr, this message translates to:
  /// **'Aube'**
  String get ambienceDawn;

  /// No description provided for @ambienceDawnBody.
  ///
  /// In fr, this message translates to:
  /// **'Nappes lumineuses et apaisées'**
  String get ambienceDawnBody;

  /// No description provided for @ambienceOrgan.
  ///
  /// In fr, this message translates to:
  /// **'Orgue'**
  String get ambienceOrgan;

  /// No description provided for @ambienceOrganBody.
  ///
  /// In fr, this message translates to:
  /// **'Accords d\'orgue, lents et recueillis'**
  String get ambienceOrganBody;

  /// No description provided for @ambienceBreeze.
  ///
  /// In fr, this message translates to:
  /// **'Brise'**
  String get ambienceBreeze;

  /// No description provided for @ambienceBreezeBody.
  ///
  /// In fr, this message translates to:
  /// **'Souffle du vent et carillons lointains'**
  String get ambienceBreezeBody;

  /// No description provided for @ambiencePlay.
  ///
  /// In fr, this message translates to:
  /// **'Jouer la musique'**
  String get ambiencePlay;

  /// No description provided for @volume.
  ///
  /// In fr, this message translates to:
  /// **'Volume'**
  String get volume;

  /// No description provided for @offlineTitle.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne'**
  String get offlineTitle;

  /// No description provided for @offlineHint.
  ///
  /// In fr, this message translates to:
  /// **'Le jour en cours de tes combats est préparé à l\'avance : tu peux le lire, prier et cocher tes étapes sans réseau. Elles seront envoyées au retour de la connexion.'**
  String get offlineHint;

  /// No description provided for @offlineDownloadTitle.
  ///
  /// In fr, this message translates to:
  /// **'Télécharger la prière lue à l\'avance'**
  String get offlineDownloadTitle;

  /// No description provided for @offlineWifi.
  ///
  /// In fr, this message translates to:
  /// **'En Wi-Fi seulement'**
  String get offlineWifi;

  /// No description provided for @offlineAlways.
  ///
  /// In fr, this message translates to:
  /// **'En Wi-Fi et données mobiles'**
  String get offlineAlways;

  /// No description provided for @offlineNever.
  ///
  /// In fr, this message translates to:
  /// **'Jamais'**
  String get offlineNever;

  /// No description provided for @offlineStorage.
  ///
  /// In fr, this message translates to:
  /// **'Prières enregistrées : {size}'**
  String offlineStorage(String size);

  /// No description provided for @offlineClear.
  ///
  /// In fr, this message translates to:
  /// **'Libérer l\'espace'**
  String get offlineClear;

  /// No description provided for @offlineCleared.
  ///
  /// In fr, this message translates to:
  /// **'Espace libéré'**
  String get offlineCleared;

  /// No description provided for @stepSavedOffline.
  ///
  /// In fr, this message translates to:
  /// **'Enregistré sur le téléphone : ce sera envoyé au retour du réseau.'**
  String get stepSavedOffline;

  /// No description provided for @continueWithGoogle.
  ///
  /// In fr, this message translates to:
  /// **'Continuer avec Google'**
  String get continueWithGoogle;

  /// No description provided for @orWithEmail.
  ///
  /// In fr, this message translates to:
  /// **'ou avec ton e-mail'**
  String get orWithEmail;

  /// No description provided for @googleUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'La connexion Google n\'est pas encore disponible. Utilise ton e-mail pour l\'instant.'**
  String get googleUnavailable;

  /// No description provided for @choosePassword.
  ///
  /// In fr, this message translates to:
  /// **'Choisir un mot de passe'**
  String get choosePassword;

  /// No description provided for @confirmWithEmail.
  ///
  /// In fr, this message translates to:
  /// **'Retape ton adresse e-mail'**
  String get confirmWithEmail;

  /// No description provided for @deleteAccountBodyGoogle.
  ///
  /// In fr, this message translates to:
  /// **'Ton compte, tes combats, tes méditations et ton journal seront effacés définitivement. Tes favoris et tes notes restent sur ce téléphone. Retape ton adresse e-mail pour confirmer.'**
  String get deleteAccountBodyGoogle;

  /// No description provided for @readerAppearance.
  ///
  /// In fr, this message translates to:
  /// **'Affichage de la lecture'**
  String get readerAppearance;

  /// No description provided for @readerTheme.
  ///
  /// In fr, this message translates to:
  /// **'Thème'**
  String get readerTheme;

  /// No description provided for @themeNight.
  ///
  /// In fr, this message translates to:
  /// **'Nuit'**
  String get themeNight;

  /// No description provided for @themeSepia.
  ///
  /// In fr, this message translates to:
  /// **'Sépia'**
  String get themeSepia;

  /// No description provided for @themeDay.
  ///
  /// In fr, this message translates to:
  /// **'Jour'**
  String get themeDay;

  /// No description provided for @readerFont.
  ///
  /// In fr, this message translates to:
  /// **'Police'**
  String get readerFont;

  /// No description provided for @fontClassic.
  ///
  /// In fr, this message translates to:
  /// **'Classique'**
  String get fontClassic;

  /// No description provided for @fontModern.
  ///
  /// In fr, this message translates to:
  /// **'Moderne'**
  String get fontModern;

  /// No description provided for @lineSpacing.
  ///
  /// In fr, this message translates to:
  /// **'Interligne'**
  String get lineSpacing;

  /// No description provided for @spacingCompact.
  ///
  /// In fr, this message translates to:
  /// **'Serré'**
  String get spacingCompact;

  /// No description provided for @spacingNormal.
  ///
  /// In fr, this message translates to:
  /// **'Normal'**
  String get spacingNormal;

  /// No description provided for @spacingAiry.
  ///
  /// In fr, this message translates to:
  /// **'Aéré'**
  String get spacingAiry;

  /// No description provided for @previewVerse.
  ///
  /// In fr, this message translates to:
  /// **'Au commencement, Dieu créa les cieux et la terre.'**
  String get previewVerse;

  /// No description provided for @readerAppearanceBody.
  ///
  /// In fr, this message translates to:
  /// **'Thème, police et taille du texte biblique'**
  String get readerAppearanceBody;

  /// No description provided for @chapterRead.
  ///
  /// In fr, this message translates to:
  /// **'Lu'**
  String get chapterRead;

  /// No description provided for @markChapterRead.
  ///
  /// In fr, this message translates to:
  /// **'Marquer comme lu'**
  String get markChapterRead;

  /// No description provided for @bookRead.
  ///
  /// In fr, this message translates to:
  /// **'Lu en entier'**
  String get bookRead;

  /// No description provided for @chaptersReadOf.
  ///
  /// In fr, this message translates to:
  /// **'{read} chapitres lus sur {total}'**
  String chaptersReadOf(int read, int total);

  /// No description provided for @chapterReadLabel.
  ///
  /// In fr, this message translates to:
  /// **'Chapitre {chapter}, lu'**
  String chapterReadLabel(int chapter);

  /// No description provided for @validate.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get validate;

  /// No description provided for @parentPinWrong.
  ///
  /// In fr, this message translates to:
  /// **'Ce n\'est pas le bon code.'**
  String get parentPinWrong;

  /// No description provided for @parentPinMismatch.
  ///
  /// In fr, this message translates to:
  /// **'Les deux codes ne sont pas pareils. Recommence.'**
  String get parentPinMismatch;

  /// No description provided for @kidsModeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mode enfant'**
  String get kidsModeTitle;

  /// No description provided for @kidsModeBody.
  ///
  /// In fr, this message translates to:
  /// **'Histoires, jeu du verset et étoiles, avec un code parent'**
  String get kidsModeBody;

  /// No description provided for @kidsModeLeave.
  ///
  /// In fr, this message translates to:
  /// **'Quitter le mode enfant'**
  String get kidsModeLeave;

  /// No description provided for @kidsModeLeaveBody.
  ///
  /// In fr, this message translates to:
  /// **'Le code parent est demandé'**
  String get kidsModeLeaveBody;

  /// No description provided for @kidsModeOff.
  ///
  /// In fr, this message translates to:
  /// **'Le mode enfant est désactivé.'**
  String get kidsModeOff;

  /// No description provided for @parentPinTitle.
  ///
  /// In fr, this message translates to:
  /// **'Code parent'**
  String get parentPinTitle;

  /// No description provided for @parentPinBody.
  ///
  /// In fr, this message translates to:
  /// **'Entre le code parent à 4 chiffres pour continuer.'**
  String get parentPinBody;

  /// No description provided for @kidsModeIntro.
  ///
  /// In fr, this message translates to:
  /// **'L\'onglet Aujourd\'hui devient l\'espace des enfants : des histoires de la Bible lues à voix haute, un jeu pour apprendre les versets et des étoiles à gagner. Le compte est protégé par un code parent.\n\nChoisis un code à 4 chiffres.'**
  String get kidsModeIntro;

  /// No description provided for @parentPinConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Entre le même code encore une fois.'**
  String get parentPinConfirm;

  /// No description provided for @parentPinNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau code'**
  String get parentPinNew;

  /// No description provided for @parentPinLabel.
  ///
  /// In fr, this message translates to:
  /// **'Code'**
  String get parentPinLabel;

  /// No description provided for @parentPinForgot.
  ///
  /// In fr, this message translates to:
  /// **'Code oublié ? Dans les réglages Android, Applications › Jéricho › Stockage, « Vider les données » remet l\'application à zéro. Ce qui est sur ton compte revient quand tu te reconnectes.'**
  String get parentPinForgot;

  /// No description provided for @kidsHello.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour !'**
  String get kidsHello;

  /// No description provided for @kidsHelloName.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour {name} !'**
  String kidsHelloName(String name);

  /// No description provided for @kidsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Viens découvrir une histoire de la Bible'**
  String get kidsSubtitle;

  /// No description provided for @kidsAllStories.
  ///
  /// In fr, this message translates to:
  /// **'Toutes les histoires'**
  String get kidsAllStories;

  /// No description provided for @kidsStoriesHeard.
  ///
  /// In fr, this message translates to:
  /// **'{heard} sur {total} écoutées'**
  String kidsStoriesHeard(int heard, int total);

  /// No description provided for @kidsStarsCount.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =0{Aucune étoile} =1{1 étoile} other{{n} étoiles}}'**
  String kidsStarsCount(int n);

  /// No description provided for @kidsStarsWon.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{Tu gagnes 1 étoile !} other{Tu gagnes {n} étoiles !}}'**
  String kidsStarsWon(int n);

  /// No description provided for @kidsStoryOfTheDay.
  ///
  /// In fr, this message translates to:
  /// **'L\'histoire du jour'**
  String get kidsStoryOfTheDay;

  /// No description provided for @kidsListenStory.
  ///
  /// In fr, this message translates to:
  /// **'Écouter l\'histoire'**
  String get kidsListenStory;

  /// No description provided for @kidsStop.
  ///
  /// In fr, this message translates to:
  /// **'Arrêter'**
  String get kidsStop;

  /// No description provided for @kidsVerseGame.
  ///
  /// In fr, this message translates to:
  /// **'Le jeu du verset'**
  String get kidsVerseGame;

  /// No description provided for @kidsStreak.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{1 jour avec Dieu} other{{n} jours d\'affilée avec Dieu}}'**
  String kidsStreak(int n);

  /// No description provided for @kidsStreakStart.
  ///
  /// In fr, this message translates to:
  /// **'Commence ta série aujourd\'hui'**
  String get kidsStreakStart;

  /// No description provided for @kidsSeeBadges.
  ///
  /// In fr, this message translates to:
  /// **'Voir mes étoiles et mes badges'**
  String get kidsSeeBadges;

  /// No description provided for @kidsThink.
  ///
  /// In fr, this message translates to:
  /// **'Réfléchis'**
  String get kidsThink;

  /// No description provided for @kidsLetsPray.
  ///
  /// In fr, this message translates to:
  /// **'Prions ensemble'**
  String get kidsLetsPray;

  /// No description provided for @kidsIPrayed.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai prié'**
  String get kidsIPrayed;

  /// No description provided for @kidsVerseToRemember.
  ///
  /// In fr, this message translates to:
  /// **'Le verset à retenir'**
  String get kidsVerseToRemember;

  /// No description provided for @kidsPlayWithVerse.
  ///
  /// In fr, this message translates to:
  /// **'Jouer avec ce verset'**
  String get kidsPlayWithVerse;

  /// No description provided for @kidsReadInBible.
  ///
  /// In fr, this message translates to:
  /// **'Lire dans la Bible'**
  String get kidsReadInBible;

  /// No description provided for @kidsIReadIt.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai fini !'**
  String get kidsIReadIt;

  /// No description provided for @kidsStoryDone.
  ///
  /// In fr, this message translates to:
  /// **'Histoire finie'**
  String get kidsStoryDone;

  /// No description provided for @kidsOrderTitle.
  ///
  /// In fr, this message translates to:
  /// **'Remets les mots dans l\'ordre'**
  String get kidsOrderTitle;

  /// No description provided for @kidsOrderHint.
  ///
  /// In fr, this message translates to:
  /// **'Touche les mots dans l\'ordre du verset.'**
  String get kidsOrderHint;

  /// No description provided for @kidsMissingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Quel mot manque ?'**
  String get kidsMissingTitle;

  /// No description provided for @kidsTryAgain.
  ///
  /// In fr, this message translates to:
  /// **'Essaie encore !'**
  String get kidsTryAgain;

  /// No description provided for @kidsBravo.
  ///
  /// In fr, this message translates to:
  /// **'Bravo !'**
  String get kidsBravo;

  /// No description provided for @kidsAlreadyToday.
  ///
  /// In fr, this message translates to:
  /// **'Tu as déjà gagné tes étoiles pour ce verset aujourd\'hui.'**
  String get kidsAlreadyToday;

  /// No description provided for @kidsFinish.
  ///
  /// In fr, this message translates to:
  /// **'Terminer'**
  String get kidsFinish;

  /// No description provided for @kidsPlayAgain.
  ///
  /// In fr, this message translates to:
  /// **'Rejouer'**
  String get kidsPlayAgain;

  /// No description provided for @kidsBadgesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes étoiles'**
  String get kidsBadgesTitle;

  /// No description provided for @kidsStarsLabel.
  ///
  /// In fr, this message translates to:
  /// **'étoiles'**
  String get kidsStarsLabel;

  /// No description provided for @kidsDaysInARow.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{jour d\'affilée} other{jours d\'affilée}}'**
  String kidsDaysInARow(int n);

  /// No description provided for @kidsStoriesLabel.
  ///
  /// In fr, this message translates to:
  /// **'histoires'**
  String get kidsStoriesLabel;

  /// No description provided for @kidsVersesLabel.
  ///
  /// In fr, this message translates to:
  /// **'versets appris'**
  String get kidsVersesLabel;

  /// No description provided for @kidsBadgesCount.
  ///
  /// In fr, this message translates to:
  /// **'Badges : {earned} sur {total}'**
  String kidsBadgesCount(int earned, int total);

  /// No description provided for @kidsBadgeEarned.
  ///
  /// In fr, this message translates to:
  /// **'Gagné'**
  String get kidsBadgeEarned;

  /// No description provided for @kidsBadgeLocked.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore gagné'**
  String get kidsBadgeLocked;

  /// No description provided for @kidsHowToEarn.
  ///
  /// In fr, this message translates to:
  /// **'Écouter une histoire : 3 étoiles. Prier : 2 étoiles. Apprendre un nouveau verset : 5 étoiles, puis 1 étoile quand tu rejoues. Chaque action rapporte une fois par jour.'**
  String get kidsHowToEarn;

  /// No description provided for @badgeFirstStory.
  ///
  /// In fr, this message translates to:
  /// **'Petit lecteur'**
  String get badgeFirstStory;

  /// No description provided for @badgeFirstStoryBody.
  ///
  /// In fr, this message translates to:
  /// **'Écouter une première histoire'**
  String get badgeFirstStoryBody;

  /// No description provided for @badgeFiveStories.
  ///
  /// In fr, this message translates to:
  /// **'Grand lecteur'**
  String get badgeFiveStories;

  /// No description provided for @badgeFiveStoriesBody.
  ///
  /// In fr, this message translates to:
  /// **'Écouter 5 histoires différentes'**
  String get badgeFiveStoriesBody;

  /// No description provided for @badgeAllStories.
  ///
  /// In fr, this message translates to:
  /// **'Ami de la Bible'**
  String get badgeAllStories;

  /// No description provided for @badgeAllStoriesBody.
  ///
  /// In fr, this message translates to:
  /// **'Écouter toutes les histoires'**
  String get badgeAllStoriesBody;

  /// No description provided for @badgeFirstVerse.
  ///
  /// In fr, this message translates to:
  /// **'Mémoire d\'or'**
  String get badgeFirstVerse;

  /// No description provided for @badgeFirstVerseBody.
  ///
  /// In fr, this message translates to:
  /// **'Apprendre un premier verset'**
  String get badgeFirstVerseBody;

  /// No description provided for @badgeFiveVerses.
  ///
  /// In fr, this message translates to:
  /// **'Trésor caché'**
  String get badgeFiveVerses;

  /// No description provided for @badgeFiveVersesBody.
  ///
  /// In fr, this message translates to:
  /// **'Apprendre 5 versets'**
  String get badgeFiveVersesBody;

  /// No description provided for @badgeStars50.
  ///
  /// In fr, this message translates to:
  /// **'50 étoiles'**
  String get badgeStars50;

  /// No description provided for @badgeStars50Body.
  ///
  /// In fr, this message translates to:
  /// **'Gagner 50 étoiles'**
  String get badgeStars50Body;

  /// No description provided for @badgeStars100.
  ///
  /// In fr, this message translates to:
  /// **'100 étoiles'**
  String get badgeStars100;

  /// No description provided for @badgeStars100Body.
  ///
  /// In fr, this message translates to:
  /// **'Gagner 100 étoiles'**
  String get badgeStars100Body;

  /// No description provided for @badgeStreak3.
  ///
  /// In fr, this message translates to:
  /// **'Fidèle'**
  String get badgeStreak3;

  /// No description provided for @badgeStreak3Body.
  ///
  /// In fr, this message translates to:
  /// **'3 jours d\'affilée'**
  String get badgeStreak3Body;

  /// No description provided for @badgeStreak7.
  ///
  /// In fr, this message translates to:
  /// **'Toute une semaine'**
  String get badgeStreak7;

  /// No description provided for @badgeStreak7Body.
  ///
  /// In fr, this message translates to:
  /// **'7 jours d\'affilée'**
  String get badgeStreak7Body;

  /// No description provided for @badgePrayer7.
  ///
  /// In fr, this message translates to:
  /// **'Cœur qui prie'**
  String get badgePrayer7;

  /// No description provided for @badgePrayer7Body.
  ///
  /// In fr, this message translates to:
  /// **'Prier 7 jours'**
  String get badgePrayer7Body;

  /// No description provided for @kidsNotThisOne.
  ///
  /// In fr, this message translates to:
  /// **'Pas celui-là ! Cherche le mot qui vient ensuite.'**
  String get kidsNotThisOne;

  /// No description provided for @parentPinWait.
  ///
  /// In fr, this message translates to:
  /// **'Trop d\'essais. Réessaie dans {seconds} s.'**
  String parentPinWait(int seconds);

  /// No description provided for @close.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get close;

  /// No description provided for @devotionsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes rendez-vous avec Dieu'**
  String get devotionsTitle;

  /// No description provided for @devotionsShort.
  ///
  /// In fr, this message translates to:
  /// **'Mes rendez-vous'**
  String get devotionsShort;

  /// No description provided for @devotionsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Commence ta journée dans sa présence, et termine-la dans sa paix : louange, Parole et prière, guidées pas à pas.'**
  String get devotionsSubtitle;

  /// No description provided for @devotionMorning.
  ///
  /// In fr, this message translates to:
  /// **'Mon rendez-vous du matin'**
  String get devotionMorning;

  /// No description provided for @devotionEvening.
  ///
  /// In fr, this message translates to:
  /// **'Mon rendez-vous du soir'**
  String get devotionEvening;

  /// No description provided for @devotionMorningBody.
  ///
  /// In fr, this message translates to:
  /// **'Louange, adoration, la Parole et la prière pour confier ta journée à Dieu.'**
  String get devotionMorningBody;

  /// No description provided for @devotionEveningBody.
  ///
  /// In fr, this message translates to:
  /// **'Dépose tes fardeaux, remercie Dieu et endors-toi dans sa paix.'**
  String get devotionEveningBody;

  /// No description provided for @devotionStart.
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get devotionStart;

  /// No description provided for @devotionAgain.
  ///
  /// In fr, this message translates to:
  /// **'Refaire'**
  String get devotionAgain;

  /// No description provided for @devotionFinish.
  ///
  /// In fr, this message translates to:
  /// **'Terminer'**
  String get devotionFinish;

  /// No description provided for @devotionLength.
  ///
  /// In fr, this message translates to:
  /// **'Durée'**
  String get devotionLength;

  /// No description provided for @devotionShort.
  ///
  /// In fr, this message translates to:
  /// **'Court'**
  String get devotionShort;

  /// No description provided for @devotionFull.
  ///
  /// In fr, this message translates to:
  /// **'Complet'**
  String get devotionFull;

  /// No description provided for @minutesAbout.
  ///
  /// In fr, this message translates to:
  /// **'~{n} min'**
  String minutesAbout(int n);

  /// No description provided for @minutesShort.
  ///
  /// In fr, this message translates to:
  /// **'{n} min'**
  String minutesShort(int n);

  /// No description provided for @devotionLoadError.
  ///
  /// In fr, this message translates to:
  /// **'Le rendez-vous n\'a pas pu être chargé. Vérifie ta connexion : une fois préparé, il marche hors ligne.'**
  String get devotionLoadError;

  /// No description provided for @devotionPreparing.
  ///
  /// In fr, this message translates to:
  /// **'La voix se prépare… La première fois de la journée, cela peut prendre une minute.'**
  String get devotionPreparing;

  /// No description provided for @devotionNoVoice.
  ///
  /// In fr, this message translates to:
  /// **'La voix n\'est pas disponible : lis le texte à ton rythme, puis continue.'**
  String get devotionNoVoice;

  /// No description provided for @devotionCalendarTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes rendez-vous'**
  String get devotionCalendarTitle;

  /// No description provided for @devotionCalendarCount.
  ///
  /// In fr, this message translates to:
  /// **'{n} rendez-vous ces {weeks} dernières semaines'**
  String devotionCalendarCount(int n, int weeks);

  /// No description provided for @morning.
  ///
  /// In fr, this message translates to:
  /// **'Matin'**
  String get morning;

  /// No description provided for @evening.
  ///
  /// In fr, this message translates to:
  /// **'Soir'**
  String get evening;

  /// No description provided for @morningDoneBody.
  ///
  /// In fr, this message translates to:
  /// **'Ta journée est confiée à Dieu. Avance dans sa paix.'**
  String get morningDoneBody;

  /// No description provided for @eveningDoneBody.
  ///
  /// In fr, this message translates to:
  /// **'Tout est remis entre ses mains. Repose-toi en paix.'**
  String get eveningDoneBody;

  /// No description provided for @stepPraise.
  ///
  /// In fr, this message translates to:
  /// **'Louange'**
  String get stepPraise;

  /// No description provided for @stepAdoration.
  ///
  /// In fr, this message translates to:
  /// **'Adoration'**
  String get stepAdoration;

  /// No description provided for @stepGratitude.
  ///
  /// In fr, this message translates to:
  /// **'Reconnaissance'**
  String get stepGratitude;

  /// No description provided for @stepExamen.
  ///
  /// In fr, this message translates to:
  /// **'Examen de conscience'**
  String get stepExamen;

  /// No description provided for @stepWord.
  ///
  /// In fr, this message translates to:
  /// **'La Parole'**
  String get stepWord;

  /// No description provided for @stepMorningPrayer.
  ///
  /// In fr, this message translates to:
  /// **'Prière du matin'**
  String get stepMorningPrayer;

  /// No description provided for @stepEveningPrayer.
  ///
  /// In fr, this message translates to:
  /// **'Prière du soir'**
  String get stepEveningPrayer;

  /// No description provided for @stepDeclaration.
  ///
  /// In fr, this message translates to:
  /// **'Déclaration'**
  String get stepDeclaration;

  /// No description provided for @stepBlessing.
  ///
  /// In fr, this message translates to:
  /// **'Bénédiction'**
  String get stepBlessing;

  /// No description provided for @stepRest.
  ///
  /// In fr, this message translates to:
  /// **'Silence et repos'**
  String get stepRest;

  /// No description provided for @praiseIntro.
  ///
  /// In fr, this message translates to:
  /// **'Entre dans sa présence par la louange. Chante, lis ou écoute simplement.'**
  String get praiseIntro;

  /// No description provided for @eveningAdorationIntro.
  ///
  /// In fr, this message translates to:
  /// **'Laisse la journée derrière toi. Adore le Seigneur en silence ou avec ce chant.'**
  String get eveningAdorationIntro;

  /// No description provided for @hintAdoration.
  ///
  /// In fr, this message translates to:
  /// **'Reste dans sa présence. Adore-le avec tes propres mots.'**
  String get hintAdoration;

  /// No description provided for @hintGratitude.
  ///
  /// In fr, this message translates to:
  /// **'Remercie Dieu pour trois choses de ta journée.'**
  String get hintGratitude;

  /// No description provided for @hintExamen.
  ///
  /// In fr, this message translates to:
  /// **'Prends le temps de répondre dans ton cœur. Dieu t\'écoute avec amour.'**
  String get hintExamen;

  /// No description provided for @hintSilence.
  ///
  /// In fr, this message translates to:
  /// **'Un moment de silence avec Dieu.'**
  String get hintSilence;

  /// No description provided for @restBody.
  ///
  /// In fr, this message translates to:
  /// **'Laisse la musique t\'accompagner. Respire lentement, et repose-toi en Dieu.'**
  String get restBody;

  /// No description provided for @nextStep.
  ///
  /// In fr, this message translates to:
  /// **'Étape suivante'**
  String get nextStep;

  /// No description provided for @previousStep.
  ///
  /// In fr, this message translates to:
  /// **'Étape précédente'**
  String get previousStep;

  /// No description provided for @nextStepIn.
  ///
  /// In fr, this message translates to:
  /// **'Étape suivante dans {m}:{s}'**
  String nextStepIn(int m, String s);

  /// No description provided for @musicVolume.
  ///
  /// In fr, this message translates to:
  /// **'Volume de la musique'**
  String get musicVolume;

  /// No description provided for @sleepTimer.
  ///
  /// In fr, this message translates to:
  /// **'Minuterie sommeil'**
  String get sleepTimer;

  /// No description provided for @sleepTimerOff.
  ///
  /// In fr, this message translates to:
  /// **'Désactivée'**
  String get sleepTimerOff;

  /// No description provided for @sleepTimerAt.
  ///
  /// In fr, this message translates to:
  /// **'La musique s\'arrêtera à {time}'**
  String sleepTimerAt(String time);

  /// No description provided for @singAlong.
  ///
  /// In fr, this message translates to:
  /// **'Chante avec la musique, ou lis les paroles dans ton cœur.'**
  String get singAlong;

  /// No description provided for @readOrPray.
  ///
  /// In fr, this message translates to:
  /// **'Lis-le à voix haute ou prie-le dans ton cœur.'**
  String get readOrPray;

  /// No description provided for @refrainLabel.
  ///
  /// In fr, this message translates to:
  /// **'Refrain'**
  String get refrainLabel;

  /// No description provided for @psalmLabel.
  ///
  /// In fr, this message translates to:
  /// **'Psaume'**
  String get psalmLabel;

  /// No description provided for @worshipTitle.
  ///
  /// In fr, this message translates to:
  /// **'Louange & Adoration'**
  String get worshipTitle;

  /// No description provided for @worshipSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Instrumentaux, cantiques et psaumes pour adorer Dieu'**
  String get worshipSubtitle;

  /// No description provided for @worshipIntro.
  ///
  /// In fr, this message translates to:
  /// **'Des musiques composées pour Jéricho et des chants à chanter ou prier, pour entrer dans la présence de Dieu.'**
  String get worshipIntro;

  /// No description provided for @worshipInstrumentals.
  ///
  /// In fr, this message translates to:
  /// **'Instrumentaux'**
  String get worshipInstrumentals;

  /// No description provided for @worshipEvening.
  ///
  /// In fr, this message translates to:
  /// **'Pour le soir'**
  String get worshipEvening;

  /// No description provided for @trackPraise.
  ///
  /// In fr, this message translates to:
  /// **'Louange'**
  String get trackPraise;

  /// No description provided for @trackAdoration.
  ///
  /// In fr, this message translates to:
  /// **'Adoration'**
  String get trackAdoration;

  /// No description provided for @trackThanks.
  ///
  /// In fr, this message translates to:
  /// **'Reconnaissance'**
  String get trackThanks;

  /// No description provided for @trackPresence.
  ///
  /// In fr, this message translates to:
  /// **'Présence de Dieu'**
  String get trackPresence;

  /// No description provided for @playMusic.
  ///
  /// In fr, this message translates to:
  /// **'Écouter'**
  String get playMusic;

  /// No description provided for @stopMusic.
  ///
  /// In fr, this message translates to:
  /// **'Arrêter la musique'**
  String get stopMusic;

  /// No description provided for @worshipMusic.
  ///
  /// In fr, this message translates to:
  /// **'Musique de louange'**
  String get worshipMusic;

  /// No description provided for @worshipMusicBody.
  ///
  /// In fr, this message translates to:
  /// **'La musique du premier temps du rendez-vous.'**
  String get worshipMusicBody;

  /// No description provided for @worshipMusicJericho.
  ///
  /// In fr, this message translates to:
  /// **'Les instrumentaux de Jéricho'**
  String get worshipMusicJericho;

  /// No description provided for @worshipMusicFile.
  ///
  /// In fr, this message translates to:
  /// **'Mes chants du téléphone'**
  String get worshipMusicFile;

  /// No description provided for @worshipMusicLink.
  ///
  /// In fr, this message translates to:
  /// **'Un lien (YouTube, Spotify…)'**
  String get worshipMusicLink;

  /// No description provided for @myWorshipFile.
  ///
  /// In fr, this message translates to:
  /// **'Mon chant'**
  String get myWorshipFile;

  /// No description provided for @myWorshipLink.
  ///
  /// In fr, this message translates to:
  /// **'Mon lien de louange'**
  String get myWorshipLink;

  /// No description provided for @openMySong.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir mon chant'**
  String get openMySong;

  /// No description provided for @reminderMorning.
  ///
  /// In fr, this message translates to:
  /// **'Rappel du matin'**
  String get reminderMorning;

  /// No description provided for @reminderEvening.
  ///
  /// In fr, this message translates to:
  /// **'Rappel du soir'**
  String get reminderEvening;

  /// No description provided for @devotionReminderChannel.
  ///
  /// In fr, this message translates to:
  /// **'Rendez-vous avec Dieu'**
  String get devotionReminderChannel;

  /// No description provided for @devotionReminderChannelDescription.
  ///
  /// In fr, this message translates to:
  /// **'Les rappels des rendez-vous du matin et du soir'**
  String get devotionReminderChannelDescription;

  /// No description provided for @devotionReminderMorningBody.
  ///
  /// In fr, this message translates to:
  /// **'Il est temps de prendre quelques minutes avec Dieu. Viens lui confier ta journée.'**
  String get devotionReminderMorningBody;

  /// No description provided for @devotionReminderEveningBody.
  ///
  /// In fr, this message translates to:
  /// **'Avant de dormir, dépose ta journée entre ses mains.'**
  String get devotionReminderEveningBody;

  /// No description provided for @devotionLengthHint.
  ///
  /// In fr, this message translates to:
  /// **'Court : environ 7 minutes. Complet : environ 15 minutes.'**
  String get devotionLengthHint;

  /// No description provided for @worshipShort.
  ///
  /// In fr, this message translates to:
  /// **'Louange'**
  String get worshipShort;

  /// No description provided for @mySongs.
  ///
  /// In fr, this message translates to:
  /// **'Mes chants'**
  String get mySongs;

  /// No description provided for @mySongsIntro.
  ///
  /// In fr, this message translates to:
  /// **'Les chants de louange de ton téléphone, copiés dans Jéricho : ils se lisent même hors ligne, et le fichier d\'origine ne change pas.'**
  String get mySongsIntro;

  /// No description provided for @mySongsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun chant pour l\'instant. Ajoute tes chants de louange préférés depuis ton téléphone.'**
  String get mySongsEmpty;

  /// No description provided for @mySongsAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter des chants'**
  String get mySongsAdd;

  /// No description provided for @mySongsAdding.
  ///
  /// In fr, this message translates to:
  /// **'Copie des chants…'**
  String get mySongsAdding;

  /// No description provided for @mySongsAdded.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Ces chants sont déjà dans ta liste} =1{1 chant ajouté} other{{count} chants ajoutés}}'**
  String mySongsAdded(int count);

  /// No description provided for @mySongsCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun chant} =1{1 chant} other{{count} chants}}'**
  String mySongsCount(int count);

  /// No description provided for @mySongsForDevotions.
  ///
  /// In fr, this message translates to:
  /// **'Pour la louange de mes rendez-vous'**
  String get mySongsForDevotions;

  /// No description provided for @mySongsForDevotionsHint.
  ///
  /// In fr, this message translates to:
  /// **'Un chant différent chaque jour, le matin et le soir.'**
  String get mySongsForDevotionsHint;

  /// No description provided for @mySongsManage.
  ///
  /// In fr, this message translates to:
  /// **'Gérer'**
  String get mySongsManage;

  /// No description provided for @mySongsPlayAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout écouter'**
  String get mySongsPlayAll;

  /// No description provided for @mySongsReorderHint.
  ///
  /// In fr, this message translates to:
  /// **'Maintiens un chant puis fais-le glisser pour changer l\'ordre.'**
  String get mySongsReorderHint;

  /// No description provided for @mySongRename.
  ///
  /// In fr, this message translates to:
  /// **'Renommer'**
  String get mySongRename;

  /// No description provided for @mySongRemove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer de la liste'**
  String get mySongRemove;

  /// No description provided for @mySongRemoveTitle.
  ///
  /// In fr, this message translates to:
  /// **'Retirer « {title} » ?'**
  String mySongRemoveTitle(String title);

  /// No description provided for @mySongRemoveBody.
  ///
  /// In fr, this message translates to:
  /// **'Le chant est retiré de Jéricho. Le fichier de ton téléphone ne change pas.'**
  String get mySongRemoveBody;

  /// No description provided for @mySongsNoneForDevotion.
  ///
  /// In fr, this message translates to:
  /// **'Ta liste de chants est vide : la musique de Jéricho t\'accompagne.'**
  String get mySongsNoneForDevotion;

  /// No description provided for @otherSong.
  ///
  /// In fr, this message translates to:
  /// **'Autre chant'**
  String get otherSong;

  /// No description provided for @nextSong.
  ///
  /// In fr, this message translates to:
  /// **'Chant suivant'**
  String get nextSong;

  /// No description provided for @supportTitle.
  ///
  /// In fr, this message translates to:
  /// **'Soutenir Jéricho'**
  String get supportTitle;

  /// No description provided for @supportSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Gratuite pour tous, portée par vos dons'**
  String get supportSubtitle;

  /// No description provided for @supportTileBody.
  ///
  /// In fr, this message translates to:
  /// **'Jéricho est gratuite : un don nous aide à continuer'**
  String get supportTileBody;

  /// No description provided for @supportBody.
  ///
  /// In fr, this message translates to:
  /// **'Jéricho est et restera gratuite, sans publicité ni abonnement. Les serveurs, la voix et le guide coûtent chaque mois : si l\'application te fait du bien, tu peux nous aider à la garder ouverte à tous par un don, du montant que tu veux.'**
  String get supportBody;

  /// No description provided for @supportCopy.
  ///
  /// In fr, this message translates to:
  /// **'Copier le numéro'**
  String get supportCopy;

  /// No description provided for @supportNumberCopied.
  ///
  /// In fr, this message translates to:
  /// **'Numéro copié'**
  String get supportNumberCopied;

  /// No description provided for @supportOpenMenu.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir {code}'**
  String supportOpenMenu(String code);

  /// No description provided for @supportHowTo.
  ///
  /// In fr, this message translates to:
  /// **'Ouvre le menu de ton opérateur, choisis « Transfert d\'argent », colle le numéro et entre le montant. Vérifie le nom du bénéficiaire avant de valider.'**
  String get supportHowTo;

  /// No description provided for @supportThanks.
  ///
  /// In fr, this message translates to:
  /// **'Merci pour ton soutien. Que le Seigneur te bénisse !'**
  String get supportThanks;
}

class _L10nDelegate extends LocalizationsDelegate<L10n> {
  const _L10nDelegate();

  @override
  Future<L10n> load(Locale locale) {
    return SynchronousFuture<L10n>(lookupL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_L10nDelegate old) => false;
}

L10n lookupL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return L10nEn();
    case 'fr':
      return L10nFr();
  }

  throw FlutterError(
    'L10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
