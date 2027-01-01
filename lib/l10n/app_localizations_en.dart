// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class L10nEn extends L10n {
  L10nEn([String locale = 'en']) : super(locale);

  @override
  String get home => 'Home';

  @override
  String get goals => 'Goals';

  @override
  String get diary => 'Diary';

  @override
  String get week => 'Week';

  @override
  String get more => 'More';

  @override
  String get timeline => 'Timeline';

  @override
  String get balance => 'Year review';

  @override
  String get settings => 'Settings';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get add => 'Add';

  @override
  String get close => 'Close';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get saved => 'Saved';

  @override
  String get deleted => 'Deleted';

  @override
  String optional(String label) {
    return '$label (optional)';
  }

  @override
  String get deleteTitle => 'Delete this record?';

  @override
  String get deleteBody => 'It cannot be recovered afterwards.';

  @override
  String get yearClosed => '2027 is closed. Records can no longer be changed.';

  @override
  String get saveFailed =>
      'The last change was not saved. Check the free space on your phone.';

  @override
  String quarterName(int n) {
    return 'Quarter $n';
  }

  @override
  String daysLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days left',
      one: '1 day left',
      zero: 'Last day of the year',
    );
    return '$_temp0';
  }

  @override
  String startsIn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Starts in $n days',
      one: '2027 starts tomorrow',
    );
    return '$_temp0';
  }

  @override
  String get yearOver => '2027 is over';

  @override
  String get trackEarned => 'of what you promised';

  @override
  String trackSemantics(String earned, String expected) {
    return '$earned achieved. Pace for today: $expected.';
  }

  @override
  String paceAhead(String n) {
    return '$n points ahead of pace';
  }

  @override
  String paceBehind(String n) {
    return '$n points behind pace';
  }

  @override
  String get paceOn => 'Right on pace';

  @override
  String paceMarker(String n) {
    return 'Where you should be today: $n';
  }

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String inDays(int n) {
    return 'in $n days';
  }

  @override
  String get habitsStart => 'Habits start counting on 1 January.';

  @override
  String get habitsEnded =>
      'The 2027 habits are over. You can still mark missed days in Week.';

  @override
  String streakDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days in a row',
      one: '1 day in a row',
      zero: 'Start today',
    );
    return '$_temp0';
  }

  @override
  String get toAnswer => 'To answer';

  @override
  String get nextUp => 'Coming up';

  @override
  String get nothingNext => 'No more dates ahead.';

  @override
  String get reqStartWeight => 'What is your starting weight?';

  @override
  String get reqStartEnglish => 'What is your English level today?';

  @override
  String reqGrade(String course) {
    return 'What was your grade in $course?';
  }

  @override
  String reqResitDate(String course) {
    return 'When is the $course resit?';
  }

  @override
  String reqExamPhoto(String course) {
    return '$course needs its photo';
  }

  @override
  String reqMonthWeight(String month) {
    return 'What did you weigh at the end of $month?';
  }

  @override
  String reqQuarter(String quarter) {
    return 'Review $quarter';
  }

  @override
  String reqInterviewAnswer(String company) {
    return 'Has $company replied?';
  }

  @override
  String reqJobStart(String company) {
    return 'Have you started at $company?';
  }

  @override
  String get areaAcademic => 'Academic';

  @override
  String get areaHealth => 'Health';

  @override
  String get areaSkills => 'Skills';

  @override
  String get areaSpiritual => 'Spiritual';

  @override
  String get areaWork => 'Career';

  @override
  String get areaCourses => 'Courses';

  @override
  String get areaBooks => 'Books';

  @override
  String get areaRunning => 'Running';

  @override
  String get areaGift => 'Gift';

  @override
  String get areaEvents => 'Events and films';

  @override
  String ofWeight(String earned, String weight) {
    return '$earned of $weight';
  }

  @override
  String get howItCounts => 'How it counts';

  @override
  String get countCourse =>
      'With 9.5 or more and a photo you earn the full weight at any stage.';

  @override
  String get countThesis =>
      'TCC1 and TCC2 average above 17: full weight. Until then, each quarter\'s review counts.';

  @override
  String get countWeight =>
      'Counts the kilos lost at the last weigh-in, out of 40. Gym and cardio give no points.';

  @override
  String get countEnglish =>
      'The levels between your start and B2 split the weight equally.';

  @override
  String get countQuarterly =>
      'Each quarter is worth a quarter of the weight. You give the percentage.';

  @override
  String get countHabit =>
      'Each marked day is worth 1 of 365. You can mark past days.';

  @override
  String get countJob =>
      'The full weight counts once you start working in 2027.';

  @override
  String get countPercent =>
      'Counts the share of the course you have finished.';

  @override
  String get countBook => 'Counts pages read out of the total.';

  @override
  String get countRace =>
      'Each month with a race of 5 km or more, and a photo, is worth 1 of 12.';

  @override
  String get countPhoto => 'It is only complete with a photo.';

  @override
  String get examTitle => 'Exam';

  @override
  String get resitTitle => 'Resit';

  @override
  String get specialTitle => 'Special exam';

  @override
  String get grade => 'Grade';

  @override
  String get gradeHint => '0 to 20';

  @override
  String get gradeError => 'Enter a grade between 0 and 20.';

  @override
  String gradeValue(String n) {
    return 'Grade $n';
  }

  @override
  String get notOutYet => 'Not out yet';

  @override
  String askAgain(String day) {
    return 'Asking again on $day';
  }

  @override
  String get enterGrade => 'Enter grade';

  @override
  String get resitDate => 'Resit date';

  @override
  String get photoMissing => 'Photo missing';

  @override
  String get coursePassed => 'Passed';

  @override
  String get courseFailed => 'Not passed';

  @override
  String get coursePhotoHelp =>
      'Take a photo of the grade sheet, for example, to finish the record.';

  @override
  String get secondPhoto => 'Second photo';

  @override
  String currentPhase(String phase) {
    return 'Current phase: $phase';
  }

  @override
  String until(String day) {
    return 'until $day';
  }

  @override
  String from(String day) {
    return 'from $day';
  }

  @override
  String get reviewAction => 'Review';

  @override
  String get reviewOwn => 'How I think it is going';

  @override
  String get reviewTutor => 'Tutor feedback';

  @override
  String get reviewProfessor => 'TCC2 professor feedback';

  @override
  String get noFeedback => 'No feedback yet';

  @override
  String get comment => 'Comment';

  @override
  String averageOf(String n) {
    return 'Average $n';
  }

  @override
  String get defence => 'Defence';

  @override
  String defenceLocked(String courses) {
    return 'To record the defence you still need to pass: $courses.';
  }

  @override
  String get notDefended => 'I have not defended my thesis yet';

  @override
  String get defended => 'I have defended it';

  @override
  String get planDefence => 'Set the date';

  @override
  String get notDefendedBody => 'The defence date and grade are deleted.';

  @override
  String get tcc2Ends => 'TCC2 ends';

  @override
  String get thesisGrades => 'Final grades';

  @override
  String get averageTitle => 'Average';

  @override
  String get phasesError => 'TCC2 must end after it starts.';

  @override
  String reqThesisGrade(String part) {
    return 'What was your final grade in $part?';
  }

  @override
  String get tcc1Ends => 'TCC1 ends';

  @override
  String get tcc2Starts => 'TCC2 starts';

  @override
  String get defenceDay => 'Defence day';

  @override
  String thesisReviewTitle(String quarter) {
    return 'Thesis, $quarter';
  }

  @override
  String get startWeight => 'Starting weight';

  @override
  String get weightKg => 'Weight in kg';

  @override
  String get kgError => 'Enter a valid weight, for example 98.5.';

  @override
  String get addWeighIn => 'Record weight';

  @override
  String get weightReason => 'Reason';

  @override
  String get day => 'Day';

  @override
  String get evolution => 'Progress';

  @override
  String get planLine => 'Plan';

  @override
  String get realLine => 'Actual weight';

  @override
  String get gymLegend => 'Gym';

  @override
  String get cardioLegend => 'Cardio';

  @override
  String gainedKg(String n) {
    return 'You gained $n kg this month';
  }

  @override
  String lostKg(String n) {
    return 'You lost $n kg this month';
  }

  @override
  String get sameKg => 'Your weight stayed the same this month';

  @override
  String get totalLost => 'Total lost';

  @override
  String get totalPlanned => 'Plan so far';

  @override
  String toPlan(String n) {
    return '$n kg to get back on plan';
  }

  @override
  String get aheadPlan => 'You are on plan';

  @override
  String kg(String n) {
    return '$n kg';
  }

  @override
  String get noWeights => 'Record your weight to see your progress.';

  @override
  String get gymToday => 'I went to the gym today';

  @override
  String get charts => 'Charts';

  @override
  String get openCharts => 'See charts';

  @override
  String get exercises => 'What did you train?';

  @override
  String get exLegs => 'Legs';

  @override
  String get exChest => 'Chest';

  @override
  String get exTriceps => 'Triceps';

  @override
  String get exBiceps => 'Biceps';

  @override
  String get exShoulders => 'Shoulders';

  @override
  String get exBack => 'Back';

  @override
  String get exAbs => 'Abs';

  @override
  String get cardioTime => 'How long?';

  @override
  String get customTime => 'Other time';

  @override
  String get cardioError => 'Enter the cardio minutes.';

  @override
  String get chartWeight => 'Weight';

  @override
  String get chartGym => 'Gym days';

  @override
  String get chartCardio => 'Cardio time';

  @override
  String get chartExercises => 'Most trained';

  @override
  String get noCardio => 'No cardio minutes recorded yet.';

  @override
  String get noExercises => 'Pick the exercises when you record the gym.';

  @override
  String cardioFor(String n) {
    return 'cardio $n';
  }

  @override
  String inYear(String n) {
    return '$n in 2027';
  }

  @override
  String daysCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get didCardio => 'Did you do cardio?';

  @override
  String gymDaysMonth(String cardio, String gym) {
    return 'Gym days: $gym. With cardio: $cardio.';
  }

  @override
  String get gymWithCardio => 'Gym with cardio';

  @override
  String get gymNoCardio => 'Gym without cardio';

  @override
  String get noGym => 'No gym';

  @override
  String get weighIns => 'Weigh-ins';

  @override
  String get englishStart => 'Starting level';

  @override
  String get englishLevel => 'Current level';

  @override
  String get levelA0 => 'Just starting';

  @override
  String get studiedToday => 'I studied English today';

  @override
  String get usingEnglish => 'Have you been using English?';

  @override
  String get usingHow => 'For what?';

  @override
  String get minutes => 'Minutes';

  @override
  String minutesValue(String n) {
    return '$n min';
  }

  @override
  String englishReviewTitle(String quarter) {
    return 'English, $quarter';
  }

  @override
  String get notReviewed => 'Not reviewed';

  @override
  String get calledForInterview => 'I was called for an interview';

  @override
  String get interview => 'Interview';

  @override
  String get company => 'Company';

  @override
  String get companyError => 'Enter the company name.';

  @override
  String get sectorBanking => 'Banking';

  @override
  String get sectorAudit => 'Audit';

  @override
  String get sectorTelecom => 'Telecoms';

  @override
  String get sectorOil => 'Oil and gas';

  @override
  String get sectorMining => 'Mining';

  @override
  String get sectorOther => 'Other sector';

  @override
  String get sectorOwn => 'Which sector?';

  @override
  String get sectorError => 'Write the sector.';

  @override
  String get sector => 'Sector';

  @override
  String get interviewDay => 'Interview day';

  @override
  String get howItWent => 'How it went';

  @override
  String get notRated => 'Not rated yet';

  @override
  String get pendingList => 'Pending';

  @override
  String get acceptedList => 'Accepted';

  @override
  String get memoryList => 'Past interviews';

  @override
  String get accepted => 'I was accepted';

  @override
  String get rejected => 'I was not accepted';

  @override
  String get startedOn => 'I started on';

  @override
  String startedDay(String day) {
    return 'You started on $day';
  }

  @override
  String get setStart => 'Set the day I started';

  @override
  String get noInterviews =>
      'When you are called, record the company and how it went here.';

  @override
  String get newBook => 'I started another book';

  @override
  String get bookName => 'Book name';

  @override
  String get bookNameError => 'Enter the book name.';

  @override
  String get bookPhoto => 'Book photo';

  @override
  String get deleteBook => 'Delete book';

  @override
  String get deleteBookWeight => 'First set this book to 0% in Goal weights.';

  @override
  String get newCourse => 'I started another course';

  @override
  String get courseName => 'Course name';

  @override
  String get courseLink => 'Course link';

  @override
  String get courseNameError => 'Enter the course name.';

  @override
  String get linkError =>
      'The link does not look right. Copy it from the browser.';

  @override
  String get newCourseHelp =>
      'It is added as an extra and leaves your 100% alone. To make it count, give it a weight in Settings, Goal weights.';

  @override
  String get extraGoal => 'Extra, not part of the 100%';

  @override
  String get certificate => 'Certificate photo';

  @override
  String get deleteCourse => 'Delete course';

  @override
  String get deleteCourseWeight =>
      'First set this course to 0% in Goal weights.';

  @override
  String get openCourse => 'Open the course';

  @override
  String get percentDone => 'Percentage finished';

  @override
  String get linkFailed =>
      'The page could not be opened. Check your connection.';

  @override
  String pagesRead(String read, String total) {
    return '$read of $total pages';
  }

  @override
  String get pages => 'Pages read';

  @override
  String get totalPages => 'Total pages';

  @override
  String get setPages => 'Set pages';

  @override
  String get pagesError =>
      'Enter the total pages. Pages read cannot exceed it.';

  @override
  String get lessPage => 'One page less';

  @override
  String get morePage => 'One page more';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get fromGallery => 'Choose from gallery';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get photo => 'Photo';

  @override
  String get photoFailed =>
      'The photo could not be added. Check the permissions and try again.';

  @override
  String get photoRecovered => 'We recovered the photo you had taken.';

  @override
  String get finish => 'Complete';

  @override
  String get finishNeedsPhoto => 'Add a photo to complete this.';

  @override
  String doneOn(String day) {
    return 'Completed on $day';
  }

  @override
  String get reopen => 'Reopen';

  @override
  String get reopenTitle => 'Reopen this goal?';

  @override
  String get reopenBody =>
      'The photo is deleted and the points leave the total.';

  @override
  String get changeImage => 'Change the image';

  @override
  String eventDay(String day) {
    return 'Date: $day';
  }

  @override
  String get addRace => 'Add race';

  @override
  String get raceName => 'Race name';

  @override
  String get achievements => 'Achievements';

  @override
  String get achievementsIntro =>
      'Keep what you achieved outside your goals. It does not change the percentage of the year.';

  @override
  String get addAchievement => 'Add achievement';

  @override
  String get noAchievements =>
      'No achievements yet. Add the first one, even if it seems small.';

  @override
  String get achievementName => 'Achievement name';

  @override
  String get achievementDescription => 'Description';

  @override
  String get achievementNameError => 'Enter the achievement name.';

  @override
  String get achievementPhotoError => 'Add a photo of the achievement.';

  @override
  String get raceNameError => 'Enter the race name.';

  @override
  String get place => 'Place';

  @override
  String get distanceKm => 'Distance in km';

  @override
  String get kmError => 'Enter a valid distance.';

  @override
  String get tchacoCalendar => 'Open the Tchaco calendar';

  @override
  String get noRaces =>
      'Add your first race. Tchaco publishes the dates on its site.';

  @override
  String get raceNoPhoto => 'No photo, does not count yet';

  @override
  String get raceShort => 'Under 5 km, does not count';

  @override
  String raceCounts(String month) {
    return 'Counts for $month';
  }

  @override
  String kmValue(String n) {
    return '$n km';
  }

  @override
  String get dDance => 'I danced';

  @override
  String get dGym => 'I went to the gym';

  @override
  String get dEnglish => 'I studied English';

  @override
  String get dClothing => 'I bought clothes';

  @override
  String get dSaidNo => 'I said no';

  @override
  String get dCommunication => 'I communicated well';

  @override
  String get dRun => 'I ran';

  @override
  String get dOther => 'Other';

  @override
  String get diaryQuestion => 'What did you do?';

  @override
  String get hintDance => 'Which dance? For example, kizomba';

  @override
  String get hintSaidNo => 'What did you say no to?';

  @override
  String get hintCommunication => 'What did you learn or use?';

  @override
  String get hintClothing => 'What did you buy?';

  @override
  String get hintEnglish => 'What did you study?';

  @override
  String get hintText => 'Write what happened';

  @override
  String get diaryEmpty =>
      'No records yet. Tap a button above when you do something. Empty days never cost points.';

  @override
  String get clothingType => 'Type of item';

  @override
  String get cShirt => 'Shirt';

  @override
  String get cTrousers => 'Trousers';

  @override
  String get cShoes => 'Shoes';

  @override
  String get cJacket => 'Jacket';

  @override
  String get cOther => 'Other';

  @override
  String get quality => 'How good it is';

  @override
  String outOfTen(String n) {
    return '$n/10';
  }

  @override
  String quarterReviewTitle(String quarter) {
    return 'Review of $quarter';
  }

  @override
  String get quarterIntro => 'Read what you recorded and give your percentage.';

  @override
  String recordsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n records',
      one: '1 record',
      zero: 'No records',
    );
    return '$_temp0';
  }

  @override
  String clothingSummary(int n, String avg) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n items',
      one: '1 item',
    );
    return '$_temp0, average $avg';
  }

  @override
  String quarterNotYet(String day) {
    return 'You can review from $day.';
  }

  @override
  String get alsoReview => 'Also review';

  @override
  String get tasks => 'Tasks';

  @override
  String get newTask => 'New task';

  @override
  String get taskText => 'What will you do?';

  @override
  String get taskError => 'Enter the task.';

  @override
  String get taskGoal => 'Linked goal';

  @override
  String get noGoal => 'None';

  @override
  String get habits => 'Habits';

  @override
  String get previousWeek => 'Previous week';

  @override
  String get nextWeek => 'Next week';

  @override
  String get noTasks => 'No tasks';

  @override
  String addTaskOn(String day) {
    return 'Add task on $day';
  }

  @override
  String markHabit(String habit, String day) {
    return '$habit, $day';
  }

  @override
  String get timelineEmpty => 'Nothing planned';

  @override
  String finalSentence(String n) {
    return 'You achieved $n of what you promised for 2027.';
  }

  @override
  String get soFar => 'So far';

  @override
  String get quarters => 'Quarters';

  @override
  String get weights => 'Goal weights';

  @override
  String get weightsHelp => 'They must add up to 100%.';

  @override
  String weightsMissing(String n) {
    return '$n missing';
  }

  @override
  String weightsOver(String n) {
    return '$n too much';
  }

  @override
  String get weightsOk => 'Adds up to 100%';

  @override
  String get weightError => 'Enter a number between 0 and 100.';

  @override
  String get dates => 'Dates and names';

  @override
  String get goalName => 'Goal name';

  @override
  String get startDate => 'Start';

  @override
  String get dueDate => 'Date';

  @override
  String get language => 'Language';

  @override
  String get appearance => 'Colour';

  @override
  String get themeBlue => 'Blue';

  @override
  String get themeGreen => 'Green';

  @override
  String get themeSand => 'Sand';

  @override
  String get themeEmber => 'Ember';

  @override
  String get themeGraphite => 'Graphite';

  @override
  String get notifications => 'Notifications';

  @override
  String get notifOn => 'Allowed';

  @override
  String get notifOff => 'Blocked. Tap to allow.';

  @override
  String get notifTest => 'Send a test notification';

  @override
  String get notifTestTitle => 'Notifications work';

  @override
  String get notifTestBody => 'This is how Meu 2027 will remind you.';

  @override
  String get notifHelpTitle => 'Reminders arriving late?';

  @override
  String get notifHelpBody =>
      'Some phones stop apps to save battery. In your phone settings, open Apps, Meu 2027, Battery and choose Unrestricted. If they are blocked, open Apps, Meu 2027, Notifications and allow them.';

  @override
  String get morningTime => 'Events and deadlines';

  @override
  String get eveningTime => 'Reports and reviews';

  @override
  String get kDated => 'Events, films and deadlines';

  @override
  String get kBook => 'Books';

  @override
  String get kGrade => 'Course grades';

  @override
  String get kReport => 'Report every 3 days';

  @override
  String get kQuarter => 'Quarterly review';

  @override
  String get kWeight => 'End-of-month weight';

  @override
  String get kRace => 'Races';

  @override
  String get kInterview => 'Interviews';

  @override
  String get kBackup => 'Backup';

  @override
  String get backup => 'Backup';

  @override
  String get backupExport => 'Export backup';

  @override
  String get backupExportHelp =>
      'Saves everything in one file, photos included. Send it to your email or Drive.';

  @override
  String get backupImport => 'Import backup';

  @override
  String get backupImportHelp => 'Replaces everything in the app.';

  @override
  String get importTitle => 'Replace the current data?';

  @override
  String get importBody =>
      'The records and photos now in the app are replaced by those in the backup.';

  @override
  String get importDo => 'Replace';

  @override
  String get importDone => 'Backup restored';

  @override
  String get importBad =>
      'This file is not a valid Meu 2027 backup. Your data has not changed.';

  @override
  String get exportFailed =>
      'The backup could not be created. Check the free space on your phone.';

  @override
  String get dataBroken => 'Your data could not be read';

  @override
  String get dataBrokenBody =>
      'The files are still on your phone and were not changed. Import your latest backup to continue.';

  @override
  String nMonthTitle(String name) {
    return '1 month to go: $name';
  }

  @override
  String nMonthBody(String day) {
    return 'It is on $day.';
  }

  @override
  String nHalfTitle(String name) {
    return '15 days to go: $name';
  }

  @override
  String nHalfBody(String day) {
    return 'It is on $day. Is everything ready?';
  }

  @override
  String nTodayTitle(String name) {
    return 'Today: $name';
  }

  @override
  String get nTodayBody => 'Record it in the app when you finish.';

  @override
  String nBookSoonTitle(String name) {
    return 'In 15 days: $name';
  }

  @override
  String get nBookSoonBody => 'Do you have the book yet?';

  @override
  String nBookStartsTitle(String name) {
    return 'Starts today: $name';
  }

  @override
  String get nBookStartsBody => 'Open the first page.';

  @override
  String nBookEndingTitle(String name) {
    return '15 days to finish: $name';
  }

  @override
  String get nBookEndingBody => 'Update the pages you have read.';

  @override
  String nGradeTitle(String name) {
    return 'Is the $name grade out?';
  }

  @override
  String get nGradeBody => 'Record it in the app.';

  @override
  String get nReportTitle => 'What have you done these days?';

  @override
  String get nReportBody => 'Record your habits and diary.';

  @override
  String get nQuarterTitle => 'End of the quarter';

  @override
  String get nQuarterBody => 'Review your thesis, English and skills.';

  @override
  String get nWeightTitle => 'What do you weigh at the end of the month?';

  @override
  String get nWeightBody => 'Record today\'s weight.';

  @override
  String get nRaceTitle => 'No race yet this month';

  @override
  String get nRaceBody => 'Check the Tchaco calendar.';

  @override
  String nIvTomorrowTitle(String name) {
    return 'Interview tomorrow: $name';
  }

  @override
  String get nIvTomorrowBody => 'Get ready and rest well.';

  @override
  String nIvTodayTitle(String name) {
    return 'Interview today: $name';
  }

  @override
  String get nIvTodayBody => 'Record how it went afterwards.';

  @override
  String nIvAnswerTitle(String name) {
    return 'Has $name replied?';
  }

  @override
  String get nIvAnswerBody => 'Update the interview status.';

  @override
  String get nBackupTitle => 'Save a copy of your year';

  @override
  String get nBackupBody => 'Export it in Settings.';

  @override
  String get water => 'Water';

  @override
  String get waterNone => 'No water recorded today yet.';

  @override
  String get waterType => 'Enter the litres';

  @override
  String get waterLitres => 'Litres of water';

  @override
  String get waterError => 'Enter the litres, for example 1.5. The most is 20.';

  @override
  String get kWater => 'Water, at 20:30';

  @override
  String get nWaterTitle => 'How much water did you drink today?';

  @override
  String get nWaterBody => 'Record today\'s litres.';

  @override
  String litres(String n) {
    return '$n L';
  }

  @override
  String get challenges => 'Challenges';

  @override
  String get challengesIntro =>
      'Pick something to keep up every day for a while. At 21:00 the app asks if you did. It gives no points.';

  @override
  String get newChallenge => 'New challenge';

  @override
  String get noChallenges =>
      'No challenges yet. For example: 30 days without sugar.';

  @override
  String get challengesOver => 'Finished';

  @override
  String get challengeName => 'What do you want to keep up?';

  @override
  String get challengeNameHelp => 'For example: no sugar';

  @override
  String get challengeNameError => 'Enter the name of the challenge.';

  @override
  String get challengeLength => 'Length';

  @override
  String get challengeByDays => 'Number of days';

  @override
  String get challengeByDate => 'Until a date';

  @override
  String get challengeHowMany => 'How many days?';

  @override
  String get challengeDaysError => 'Enter how many days, from 1.';

  @override
  String get challengeEnd => 'End';

  @override
  String get challengeEndError =>
      'The challenge has to end by 31 December 2027.';

  @override
  String challengeEnds(String day) {
    return 'Ends on $day';
  }

  @override
  String challengeStarts(String day) {
    return 'Starts on $day';
  }

  @override
  String challengePeriod(String from, String to) {
    return 'From $from to $to';
  }

  @override
  String challengeDay(int n, int total) {
    return 'Day $n of $total';
  }

  @override
  String challengeKeptOf(int n, int total) {
    return 'You kept $n of $total days';
  }

  @override
  String challengeToAnswer(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days still to answer',
      one: '1 day still to answer',
    );
    return '$_temp0';
  }

  @override
  String challengeBest(String days) {
    return 'Best run: $days';
  }

  @override
  String get challengeToday => 'Did you keep it today?';

  @override
  String get challengeYesterday => 'Did you keep it yesterday?';

  @override
  String get challengeThatDay => 'Did you keep it on this day?';

  @override
  String get challengeAnswerError => 'Choose Yes or No.';

  @override
  String get challengeDays => 'Day by day';

  @override
  String get challengeOutside => 'Outside the challenge';

  @override
  String get challengeNoAnswer => 'No answer';

  @override
  String get challengeCalendarHelp => 'Tap a day to answer or correct it.';

  @override
  String get challengeKept => 'You did it!';

  @override
  String get challengeMissed => 'You did not keep every day';

  @override
  String get challengeContinue => 'Do you want to go on?';

  @override
  String challengeMoreDays(int n) {
    return '+$n days';
  }

  @override
  String get challengeMoreMonth => '+1 month';

  @override
  String get challengePickDate => 'Choose a date';

  @override
  String get kChallenge => 'Challenges, at 21:00';

  @override
  String nChallengeAskTitle(String name) {
    return 'Did you keep it today? $name';
  }

  @override
  String get nChallengeAskBody => 'Answer Yes or No to record your run.';

  @override
  String nChallengeKeptTitle(String name) {
    return 'You did it: $name';
  }

  @override
  String nChallengeKeptBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'You kept all $n days.',
      one: 'You kept the day.',
    );
    return '$_temp0 Do you want to go on for longer?';
  }

  @override
  String nChallengeMissedTitle(String name) {
    return 'Finished, but not every day was kept: $name';
  }

  @override
  String nChallengeMissedBody(int n, int total) {
    return 'You kept $n of $total days. Do you want to go on for longer?';
  }

  @override
  String nChallengeOpenTitle(String name) {
    return 'Finished: $name';
  }

  @override
  String nChallengeOpenBody(String days) {
    return '$days still to answer before you see the result.';
  }

  @override
  String get channelName => 'Reminders';
}
