import 'day.dart';
import 'insights.dart';
import 'models.dart';

/// Challenges stay inside the year the app is about.
const challengeLastDay = Day(2027, 12, 31);

enum ChallengeState {
  coming, active, kept, missed,

  /// Over, with days still to answer.
  unanswered;

  bool get over => this != coming && this != active;
}

Iterable<Day> _keptDays(Challenge c) => [
      for (final e in c.answers.entries)
        if (e.value && c.includes(e.key)) e.key,
    ];

int keptDays(Challenge c) => _keptDays(c).length;

int unansweredDays(Challenge c) => c.days - c.answers.keys.where(c.includes).length;

ChallengeState challengeState(Challenge c, Day today) {
  if (today.isBefore(c.start)) return ChallengeState.coming;
  final over = today.isAfter(c.end) || (today == c.end && c.answers.containsKey(c.end));
  return over ? challengeResult(c) : ChallengeState.active;
}

/// How it ends with the answers given so far.
ChallengeState challengeResult(Challenge c) => unansweredDays(c) > 0
    ? ChallengeState.unanswered
    : keptDays(c) == c.days
        ? ChallengeState.kept
        : ChallengeState.missed;

int challengeStreak(Challenge c, Day today) =>
    streak(_keptDays(c).toSet(), today.isAfter(c.end) ? c.end : today);

int bestStreak(Challenge c) {
  var best = 0, run = 0;
  for (var i = 0; i < c.days; i++) {
    run = c.answers[c.start.addDays(i)] == true ? run + 1 : 0;
    if (run > best) best = run;
  }
  return best;
}

/// The day extra time is counted from, so that it is never already spent.
Day extensionBase(Challenge c, Day today) {
  final yesterday = today.addDays(-1);
  return c.end.isBefore(yesterday) ? yesterday : c.end;
}
