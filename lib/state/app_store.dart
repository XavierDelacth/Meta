import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/json_store.dart';
import '../data/photo_store.dart';
import '../domain/challenges.dart';
import '../domain/day.dart';
import '../domain/models.dart';
import '../domain/progress.dart';
import '../domain/seed.dart';

/// The app's data and every way it can change.
class AppStore extends ChangeNotifier {
  AppStore({required this.json, required this.photos, required this.today, this.onChanged});

  final JsonStore json;
  final PhotoStore photos;
  final Day Function() today;
  void Function(AppData)? onChanged;

  AppData _data = seedData();
  Future<void> _pending = Future.value();

  /// Saved data exists but could not be read. Nothing is shown or written
  /// until a copy is restored.
  bool unreadable = false;

  /// Set when the last save failed, so the screen can say so.
  Object? saveError;

  AppData get data => _data;
  bool get readOnly => isClosed(today());

  /// Throws [FormatException] if saved data exists but cannot be read.
  Future<void> init() async {
    _data = await json.load() ?? seedData();
    notifyListeners();
  }

  Future<void> flush() async {
    Future<void> seen;
    do {
      seen = _pending;
      await seen;
    } while (!identical(seen, _pending));
  }

  void _set(AppData next) {
    final unused = _data.photoNames.difference(next.photoNames);
    _data = next;
    notifyListeners();
    onChanged?.call(next);
    final save = json.save(next);
    _pending = Future.wait([_pending, _finish(save, unused)]);
  }

  Future<void> _finish(Future<void> save, Set<String> unused) async {
    try {
      await save;
      if (saveError != null) {
        saveError = null;
        notifyListeners();
      }
      for (final name in unused) {
        if (!_data.photoNames.contains(name)) await photos.delete(name);
      }
    } catch (e) {
      saveError = e;
      notifyListeners();
    }
  }

  void _record(AppData next) {
    _open();
    _set(next.copyWith(lastActivity: today()));
  }

  void _open() {
    if (readOnly) throw StateError('2027 is closed');
  }

  static void _check(bool ok, String what) {
    if (!ok) throw ArgumentError(what);
  }

  static void _score(int? v) => _check(v == null || (v >= 0 && v <= 10), 'score');
  void _past(Day d) => _check(!d.isAfter(today()), 'future date');

  static List<T> _put<T>(List<T> list, T item, bool Function(T) same) => [
        for (final x in list)
          if (!same(x)) x,
        item,
      ];

  // Habits

  void toggleHabit(String goalId, Day day) {
    _past(day);
    _check(day.year == 2027, 'year');
    final marks = {...?_data.habits[goalId]};
    if (!marks.remove(day)) marks.add(day);
    _record(_data.copyWith(habits: {..._data.habits, goalId: marks}));
  }

  // Courses

  void _exam(String goalId, ExamRecord r) {
    final passed = examStage(r) == ExamStage.passed;
    final clean = passed || r.photos.isEmpty
        ? r
        : ExamRecord(
            exam: r.exam, resit: r.resit, special: r.special, resitDate: r.resitDate, askAgainOn: r.askAgainOn);
    _record(_data.copyWith(exams: {..._data.exams, goalId: clean}));
  }

  void setGrade(String goalId, ExamStage stage, double grade) {
    _check(grade >= 0 && grade <= 20, 'grade');
    final r = _data.exams[goalId] ?? const ExamRecord();
    _exam(
      goalId,
      switch (stage) {
        // A corrected grade that still fails keeps what came after it.
        ExamStage.exam when grade < passGrade && r.exam != null && r.exam! < passGrade => ExamRecord(
            exam: grade, resitDate: r.resitDate, resit: r.resit, special: r.special, photos: r.photos),
        ExamStage.exam => ExamRecord(exam: grade, photos: r.photos),
        ExamStage.resit => ExamRecord(
            exam: r.exam,
            resitDate: r.resitDate,
            resit: grade,
            special: grade < passGrade ? r.special : null,
            photos: r.photos),
        ExamStage.special => ExamRecord(
            exam: r.exam, resitDate: r.resitDate, resit: r.resit, special: grade, photos: r.photos),
        _ => throw ArgumentError('stage'),
      },
    );
  }

  void postponeGrade(String goalId) => _examDates(goalId, askAgainOn: today().addDays(3));

  void setResitDate(String goalId, Day day) => _examDates(goalId, resitDate: day);

  void _examDates(String goalId, {Day? resitDate, Day? askAgainOn}) {
    final r = _data.exams[goalId] ?? const ExamRecord();
    _exam(
      goalId,
      ExamRecord(
        exam: r.exam,
        resit: r.resit,
        special: r.special,
        resitDate: resitDate ?? r.resitDate,
        // A new resit date restarts the question from that date.
        askAgainOn: askAgainOn,
        photos: r.photos,
      ),
    );
  }

  void addExamPhoto(String goalId, String photo) {
    final r = _data.exams[goalId];
    if (examStage(r) != ExamStage.passed) throw StateError('Course not passed');
    _check(r!.photos.length < 2, 'photos');
    _examPhotos(goalId, r, [...r.photos, photo]);
  }

