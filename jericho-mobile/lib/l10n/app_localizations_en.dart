// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class L10nEn extends L10n {
  L10nEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Jericho';

  @override
  String get navToday => 'Today';

  @override
  String get navBible => 'Bible';

  @override
  String get navMeditate => 'Meditate';

  @override
  String get navCombats => 'Battles';

  @override
  String get navMe => 'Me';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get verseOfTheDay => 'VERSE OF THE DAY';

  @override
  String get continueReading => 'Continue reading';

  @override
  String get read => 'Read';

  @override
  String get offline => 'Offline';

  @override
  String get chooseBook => 'Choose a book';

  @override
  String get oldTestament => 'Old Testament';

  @override
  String get newTestament => 'New Testament';

  @override
  String get chapter => 'Chapter';

  @override
  String chaptersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapters',
      one: '1 chapter',
    );
    return '$_temp0';
  }

  @override
  String get previousChapter => 'Previous chapter';

  @override
  String get nextChapter => 'Next chapter';

  @override
  String get textSize => 'Text size';

  @override
  String get search => 'Search';

  @override
  String get searchHint => 'A word, a phrase…';

  @override
  String get searchEmpty => 'No verse found';

  @override
  String searchResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verses',
      one: '1 verse',
    );
    return '$_temp0';
  }

  @override
  String get meditate => 'Meditate';

  @override
  String get listen => 'Listen';

  @override
  String get note => 'Note';

  @override
  String get copy => 'Copy';

  @override
  String get share => 'Share';

  @override
  String get copied => 'Verse copied';

  @override
  String get highlightGold => 'Highlight in gold';

  @override
  String get highlightBlue => 'Highlight in blue';

  @override
  String get highlightRose => 'Highlight in pink';

  @override
  String get highlightGreen => 'Highlight in green';

  @override
  String get removeHighlight => 'Remove highlight';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get comingSoonBody =>
      'This space arrives in an upcoming development step.';

  @override
  String get meditateIntro =>
      'Meditate on the Word with AI, ask your questions and pray aloud with your eyes closed.';

  @override
  String get combatsIntro =>
      'Choose the wall to bring down and march day after day until victory.';

  @override
  String get meIntro => 'Your favorites, notes, prayer journal and settings.';

  @override
  String get loadingBible => 'Preparing the Bible…';

  @override
  String get errorGeneric => 'Something went wrong';

  @override
  String get favorite => 'Favorite';

  @override
  String get favoriteAdded => 'Added to favorites';

  @override
  String get favoriteRemoved => 'Removed from favorites';

  @override
  String get noteHint => 'What this verse tells you…';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get hasNote => 'Personal note';

  @override
  String get isFavorite => 'Favorite';

  @override
  String get welcomeTagline => 'Until the walls fall';

  @override
  String get welcomeBody =>
      'The Word, meditation and prayer to fight your spiritual battles all the way to victory.';

  @override
  String get start => 'Get started';

  @override
  String get haveAccount => 'I already have an account';

  @override
  String stepOf(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get profileTitle => 'Who are you?';

  @override
  String get profileBody =>
      'Jericho adapts its prayers, meditations and language to your life.';

  @override
  String get profileChild => 'Child';

  @override
  String get profileChildDetail => 'Simple words, stories and colors';

  @override
  String get profileYouth => 'Youth';

  @override
  String get profileYouthDetail => 'Studies, identity, relationships, future';

  @override
  String get profileAdult => 'Adult';

  @override
  String get profileAdultDetail => 'Work, home, personal battles';

  @override
  String get profileFamily => 'Family';

  @override
  String get profileFamilyDetail =>
      'Pray and read together, parents and children';

  @override
  String get profileMinistry => 'Ministry';

  @override
  String get profileMinistryDetail => 'Priest, pastor, prophet, intercessor';

  @override
  String get continueLabel => 'Continue';

  @override
  String get accountTitle => 'Create your account';

  @override
  String get accountBody =>
      'To find your battles, notes and prayers on all your devices.';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginBody => 'Sign in to pick up your journey.';

  @override
  String get firstName => 'First name';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get passwordHelp => 'At least 8 characters, not only digits';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get createAccount => 'Create my account';

  @override
  String get login => 'Sign in';

  @override
  String get noAccountYet => 'No account yet? Create one';

  @override
  String get alreadyAccount => 'Already have an account? Sign in';

  @override
  String get skipAccount => 'Continue without an account';

  @override
  String get networkError =>
      'No internet connection. Check your network and try again.';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get invalidEmail => 'Invalid email address';

  @override
  String get passwordTooShort => 'At least 8 characters';

  @override
  String greetingName(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get myProfile => 'My profile';

  @override
  String get account => 'Account';

  @override
  String get notSignedIn =>
      'You are using Jericho without an account. Your data stays on this phone.';

  @override
  String get logout => 'Sign out';

  @override
  String favoritesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count favorite verses',
      one: '1 favorite verse',
      zero: 'No favorites',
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
      zero: 'No notes',
    );
    return '$_temp0';
  }

  @override
  String get change => 'Change';
}
