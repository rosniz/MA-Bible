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