  void removeExamPhoto(String goalId, String photo) {
    final r = _data.exams[goalId]!;
    _examPhotos(goalId, r, [...r.photos]..remove(photo));
  }

  void _examPhotos(String goalId, ExamRecord r, List<String> photos) => _exam(
        goalId,
        ExamRecord(exam: r.exam, resit: r.resit, special: r.special, resitDate: r.resitDate, photos: photos),
      );

  // Thesis

  void setThesisReview(int quarter, ThesisReview r) {
    _score(r.own);
    _score(r.tutor);
    _score(r.professor);
    _record(_data.copyWith(thesis: _data.thesis.copyWith(reviews: {..._data.thesis.reviews, quarter: r})));
  }

  void setThesisPhases(Day phase1End, Day phase2Start, Day phase2End) {
    _check(phase1End.isBefore(phase2Start) && phase2Start.isBefore(phase2End), 'phases');
    _record(_data.copyWith(
      thesis: _data.thesis.copyWith(phase1End: phase1End, phase2Start: phase2Start, phase2End: phase2End),
    ));
  }

  /// [part] is 1 for TCC1 and 2 for TCC2.
  void setThesisGrade(int part, double grade) {
    _check(grade >= 0 && grade <= 20, 'grade');
    _record(_data.copyWith(
      thesis: _data.thesis.copyWith(grade1: part == 1 ? grade : null, grade2: part == 2 ? grade : null),
    ));
  }

  void postponeThesisGrade(int part) {
    final day = today().addDays(3);
    _record(_data.copyWith(
      thesis: _data.thesis.copyWith(askAgain1: part == 1 ? day : null, askAgain2: part == 2 ? day : null),
    ));
  }

  void setDefence({required Day defence, double? grade}) {
    if (!defenceUnlocked(_data)) throw StateError('Courses not passed');
    _check(grade == null || (grade >= 0 && grade <= 20), 'grade');
    _thesis(notDefended: false, defence: defence, grade: grade);
  }

  void setNotDefended() => _thesis(notDefended: true);

  void _thesis({required bool notDefended, Day? defence, double? grade}) => _record(_data.copyWith(
        thesis: _data.thesis.withDefence(notDefended: notDefended, defence: defence, grade: grade),
      ));

  // Health

  void setStartKg(double kg) {
    _check(kg > 0 && kg < 500, 'kg');
    _record(_data.copyWith(startKg: kg));
  }

  void saveWeighIn(WeighIn w) {
    _past(w.day);
    _check(w.kg > 0 && w.kg < 500, 'kg');
    _record(_data.copyWith(weighIns: _put(_data.weighIns, w, (x) => x.id == w.id || x.day == w.day)));
  }

  void deleteWeighIn(String id) =>
      _record(_data.copyWith(weighIns: [..._data.weighIns]..removeWhere((x) => x.id == id)));

  /// The day's whole amount; 0 clears it. Not activity: a daily glass of water
  /// must not silence the report reminder.
  void setWater(Day day, int ml) {
    _open();
    _past(day);
    _check(day.year == 2027, 'year');
    _check(ml >= 0 && ml <= maxWaterMl, 'ml');
    final water = {..._data.water};
    ml == 0 ? water.remove(day) : water[day] = ml;
    _set(_data.copyWith(water: water));
  }

  // Challenges. Like water, they do not silence the report reminder.

  void saveChallenge(Challenge c) {
    _open();
    _check(c.name.trim().isNotEmpty, 'name');
    _check(c.start.year == 2027 && !c.end.isBefore(c.start) && !c.end.isAfter(challengeLastDay), 'period');
    _set(_data.copyWith(challenges: _put(_data.challenges, c, (x) => x.id == c.id)));
  }

  /// Null takes the answer back.
  void answerChallenge(String id, Day day, bool? kept) {
    _past(day);
    final c = _data.challenges.firstWhere((x) => x.id == id);
    _check(c.includes(day), 'period');
    final answers = {...c.answers};
    kept == null ? answers.remove(day) : answers[day] = kept;
    saveChallenge(c.copyWith(answers: answers));
  }

  void extendChallenge(String id, Day end) =>
      saveChallenge(_data.challenges.firstWhere((x) => x.id == id).copyWith(end: end));

  void deleteChallenge(String id) {
    _open();
    _set(_data.copyWith(challenges: [..._data.challenges]..removeWhere((x) => x.id == id)));
  }

  // Diary

  void saveDiary(DiaryEntry e) {
    _past(e.day);
    _score(e.rating);
    _record(_data.copyWith(diary: _put(_data.diary, e, (x) => x.id == e.id)));
  }

  void deleteDiary(String id) =>
      _record(_data.copyWith(diary: [..._data.diary]..removeWhere((x) => x.id == id)));

  void setQuarterScore(String goalId, int quarter, int percent) {
    _check(percent >= 0 && percent <= 100, 'percent');
    _record(_data.copyWith(quarterScores: {
      ..._data.quarterScores,
      goalId: {...?_data.quarterScores[goalId], quarter: percent},
    }));
  }

