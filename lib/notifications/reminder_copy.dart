import 'dart:ui';

import '../domain/challenges.dart';
import '../domain/day.dart';
import '../domain/models.dart';
import '../domain/reminders.dart';
import '../l10n/app_localizations.dart';
import '../ui/common/format.dart';

String goalTitle(Goal g, String language) =>
    g.customTitle ?? (language == 'en' ? g.titleEn : g.titlePt);

/// The words of a notification, in the app's language.
({String title, String body}) reminderCopy(Reminder r, AppData d) {
  final lang = d.settings.language;
  final l = lookupL10n(Locale(lang));
  final name = r.name ?? (r.goalId == null ? '' : goalTitle(d.goal(r.goalId!), lang));
  final at = Day.fromDateTime(r.at);
  // The event itself, not the day the reminder arrives.
  final event = switch (r.text) {
    ReminderText.monthBefore => _eventDay(r, d) ?? at.addMonths(1),
    ReminderText.halfMonthBefore => at.addDays(15),
    _ => at,
  };
  final day = fmtDay(event, lang);
  return switch (r.text) {
    ReminderText.monthBefore => (title: l.nMonthTitle(name), body: l.nMonthBody(day)),
    ReminderText.halfMonthBefore => (title: l.nHalfTitle(name), body: l.nHalfBody(day)),
    ReminderText.today => (title: l.nTodayTitle(name), body: l.nTodayBody),
    ReminderText.bookSoon => (title: l.nBookSoonTitle(name), body: l.nBookSoonBody),
    ReminderText.bookStarts => (title: l.nBookStartsTitle(name), body: l.nBookStartsBody),
    ReminderText.bookEnding => (title: l.nBookEndingTitle(name), body: l.nBookEndingBody),
    ReminderText.askGrade => (title: l.nGradeTitle(name), body: l.nGradeBody),
    ReminderText.report => (title: l.nReportTitle, body: l.nReportBody),
    ReminderText.quarterReview => (title: l.nQuarterTitle, body: l.nQuarterBody),
    ReminderText.weightClose => (title: l.nWeightTitle, body: l.nWeightBody),
    ReminderText.raceMissing => (title: l.nRaceTitle, body: l.nRaceBody),
    ReminderText.interviewTomorrow => (title: l.nIvTomorrowTitle(name), body: l.nIvTomorrowBody),
    ReminderText.interviewToday => (title: l.nIvTodayTitle(name), body: l.nIvTodayBody),
    ReminderText.interviewAnswer => (title: l.nIvAnswerTitle(name), body: l.nIvAnswerBody),
    ReminderText.backup => (title: l.nBackupTitle, body: l.nBackupBody),
    ReminderText.waterMissing => (title: l.nWaterTitle, body: l.nWaterBody),
    ReminderText.challengeAsk => (title: l.nChallengeAskTitle(name), body: l.nChallengeAskBody),
    ReminderText.challengeKept => (
        title: l.nChallengeKeptTitle(name),
        body: l.nChallengeKeptBody(r.challenge!.days)
      ),
    ReminderText.challengeMissed => (
        title: l.nChallengeMissedTitle(name),
        body: l.nChallengeMissedBody(keptDays(r.challenge!), r.challenge!.days)
      ),
    ReminderText.challengeOpen => (
        title: l.nChallengeOpenTitle(name),
        body: l.nChallengeOpenBody(l.daysCount(unansweredDays(r.challenge!)))
      ),
  };
}

/// A month before the 31st is the 30th, so the date cannot be derived from it.
Day? _eventDay(Reminder r, AppData d) {
  if (r.goalId == 'thesis') {
    return r.name == null ? d.thesis.defence : d.thesis.endOf(r.name == 'TCC1' ? 1 : 2);
  }
  if (r.goalId != null && r.name == null) return d.goal(r.goalId!).due;
  final at = Day.fromDateTime(r.at);
  for (final race in d.races) {
    if (race.name == r.name && race.day.addMonths(-1) == at) return race.day;
  }
  return null;
}
