import 'dart:math';

import 'day.dart';
import 'models.dart';

const passGrade = 9.5;
const thesisTarget = 17.0;
const targetLossKg = 40.0;
const minRaceKm = 5.0;
const closingDay = Day(2028, 1, 15);

enum ExamStage { exam, resit, special, passed, failed }

enum ThesisPhase { tcc1, tcc2 }

ExamStage examStage(ExamRecord? r) {
  bool pass(double g) => g >= passGrade;
  if (r?.exam == null) return ExamStage.exam;
  if (pass(r!.exam!)) return ExamStage.passed;
  if (r.resit == null) return ExamStage.resit;
  if (pass(r.resit!)) return ExamStage.passed;
  if (r.special == null) return ExamStage.special;
  return pass(r.special!) ? ExamStage.passed : ExamStage.failed;
}

bool defenceUnlocked(AppData d) => d.goals
    .where((g) => g.kind == GoalKind.course)
    .every((g) => examStage(d.exams[g.id]) == ExamStage.passed);

ThesisPhase thesisPhase(AppData d, Day today) =>
    today.isBefore(d.thesis.phase2Start) ? ThesisPhase.tcc1 : ThesisPhase.tcc2;

/// The latest that still belongs to the goal's year.
WeighIn? latestWeighIn(AppData d) {
  final all = d.weighIns.where((w) => w.day.year <= 2027);
  return all.isEmpty ? null : all.reduce((a, b) => b.day.isBefore(a.day) ? a : b);
}

bool raceCounts(Race r) => r.day.year == 2027 && r.km >= minRaceKm && r.photo != null;

/// Achieved share of one goal, 0..1.
double goalFraction(AppData d, Goal g) {
  final f = switch (g.kind) {
    GoalKind.course => _course(d.exams[g.id]),
    GoalKind.thesis => _thesis(d),
    GoalKind.weight => _weight(d),
    GoalKind.english => _english(d),
    GoalKind.quarterly => _sum(d.quarterScores[g.id]?.values) / 400,
    GoalKind.habit => (d.habits[g.id]?.where((x) => x.year == 2027).length ?? 0) / 365,
    GoalKind.job => _job(d),
    GoalKind.percent => (d.percents[g.id] ?? 0) / 100,
    GoalKind.book => _book(d.books[g.id]),
    GoalKind.monthlyRace =>
      d.races.where(raceCounts).map((r) => r.day.month).toSet().length / 12,
    GoalKind.photo => d.completions.containsKey(g.id) ? 1.0 : 0.0,
  };
  return f.clamp(0.0, 1.0).toDouble();
}

double _sum(Iterable<int>? v) => (v ?? const []).fold(0.0, (a, b) => a + b);

double _course(ExamRecord? r) =>
    examStage(r) == ExamStage.passed && r!.photos.isNotEmpty ? 1 : 0;

double _thesis(AppData d) {
  final t = d.thesis;
  final reviews = t.reviews.values.fold(0.0, (s, r) => s + r.average) / 40;
  final defended = t.defence?.year == 2027 && defenceUnlocked(d);
  // The average of TCC1 and TCC2, or the defence if it went better.
  final grade = max(t.average ?? 0, defended ? t.grade ?? 0 : 0);
  if (grade > thesisTarget) return 1;
  return grade >= passGrade ? max(0.75, reviews) : reviews;
}

double _weight(AppData d) {
  final last = latestWeighIn(d);
  if (d.startKg == null || last == null) return 0;
  return (d.startKg! - last.kg) / targetLossKg;
}

double _english(AppData d) {
  final start = d.englishStart;
  if (start == null) return 0;
  final quarters = d.englishReviews.keys.toList()..sort();
  final now = quarters.isEmpty ? start : d.englishReviews[quarters.last]!.level;
  final steps = EnglishLevel.b2.index - start.index;
  return steps == 0 ? (now == EnglishLevel.b2 ? 1 : 0) : (now.index - start.index) / steps;
}

double _job(AppData d) => d.interviews.any(
      (i) => i.status == InterviewStatus.accepted && i.startedOn?.year == 2027,
    )
        ? 1
        : 0;

double _book(BookProgress? b) => b == null || b.total <= 0 ? 0 : b.read / b.total;

/// Percent points earned by one goal, for example 7.0.
double goalPoints(AppData d, Goal g) => goalFraction(d, g) * g.weight / 100;

double totalPercent(AppData d) => d.goals.fold(0.0, (s, g) => s + goalPoints(d, g));

double areaPercent(AppData d, Area a) =>
    d.goals.where((g) => g.area == a).fold(0.0, (s, g) => s + goalPoints(d, g));

double areaWeight(AppData d, Area a) =>
    d.goals.where((g) => g.area == a).fold(0, (s, g) => s + g.weight) / 100;

bool isClosed(Day today) => today.isAfter(closingDay);