  // English and job

  void setEnglishStart(EnglishLevel l) => _record(_data.copyWith(englishStart: l));

  void setEnglishReview(int quarter, EnglishReview r) =>
      _record(_data.copyWith(englishReviews: {..._data.englishReviews, quarter: r}));

  void saveInterview(Interview i) {
    _score(i.rating);
    _record(_data.copyWith(interviews: _put(_data.interviews, i, (x) => x.id == i.id)));
  }

  void deleteInterview(String id) =>
      _record(_data.copyWith(interviews: [..._data.interviews]..removeWhere((x) => x.id == id)));

  // Races, courses, books, photos

  void saveRace(Race r) {
    _check(r.km > 0, 'km');
    _check(r.photo == null || !r.day.isAfter(today()), 'future date');
    _record(_data.copyWith(races: _put(_data.races, r, (x) => x.id == r.id)));
  }

  void deleteRace(String id) =>
      _record(_data.copyWith(races: [..._data.races]..removeWhere((x) => x.id == id)));

  void saveAchievement(Achievement a) {
    _past(a.day);
    _check(a.name.trim().isNotEmpty, 'name');
    _record(_data.copyWith(achievements: _put(_data.achievements, a, (x) => x.id == a.id)));
  }

  void deleteAchievement(String id) =>
      _record(_data.copyWith(achievements: [..._data.achievements]..removeWhere((x) => x.id == id)));

  void setPercent(String goalId, int percent) {
    _check(percent >= 0 && percent <= 100, 'percent');
    _record(_data.copyWith(percents: {..._data.percents, goalId: percent}));
  }

  void setBook(String goalId, BookProgress b) {
    _check(b.total >= 0 && b.read >= 0 && b.read <= b.total, 'pages');
    _record(_data.copyWith(books: {..._data.books, goalId: b}));
  }

  void complete(String goalId, Day day, String photo) {
    _past(day);
    _record(_data.copyWith(completions: {..._data.completions, goalId: Completion(day: day, photo: photo)}));
  }

  void reopen(String goalId) =>
      _record(_data.copyWith(completions: {..._data.completions}..remove(goalId)));

  // Week

  void saveTask(WeekTask t) => _record(_data.copyWith(tasks: _put(_data.tasks, t, (x) => x.id == t.id)));

  void deleteTask(String id) =>
      _record(_data.copyWith(tasks: [..._data.tasks]..removeWhere((x) => x.id == id)));

  // Goals and settings

  void updateGoal(Goal g) {
    _open();
    _check(g.weight == _data.goal(g.id).weight, 'weight');
    _set(_data.copyWith(goals: [for (final x in _data.goals) x.id == g.id ? g : x]));
  }

  /// Starts without weight, so the other goals still total 100%.
  void addCourse({required String name, String? url, required Day start, required Day due}) =>
      _add('course', Area.courses, GoalKind.percent, name, start, due, url: url);

  void addBook({required String name, int pages = 0, required Day start, required Day due}) =>
      _add('book', Area.books, GoalKind.book, name, start, due, pages: pages);

  void _add(String prefix, Area area, GoalKind kind, String name, Day start, Day due,
      {String? url, int pages = 0}) {
    _check(name.trim().isNotEmpty, 'name');
    _check(pages >= 0, 'pages');
    final id = '$prefix-${newId()}';
    _record(_data.copyWith(
      goals: [
        ..._data.goals,
        Goal(
          id: id,
          area: area,
          kind: kind,
          titlePt: name,
          titleEn: name,
          weight: 0,
          start: start,
          due: due,
          url: url,
        ),
      ],
      books: pages == 0 ? null : {..._data.books, id: BookProgress(read: 0, total: pages)},
    ));
  }

  void deleteGoal(String id) {
    final g = _data.goal(id);
    if (!g.added || g.weight != 0) throw StateError('Goal cannot be deleted');
    _record(_data.copyWith(
      goals: [..._data.goals]..removeWhere((x) => x.id == id),
      percents: {..._data.percents}..remove(id),
      books: {..._data.books}..remove(id),
      completions: {..._data.completions}..remove(id),
      tasks: [
        for (final t in _data.tasks)
          t.goalId == id ? WeekTask(id: t.id, text: t.text, day: t.day, done: t.done) : t,
      ],
    ));
  }

  void setWeights(Map<String, int> weights) {
    _open();
    final goals = [for (final g in _data.goals) g.copyWith(weight: weights[g.id])];
    _check(goals.every((g) => g.weight >= 0), 'weight');
    _check(goals.fold(0, (s, g) => s + g.weight) == AppData.totalWeight, 'total');
    _set(_data.copyWith(goals: goals));
  }

  void updateSettings(Settings s) => _set(_data.copyWith(settings: s));

  /// Used by a restored backup, which has already placed its own photos.
  Future<void> replaceAll(AppData d) async {
    await flush();
    await json.save(d);
    _data = d;
    saveError = null;
    unreadable = false;
    notifyListeners();
    onChanged?.call(d);
  }
}
