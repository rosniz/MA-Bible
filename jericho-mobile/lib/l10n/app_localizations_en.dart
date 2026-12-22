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
}
