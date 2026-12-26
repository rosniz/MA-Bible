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

  @override
  String get combatsSignInTitle => 'An account for your battles';

  @override
  String get combatsSignInBody =>
      'Each day, a prayer is prepared for your battle and kept in your account, so you never lose your journey.';

  @override
  String get combatsEmptyTitle => 'Which wall do you want to see fall?';

  @override
  String get combatsEmptyBody =>
      'Choose a battle, walk 7, 21 or 40 days with the Word and prayer, and watch the wall fall stone by stone.';

  @override
  String get startCombat => 'Start a battle';

  @override
  String get activeCombats => 'In progress';

  @override
  String get victories => 'Victories';

  @override
  String dayOf(int day, int total) {
    return 'Day $day of $total';
  }

  @override
  String dayN(int day) {
    return 'Day $day';
  }

  @override
  String stonesFallen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stones fallen',
      one: '1 stone fallen',
      zero: 'No stone fallen yet',
    );
    return '$_temp0';
  }

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days in a row',
      one: '1 day in a row',
    );
    return '$_temp0';
  }

  @override
  String get prayToday => 'Pray today';

  @override
  String get todayDone => 'Today is done';

  @override
  String get myCombat => 'My current battle';

  @override
  String get newCombatTitle => 'New battle';

  @override
  String get newCombatCategory => 'What is your battle?';

  @override
  String get newCombatDetails => 'Say it in your own words';

  @override
  String get combatTitleLabel => 'Battle title';

  @override
  String get combatTitleHint => 'E.g. Break the cycle of failure in my family';

  @override
  String get combatIntentionLabel => 'The situation (optional)';

  @override
  String get combatIntentionHint =>
      'Describe what you are going through. It is only used to prepare your prayers.';

  @override
  String get newCombatDuration => 'How many days?';

  @override
  String durationDays(int count) {
    return '$count days';
  }

  @override
  String get duration7Detail => 'Seven laps, as around Jericho';

  @override
  String get duration21Detail => 'Persevere like Daniel';

  @override
  String get duration40Detail => 'A season of consecration';

  @override
  String get launchCombat => 'Start the battle';

  @override
  String get catAltars => 'Tearing down altars';

  @override
  String get catBlockages => 'Breaking through blockages';

  @override
  String get catGenerational => 'Breaking generational bonds';

  @override
  String get catDeliverance => 'Deliverance';

  @override
  String get catHealing => 'Healing';

  @override
  String get catProvision => 'Provision and finances';

  @override
  String get catFamily => 'Home and family';

  @override
  String get catAddiction => 'Freedom from addiction';

  @override
  String get catDirection => 'Guidance and calling';

  @override
  String get catOther => 'Another battle';

  @override
  String get stepVerse => 'Read the Word';

  @override
  String get stepMeditation => 'Meditate';

  @override
  String get stepPrayer => 'Pray';

  @override
  String get stepAction => 'Act';

  @override
  String get meditation => 'Meditation';

  @override
  String get prayer => 'Prayer';

  @override
  String get prayerPraise => 'Praise';

  @override
  String get prayerRepentance => 'Repentance';

  @override
  String get prayerProclamation => 'Proclamation';

  @override
  String get prayerWarfare => 'Warfare';

  @override
  String get prayerThanksgiving => 'Thanksgiving';

  @override
  String get declaration => 'Declare out loud';

  @override
  String get todayAction => 'Today\'s action';

  @override
  String get prayEyesClosed => 'Pray with eyes closed';

  @override
  String get done => 'Done';

  @override
  String get markDone => 'Mark as done';

  @override
  String get stoneFell => 'A stone has fallen!';

  @override
  String get preparingPrayer => 'Preparing your prayer…';

  @override
  String get fallbackNotice =>
      'The AI did not answer: here is a simple prayer. A personal one will be prepared on your next visit.';

  @override
  String get retry => 'Try again';

  @override
  String get loadError => 'Could not load. Check your connection.';

  @override
  String get offlineCopy => 'Offline: last saved version.';

  @override
  String get openInBible => 'Read in the Bible';

  @override
  String get journal => 'Journal of signs';

  @override
  String get journalEmpty =>
      'Write down signs, answers and breakthroughs here. Reading them again will strengthen your faith.';

  @override
  String get journalAdd => 'Add to journal';

  @override
  String get journalHint => 'What did you see or receive?';

  @override
  String get kindSign => 'Sign';

  @override
  String get kindProgress => 'Breakthrough';

  @override
  String get kindNote => 'Note';

  @override
  String get wallFell => 'The wall has fallen';

  @override
  String get victoryTitle => 'The wall has fallen!';

  @override
  String get victoryBody =>
      'Give glory to God. Tell what he has done: your testimony will strengthen your faith.';

  @override
  String get testimonyHint => 'My testimony…';

  @override
  String get proclaimVictory => 'Proclaim the victory';

  @override
  String victoryOn(String date) {
    return 'Victory on $date';
  }

  @override
  String get abandon => 'Give up';

  @override
  String get abandonConfirm =>
      'Give up this battle? You can start another one whenever you want.';

  @override
  String get cancel => 'Cancel';

  @override
  String get dayLocked => 'This day is coming soon';

  @override
  String get seeAll => 'See all';

  @override
  String get statDay => 'day';

  @override
  String get statStones => 'stones fallen';

  @override
  String get statStreak => 'days in a row';

  @override
  String get reminderChannel => 'Prayer reminder';

  @override
  String get reminderChannelDescription => 'The daily reminder for your battle';

  @override
  String reminderBody(int day, int total) {
    return 'Day $day of $total: a moment with the Word and prayer, and one more stone can fall.';
  }

  @override
  String get reminderTitle => 'Daily reminder';

  @override
  String get reminderOff => 'Off';

  @override
  String reminderAt(String time) {
    return 'At $time';
  }

  @override
  String get reminderDenied =>
      'Allow Jéricho notifications in Android settings.';

  @override
  String get meditateSignInTitle => 'Meditate with a guide';

  @override
  String get meditateSignInBody =>
      'Jéricho\'s guide walks with you through the Word: it listens, sheds light on a passage, asks the right questions and prays with you. An account keeps your meditations.';

  @override
  String get meditateHeroTitle => 'What is on your heart?';

  @override
  String get meditateHeroHint =>
      'A question, a situation, a verse… type or speak.';

  @override
  String get meditateVerseOfDay => 'Meditate on today\'s verse';

  @override
  String get meditateMyCombat => 'Meditate on my battle';

  @override
  String get meditateThisCombat => 'Meditate on this battle';

  @override
  String get recentMeditations => 'Recent meditations';

  @override
  String get newMeditation => 'New meditation';

  @override
  String get messageHint => 'Type or speak…';

  @override
  String get guideThinking => 'The guide is reflecting with you…';

  @override
  String get listening => 'Listening…';

  @override
  String get micUnavailable => 'Voice typing is not available on this phone.';

  @override
  String get micDenied =>
      'Allow Jéricho to use the microphone to speak instead of typing.';

  @override
  String get deleteMeditation => 'Delete meditation';

  @override
  String get deleteMeditationConfirm =>
      'Delete this meditation and its messages?';

  @override
  String get starterVerse1 => 'What does this passage say to me today?';

  @override
  String get starterVerse2 => 'How can I live it out?';

  @override
  String get starterVerse3 => 'Pray this passage with me';

  @override
  String get starterCombat1 => 'I feel discouraged in this battle';

  @override
  String get starterCombat2 => 'Which promise should I hold on to today?';

  @override
  String get starterCombat3 => 'Pray with me for this battle';

  @override
  String get starterFree1 => 'I am going through a hard time';

  @override
  String get starterFree2 => 'I need peace';

  @override
  String get starterFree3 => 'I want to grow in prayer';

  @override
  String get aiDisclaimer =>
      'The guide is an AI and can be wrong. The Bible remains the reference.';

  @override
  String get send => 'Send';

  @override
  String get partIntro => 'Stillness';

  @override
  String get partVerse => 'The Word';

  @override
  String get voiceFemale => 'Female voice';

  @override
  String get voiceMale => 'Male voice';

  @override
  String get preparingVoice => 'Preparing the voice…';

  @override
  String get preparingVoiceBody =>
      'The first time can take up to a minute. After that, the prayer stays on your phone, even offline.';

  @override
  String get closeEyes => 'Close your eyes. The voice will guide you.';

  @override
  String get amen => 'Amen';

  @override
  String get prayerDone => 'Your prayer has risen to God.';

  @override
  String get back => 'Back';

  @override
  String get showText => 'Show text';

  @override
  String get hideText => 'Hide text';

  @override
  String get voiceUnavailable => 'The voice is not available right now.';

  @override
  String get nextPart => 'Next part';

  @override
  String get rewind10 => 'Back 10 seconds';

  @override
  String get pause => 'Pause';

  @override
  String get play => 'Play';

  @override
  String get audioChannel => 'Prayer';

  @override
  String get widgetPray => 'Pray';

  @override
  String get widgetDone => '✓ Done';

  @override
  String get wallpaperTitle => 'Jéricho wallpaper';

  @override
  String get wallpaperBody => 'Verses scroll on your lock screen';

  @override
  String get wallpaperUnavailable =>
      'Your phone doesn\'t support live wallpapers.';

  @override
  String get shareSquare => 'Square';

  @override
  String get shareStory => 'Story';

  @override
  String get shareFailed => 'Sharing didn\'t work.';

  @override
  String get shareEyebrowWord => 'The Word';

  @override
  String get shareEyebrowDeclaration => 'Declaration';

  @override
  String get shareEyebrowVictory => 'Victory';

  @override
  String get shareVictory => 'Share my victory';

  @override
  String victoryShareHeadline(int days) {
    return '$days days of battle';
  }

  @override
  String get victoryShareBody => 'The wall has fallen. To God be the glory!';

  @override
  String get plansTitle => 'Reading plans';

  @override
  String get plansIntro =>
      'Move through the Word one day at a time, at your own pace.';

  @override
  String get plansActive => 'In progress';

  @override
  String get plansAll => 'All plans';

  @override
  String planSummary(int days, int chapters) {
    return '$days days · $chapters chapters';
  }

  @override
  String planProgress(int done, int total) {
    return '$done of $total days read';
  }

  @override
  String get planStart => 'Start this plan';

  @override
  String get planStop => 'Stop this plan';

  @override
  String get planStopConfirm => 'Your progress on this plan will be erased.';

  @override
  String get planToday => 'Today\'s reading';

  @override
  String get planMarkRead => 'I\'ve read it';

  @override
  String get planMarkUnread => 'Read · mark as unread';

  @override
  String get planMeditate => 'Meditate on this passage';

  @override
  String get planFinished => 'Plan completed! May the Word bear fruit in you.';

  @override
  String planDayDone(int day) {
    return 'Day $day read. Keep going tomorrow!';
  }

  @override
  String verseForCombat(String title) {
    return 'For your battle: $title';
  }

  @override
  String get languageTitle => 'Language';

  @override
  String get languageSystem => 'Phone language';

  @override
  String get guestTry => 'Try without an account';

  @override
  String get guestTryHint => '3 free messages a day, no sign-up.';

  @override
  String get guestBannerStart =>
      'Guest mode: 3 free messages today. Nothing is saved.';

  @override
  String guestBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Guest mode: $count free messages left today.',
      one: 'Guest mode: 1 free message left today.',
      zero: 'Guest mode: that was your last free message today.',
    );
    return '$_temp0';
  }

  @override
  String get guestLimitTitle => 'You\'ve used today\'s free meditations';

  @override
  String get guestLimitBody =>
      'Create a free account to keep meditating, save your meditations and start your battles. Or come back tomorrow.';

  @override
  String get searchAll => 'All';

  @override
  String get oldTestamentShort => 'OT';

  @override
  String get newTestamentShort => 'NT';

  @override
  String get todayBlessing =>
      'May the Lord strengthen your faith today and give you the victory.';

  @override
  String get readPassage => 'Read the passage';

  @override
  String get combatsHeroTitle => 'My spiritual battles';

  @override
  String get combatsHeroSubtitle =>
      'Commit to prayer with a clear goal and see God at work.';

  @override
  String get combatsQuote =>
      'The weapons of our warfare are not of the flesh, but mighty before God to the throwing down of strongholds.';

  @override
  String get combatsQuoteRef => '2 Corinthians 10:4';

  @override
  String get meditateHeaderTitle => 'Take time with God';

  @override
  String get meditateHeaderSubtitle =>
      'Meditate on the Word, listen to His voice and let it transform your life.';

  @override
  String chapterOf(int chapter, int total) {
    return 'Chapter $chapter of $total';
  }

  @override
  String selectedVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verses selected',
      one: 'verse selected',
    );
    return '$_temp0';
  }

  @override
  String get bibleBooks => 'Books of the Bible';

  @override
  String get startNewCombat => 'Start a new battle';

  @override
  String activeCombatsCount(int count) {
    return 'My ongoing battles ($count)';
  }

  @override
  String get discoverCombats => 'Battles to discover';

  @override
  String get statusActive => 'Ongoing';

  @override
  String get catAltarsDetail => 'Tear down altars and spiritual influences.';

  @override
  String get catBlockagesDetail => 'Bring down obstacles and resistance.';

  @override
  String get catGenerationalDetail =>
      'Break patterns inherited through the family line.';

  @override
  String get catDeliveranceDetail => 'Be set free from bonds and oppression.';

  @override
  String get catHealingDetail => 'Receive healing in body and soul.';

  @override
  String get catProvisionDetail => 'See God provide for my needs.';

  @override
  String get catFamilyDetail => 'Bless, restore and protect my home.';

  @override
  String get catAddictionDetail => 'Be free from what holds me captive.';

  @override
  String get catDirectionDetail => 'Receive God’s wisdom and direction.';

  @override
  String get catOtherDetail => 'Another area, as you need.';

  @override
  String get stepCombat => 'Battle';

  @override
  String get stepIntention => 'Intention';

  @override
  String get stepConfirm => 'Confirm';

  @override
  String get newCombatChooseTitle => 'Choose your spiritual battle';

  @override
  String get newCombatChooseSubtitle =>
      'Name the area where you want to see God move in power.';

  @override
  String get chooseDuration => 'Choose the length of the battle';

  @override
  String get chooseDurationHint =>
      'Commit to a season of prayer and perseverance.';

  @override
  String get confirmCombatTitle => 'Ready for battle?';

  @override
  String stonesToFall(int count) {
    return '$count stones to bring down';
  }

  @override
  String meditateTopicPrompt(String topic) {
    return 'Help me meditate on $topic.';
  }

  @override
  String get keyVerse => 'Key verse';

  @override
  String get meditationIdeas => 'Meditation ideas';

  @override
  String get myMeditations => 'My meditations';

  @override
  String get guidedTitle => 'Start a guided meditation';

  @override
  String get guidedSubtitle =>
      'Let God lead you on a topic that matters to you.';

  @override
  String get ideaFaith => 'faith';

  @override
  String get ideaPatience => 'patience';

  @override
  String get ideaDeliverance => 'deliverance';

  @override
  String get ideaFamily => 'my family';

  @override
  String get ideaForgiveness => 'forgiveness';

  @override
  String get ideaDirection => 'God’s guidance';

  @override
  String get ideaPeace => 'peace';

  @override
  String get ideaFear => 'fear';

  @override
  String get pray => 'Pray';

  @override
  String get statDuration => 'Length';

  @override
  String get statOngoing => 'Ongoing';

  @override
  String get statEngagement => 'Commitment';

  @override
  String get myProgress => 'My progress';

  @override
  String daysProgress(int done, int total) {
    return '$done / $total days';
  }

  @override
  String get tabPath => 'Path';

  @override
  String get tabVerses => 'Verses';

  @override
  String get tabNotes => 'Notes';

  @override
  String myPath(int count) {
    return 'My path ($count days)';
  }

  @override
  String get showLess => 'Show less';

  @override
  String startDayN(int day) {
    return 'Start day $day';
  }

  @override
  String get versesEmpty => 'Verses appear as days open.';

  @override
  String get previousDay => 'Previous day';

  @override
  String get nextDay => 'Next day';

  @override
  String get dayCompleted => 'Day completed';

  @override
  String get markCompleted => 'Mark as completed';

  @override
  String get myTodayAction => 'My action today';

  @override
  String get readBible => 'Read the Bible';

  @override
  String get takeNote => 'Take a note';

  @override
  String get listenPrayer => 'Listen to the prayer';

  @override
  String get shareDay => 'Share this day';

  @override
  String get stepDone => 'Step done';

  @override
  String get themeOfDay => 'Theme of the day';

  @override
  String get prayWithFaith => 'Pray with faith';

  @override
  String get prayWithFaithBody =>
      'Close your eyes, quiet your heart and let yourself be guided in prayer.';

  @override
  String get prayerContent => 'Prayer outline';

  @override
  String get prayerTip =>
      'Tip: put on headphones, close your eyes and focus on the voice and on God\'s presence.';

  @override
  String get markPrayerDone => 'Mark prayer as done';

  @override
  String get prayerMarked => 'Prayer done';

  @override
  String guidedPrayerMinutes(int minutes) {
    return 'Guided prayer · $minutes min';
  }

  @override
  String get forward10 => 'Forward 10 seconds';

  @override
  String get previousPart => 'Previous part';

  @override
  String get playbackSpeed => 'Playback speed';

  @override
  String get prayerVoice => 'Prayer voice';

  @override
  String get victoryHeadline => 'Victory!';

  @override
  String get combatCompleted => 'Combat completed';

  @override
  String get daysDone => 'Days completed';

  @override
  String get victoryVerse =>
      'When the people heard the sound of the trumpet, the people shouted with a great shout, and the wall fell down flat.';

  @override
  String get victoryVerseRef => 'Joshua 6:20';

  @override
  String get myReview => 'My review';

  @override
  String get reviewShown => 'What God showed me';

  @override
  String get reviewShownBody => 'His truths, his guidance, my blockages…';

  @override
  String get reviewAnswered => 'My answered prayers';

  @override
  String get reviewAnsweredBody => 'The answers and changes I noticed…';

  @override
  String get reviewResolutions => 'My resolutions going forward';

  @override
  String get reviewResolutionsBody => 'Habits to keep and the next combats…';

  @override
  String get reviewCombat => 'Review this combat';

  @override
  String get myTestimony => 'My testimony';

  @override
  String get seeMyVictory => 'See my victory';

  @override
  String get pwRuleLength => 'At least 8 characters';

  @override
  String get pwRuleNotNumeric => 'Not only digits';

  @override
  String get pwRuleStrong => 'A digit and a special character (recommended)';

  @override
  String get passwordNumeric => 'The password can\'t be only digits';

  @override
  String get meTitle => 'Me — My profile';

  @override
  String get meSubtitle => 'My journey, my combats and my settings';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get withoutAccount => 'No account';

  @override
  String get statCombatsLed => 'Combats';

  @override
  String get statVictories => 'Victories';

  @override
  String get statPrayerDays => 'Days of prayer';

  @override
  String get statFavorites => 'Favorites';

  @override
  String get statNotes => 'Notes';

  @override
  String get spiritualJourney => 'My spiritual journey';

  @override
  String get spiritualJourneyBody =>
      'See my combats, my victories and my journal';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get myAccount => 'My account';

  @override
  String get myVerses => 'My verses';

  @override
  String get aboutJericho => 'About Jéricho';

  @override
  String aboutBody(String version) {
    return 'Version $version, licenses';
  }

  @override
  String get aboutLegalese => 'The Word that brings walls down.';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get forgotTitle => 'Forgot password';

  @override
  String get forgotBody =>
      'Enter your account\'s email address: we\'ll send you a code to choose a new password.';

  @override
  String get sendCode => 'Get a code';

  @override
  String get resetTitle => 'New password';

  @override
  String resetBody(String email) {
    return 'Enter the 6-digit code sent to $email, then choose your new password.';
  }

  @override
  String get resetCode => 'Code received by email';

  @override
  String get codeInvalid => 'The code has 6 digits';

  @override
  String get newPassword => 'New password';

  @override
  String get savePasswordLogin => 'Save and sign in';

  @override
  String get resendCode => 'Send the code again';

  @override
  String get codeSent => 'Code sent. Remember to check your spam folder.';

  @override
  String get changeEmail => 'Change address';

  @override
  String get deleteAccount => 'Delete my account';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountBody =>
      'Your account, combats, meditations and journal will be erased for good. Your favorites and notes stay on this phone. Enter your password to confirm.';

  @override
  String get deleteForever => 'Delete for good';

  @override
  String get accountDeleted => 'Your account has been deleted.';

  @override
  String get undo => 'Undo';

  @override
  String get favoritesEmpty =>
      'No favorites yet. In the Bible, tap a verse then the star to keep it here.';

  @override
  String get notesEmpty =>
      'No notes yet. In the Bible, tap a verse then “Note” to write what it says to you.';

  @override
  String get removeFavorite => 'Remove from favorites';

  @override
  String get deleteNote => 'Delete note';

  @override
  String get noteDeleted => 'Note deleted';

  @override
  String get changeFirstName => 'Change my first name';

  @override
  String get changePassword => 'Change my password';

  @override
  String get currentPassword => 'Current password';

  @override
  String get firstNameSaved => 'First name saved';

  @override
  String get passwordChanged => 'Password changed';

  @override
  String get readAloud => 'Read aloud';

  @override
  String get stopReading => 'Stop reading';

  @override
  String readingVerse(int verse) {
    return 'Verse $verse';
  }

  @override
  String get noTtsVoice =>
      'No voice is installed for this language. Add one in Android settings, under “Text-to-speech”.';

  @override
  String get ambience => 'Background music';

  @override
  String get ambienceHint =>
      'Soft music, looping under your reading or prayer.';

  @override
  String get ambienceDawn => 'Dawn';

  @override
  String get ambienceDawnBody => 'Bright, peaceful pads';

  @override
  String get ambienceOrgan => 'Organ';

  @override
  String get ambienceOrganBody => 'Slow, prayerful organ chords';

  @override
  String get ambienceBreeze => 'Breeze';

  @override
  String get ambienceBreezeBody => 'Wind and distant chimes';

  @override
  String get ambiencePlay => 'Play music';

  @override
  String get volume => 'Volume';

  @override
  String get offlineTitle => 'Offline';

  @override
  String get offlineHint =>
      'Today\'s step of your battles is prepared in advance: read, pray and tick your steps without a connection. They are sent when you\'re back online.';

  @override
  String get offlineDownloadTitle => 'Download the spoken prayer in advance';

  @override
  String get offlineWifi => 'On Wi-Fi only';

  @override
  String get offlineAlways => 'On Wi-Fi and mobile data';

  @override
  String get offlineNever => 'Never';

  @override
  String offlineStorage(String size) {
    return 'Saved prayers: $size';
  }

  @override
  String get offlineClear => 'Free up space';

  @override
  String get offlineCleared => 'Space freed';

  @override
  String get stepSavedOffline =>
      'Saved on your phone: it will be sent when you\'re back online.';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get orWithEmail => 'or with your email';

  @override
  String get googleUnavailable =>
      'Google sign-in isn\'t available yet. Please use your email for now.';

  @override
  String get choosePassword => 'Choose a password';

  @override
  String get confirmWithEmail => 'Type your email address';

  @override
  String get deleteAccountBodyGoogle =>
      'Your account, battles, meditations and journal will be permanently erased. Your favorites and notes stay on this phone. Type your email address to confirm.';

  @override
  String get readerAppearance => 'Reading display';

  @override
  String get readerTheme => 'Theme';

  @override
  String get themeNight => 'Night';

  @override
  String get themeSepia => 'Sepia';

  @override
  String get themeDay => 'Day';

  @override
  String get readerFont => 'Font';

  @override
  String get fontClassic => 'Classic';

  @override
  String get fontModern => 'Modern';

  @override
  String get lineSpacing => 'Line spacing';

  @override
  String get spacingCompact => 'Tight';

  @override
  String get spacingNormal => 'Normal';

  @override
  String get spacingAiry => 'Airy';

  @override
  String get previewVerse =>
      'In the beginning, God created the heavens and the earth.';

  @override
  String get readerAppearanceBody => 'Theme, font and size of the Bible text';

  @override
  String get chapterRead => 'Read';

  @override
  String get markChapterRead => 'Mark as read';

  @override
  String get bookRead => 'Fully read';

  @override
  String chaptersReadOf(int read, int total) {
    return '$read of $total chapters read';
  }

  @override
  String chapterReadLabel(int chapter) {
    return 'Chapter $chapter, read';
  }

  @override
  String get validate => 'Confirm';

  @override
  String get parentPinWrong => 'That\'s not the right code.';

  @override
  String get parentPinMismatch => 'The two codes don\'t match. Try again.';

  @override
  String get kidsModeTitle => 'Kids mode';

  @override
  String get kidsModeBody =>
      'Stories, verse game and stars, with a parent code';

  @override
  String get kidsModeLeave => 'Leave kids mode';

  @override
  String get kidsModeLeaveBody => 'The parent code is required';

  @override
  String get kidsModeOff => 'Kids mode is off.';

  @override
  String get parentPinTitle => 'Parent code';

  @override
  String get parentPinBody => 'Enter the 4-digit parent code to continue.';

  @override
  String get kidsModeIntro =>
      'The Today tab becomes a space for children: Bible stories read aloud, a game to learn verses and stars to earn. The account is protected by a parent code.\n\nChoose a 4-digit code.';

  @override
  String get parentPinConfirm => 'Enter the same code once more.';

  @override
  String get parentPinNew => 'New code';

  @override
  String get parentPinLabel => 'Code';

  @override
  String get parentPinForgot =>
      'Forgot the code? In Android settings, Apps › Jéricho › Storage, “Clear data” resets the app. What is on your account comes back when you sign in again.';

  @override
  String get kidsHello => 'Hello!';

  @override
  String kidsHelloName(String name) {
    return 'Hello $name!';
  }

  @override
  String get kidsSubtitle => 'Come and discover a Bible story';

  @override
  String get kidsAllStories => 'All the stories';

  @override
  String kidsStoriesHeard(int heard, int total) {
    return '$heard of $total heard';
  }

  @override
  String kidsStarsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n stars',
      one: '1 star',
      zero: 'No stars',
    );
    return '$_temp0';
  }

  @override
  String kidsStarsWon(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'You earn $n stars!',
      one: 'You earn 1 star!',
    );
    return '$_temp0';
  }

  @override
  String get kidsStoryOfTheDay => 'Today\'s story';

  @override
  String get kidsListenStory => 'Listen to the story';

  @override
  String get kidsStop => 'Stop';

  @override
  String get kidsVerseGame => 'The verse game';

  @override
  String kidsStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days in a row with God',
      one: '1 day with God',
    );
    return '$_temp0';
  }

  @override
  String get kidsStreakStart => 'Start your streak today';

  @override
  String get kidsSeeBadges => 'See my stars and badges';

  @override
  String get kidsThink => 'Think about it';

  @override
  String get kidsLetsPray => 'Let\'s pray';

  @override
  String get kidsIPrayed => 'I prayed';

  @override
  String get kidsVerseToRemember => 'Verse to remember';

  @override
  String get kidsPlayWithVerse => 'Play with this verse';

  @override
  String get kidsReadInBible => 'Read it in the Bible';

  @override
  String get kidsIReadIt => 'I\'m done!';

  @override
  String get kidsStoryDone => 'Story finished';

  @override
  String get kidsOrderTitle => 'Put the words in order';

  @override
  String get kidsOrderHint => 'Tap the words in the order of the verse.';

  @override
  String get kidsMissingTitle => 'Which word is missing?';

  @override
  String get kidsTryAgain => 'Try again!';

  @override
  String get kidsBravo => 'Well done!';

  @override
  String get kidsAlreadyToday =>
      'You already earned your stars for this verse today.';

  @override
  String get kidsFinish => 'Finish';

  @override
  String get kidsPlayAgain => 'Play again';

  @override
  String get kidsBadgesTitle => 'My stars';

  @override
  String get kidsStarsLabel => 'stars';

  @override
  String kidsDaysInARow(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'days in a row',
      one: 'day in a row',
    );
    return '$_temp0';
  }

  @override
  String get kidsStoriesLabel => 'stories';

  @override
  String get kidsVersesLabel => 'verses learned';

  @override
  String kidsBadgesCount(int earned, int total) {
    return 'Badges: $earned of $total';
  }

  @override
  String get kidsBadgeEarned => 'Earned';

  @override
  String get kidsBadgeLocked => 'Not earned yet';

  @override
  String get kidsHowToEarn =>
      'Listening to a story: 3 stars. Praying: 2 stars. Learning a new verse: 5 stars, then 1 star when you play again. Each action counts once a day.';

  @override
  String get badgeFirstStory => 'Little reader';

  @override
  String get badgeFirstStoryBody => 'Listen to a first story';

  @override
  String get badgeFiveStories => 'Great reader';

  @override
  String get badgeFiveStoriesBody => 'Listen to 5 different stories';

  @override
  String get badgeAllStories => 'Bible friend';

  @override
  String get badgeAllStoriesBody => 'Listen to every story';

  @override
  String get badgeFirstVerse => 'Golden memory';

  @override
  String get badgeFirstVerseBody => 'Learn a first verse';

  @override
  String get badgeFiveVerses => 'Hidden treasure';

  @override
  String get badgeFiveVersesBody => 'Learn 5 verses';

  @override
  String get badgeStars50 => '50 stars';

  @override
  String get badgeStars50Body => 'Earn 50 stars';

  @override
  String get badgeStars100 => '100 stars';

  @override
  String get badgeStars100Body => 'Earn 100 stars';

  @override
  String get badgeStreak3 => 'Faithful';

  @override
  String get badgeStreak3Body => '3 days in a row';

  @override
  String get badgeStreak7 => 'A whole week';

  @override
  String get badgeStreak7Body => '7 days in a row';

  @override
  String get badgePrayer7 => 'Praying heart';

  @override
  String get badgePrayer7Body => 'Pray on 7 days';

  @override
  String get kidsNotThisOne =>
      'Not that one! Look for the word that comes next.';

  @override
  String parentPinWait(int seconds) {
    return 'Too many tries. Try again in $seconds s.';
  }

  @override
  String get close => 'Close';

  @override
  String get devotionsTitle => 'My time with God';

  @override
  String get devotionsShort => 'My devotions';

  @override
  String get devotionsSubtitle =>
      'Start your day in his presence and end it in his peace: praise, the Word and prayer, guided step by step.';

  @override
  String get devotionMorning => 'My morning devotion';

  @override
  String get devotionEvening => 'My evening devotion';

  @override
  String get devotionMorningBody =>
      'Praise, worship, the Word and prayer to entrust your day to God.';

  @override
  String get devotionEveningBody =>
      'Lay down your burdens, thank God and fall asleep in his peace.';

  @override
  String get devotionStart => 'Start';

  @override
  String get devotionAgain => 'Again';

  @override
  String get devotionFinish => 'Finish';

  @override
  String get devotionLength => 'Length';

  @override
  String get devotionShort => 'Short';

  @override
  String get devotionFull => 'Full';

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
      'The devotion could not be loaded. Check your connection: once prepared, it works offline.';

  @override
  String get devotionPreparing =>
      'The voice is being prepared… The first time each day, this can take a minute.';

  @override
  String get devotionNoVoice =>
      'The voice is not available: read the text at your own pace, then continue.';

  @override
  String get devotionCalendarTitle => 'My devotions';

  @override
  String devotionCalendarCount(int n, int weeks) {
    return '$n devotions in the last $weeks weeks';
  }

  @override
  String get morning => 'Morning';

  @override
  String get evening => 'Evening';

  @override
  String get morningDoneBody => 'Your day is in God\'s hands. Go in his peace.';

  @override
  String get eveningDoneBody => 'Everything is in his hands. Rest in peace.';

  @override
  String get stepPraise => 'Praise';

  @override
  String get stepAdoration => 'Worship';

  @override
  String get stepGratitude => 'Gratitude';

  @override
  String get stepExamen => 'Looking back';

  @override
  String get stepWord => 'The Word';

  @override
  String get stepMorningPrayer => 'Morning prayer';

  @override
  String get stepEveningPrayer => 'Evening prayer';

  @override
  String get stepDeclaration => 'Declaration';

  @override
  String get stepBlessing => 'Blessing';

  @override
  String get stepRest => 'Silence and rest';

  @override
  String get praiseIntro =>
      'Enter his presence with praise. Sing, read or simply listen.';

  @override
  String get eveningAdorationIntro =>
      'Leave the day behind. Worship the Lord in silence or with this song.';

  @override
  String get hintAdoration =>
      'Stay in his presence. Worship him in your own words.';

  @override
  String get hintGratitude => 'Thank God for three things from your day.';

  @override
  String get hintExamen =>
      'Take time to answer in your heart. God listens with love.';

  @override
  String get hintSilence => 'A moment of silence with God.';

  @override
  String get restBody =>
      'Let the music stay with you. Breathe slowly and rest in God.';

  @override
  String get nextStep => 'Next step';

  @override
  String get previousStep => 'Previous step';

  @override
  String nextStepIn(int m, String s) {
    return 'Next step in $m:$s';
  }

  @override
  String get musicVolume => 'Music volume';

  @override
  String get sleepTimer => 'Sleep timer';

  @override
  String get sleepTimerOff => 'Off';

  @override
  String sleepTimerAt(String time) {
    return 'The music will stop at $time';
  }

  @override
  String get singAlong =>
      'Sing along with the music, or read the words in your heart.';

  @override
  String get readOrPray => 'Read it aloud or pray it in your heart.';

  @override
  String get refrainLabel => 'Chorus';

  @override
  String get psalmLabel => 'Psalm';

  @override
  String get worshipTitle => 'Praise & Worship';

  @override
  String get worshipSubtitle =>
      'Instrumentals, hymns and psalms to worship God';

  @override
  String get worshipIntro =>
      'Music composed for Jéricho and songs to sing or pray, to enter God\'s presence.';

  @override
  String get worshipInstrumentals => 'Instrumentals';

  @override
  String get worshipEvening => 'For the evening';

  @override
  String get trackPraise => 'Praise';

  @override
  String get trackAdoration => 'Worship';

  @override
  String get trackThanks => 'Gratitude';

  @override
  String get trackPresence => 'God\'s presence';

  @override
  String get playMusic => 'Play';

  @override
  String get stopMusic => 'Stop the music';

  @override
  String get worshipMusic => 'Praise music';

  @override
  String get worshipMusicBody =>
      'The music for the first part of the devotion.';

  @override
  String get worshipMusicJericho => 'Jéricho\'s instrumentals';

  @override
  String get worshipMusicFile => 'My songs from my phone';

  @override
  String get worshipMusicLink => 'A link (YouTube, Spotify…)';

  @override
  String get myWorshipFile => 'My song';

  @override
  String get myWorshipLink => 'My worship link';

  @override
  String get openMySong => 'Open my song';

  @override
  String get reminderMorning => 'Morning reminder';

  @override
  String get reminderEvening => 'Evening reminder';

  @override
  String get devotionReminderChannel => 'Time with God';

  @override
  String get devotionReminderChannelDescription =>
      'Reminders for the morning and evening devotions';

  @override
  String get devotionReminderMorningBody =>
      'It\'s time to spend a few minutes with God. Come and entrust your day to him.';

  @override
  String get devotionReminderEveningBody =>
      'Before you sleep, place your day in his hands.';

  @override
  String get devotionLengthHint =>
      'Short: about 7 minutes. Full: about 15 minutes.';

  @override
  String get worshipShort => 'Worship';

  @override
  String get mySongs => 'My songs';

  @override
  String get mySongsIntro =>
      'Worship songs from your phone, copied into Jéricho: they play even offline, and the original file stays unchanged.';

  @override
  String get mySongsEmpty =>
      'No songs yet. Add your favourite worship songs from your phone.';

  @override
  String get mySongsAdd => 'Add songs';

  @override
  String get mySongsAdding => 'Copying songs…';

  @override
  String mySongsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs added',
      one: '1 song added',
      zero: 'These songs are already in your list',
    );
    return '$_temp0';
  }

  @override
  String mySongsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs',
      one: '1 song',
      zero: 'No songs',
    );
    return '$_temp0';
  }

  @override
  String get mySongsForDevotions => 'For the worship of my devotions';

  @override
  String get mySongsForDevotionsHint =>
      'A different song each day, morning and evening.';

  @override
  String get mySongsManage => 'Manage';

  @override
  String get mySongsPlayAll => 'Play all';

  @override
  String get mySongsReorderHint =>
      'Press and hold a song, then drag it to change the order.';

  @override
  String get mySongRename => 'Rename';

  @override
  String get mySongRemove => 'Remove from list';

  @override
  String mySongRemoveTitle(String title) {
    return 'Remove “$title”?';
  }

  @override
  String get mySongRemoveBody =>
      'The song is removed from Jéricho. The file on your phone stays unchanged.';

  @override
  String get mySongsNoneForDevotion =>
      'Your song list is empty: Jéricho\'s music will accompany you.';

  @override
  String get otherSong => 'Another song';

  @override
  String get nextSong => 'Next song';

  @override
  String get supportTitle => 'Support Jéricho';

  @override
  String get supportSubtitle => 'Free for everyone, carried by your gifts';

  @override
  String get supportTileBody => 'Jéricho is free: a gift helps us keep going';

  @override
  String get supportBody =>
      'Jéricho is and will stay free, with no ads and no subscription. Servers, the voice and the guide cost money every month: if the app does you good, you can help keep it open to everyone with a gift of any amount.';

  @override
  String get supportCopy => 'Copy number';

  @override
  String get supportNumberCopied => 'Number copied';

  @override
  String supportOpenMenu(String code) {
    return 'Open $code';
  }

  @override
  String get supportHowTo =>
      'Open your operator\'s menu, choose \"Money transfer\", paste the number and enter the amount. Check the recipient\'s name before confirming.';

  @override
  String get supportThanks =>
      'Thank you for your support. May the Lord bless you!';
}
