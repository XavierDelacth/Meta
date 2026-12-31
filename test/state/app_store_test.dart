import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:minha_app/data/json_store.dart';
import 'package:minha_app/data/photo_store.dart';
import 'package:minha_app/domain/day.dart';
import 'package:minha_app/domain/models.dart';
import 'package:minha_app/domain/progress.dart';
import 'package:minha_app/domain/seed.dart';
import 'package:minha_app/state/app_store.dart';

void main() {
  late Directory dir;
  late PhotoStore photos;
  late AppStore s;
  var today = const Day(2027, 3, 10);

  setUp(() async {
    today = const Day(2027, 3, 10);
    dir = Directory.systemTemp.createTempSync('meu2027');
    photos = PhotoStore(Directory('${dir.path}/photos'));
    s = AppStore(json: JsonStore(dir), photos: photos, today: () => today);
    await s.init();
  });
  tearDown(() async {
    await s.flush();
    dir.deleteSync(recursive: true);
  });
  Future<String> photo() => photos.add(File('${dir.path}/src.jpg')..writeAsBytesSync([1]));
  Future<bool> gone(String name) async {
    await s.flush();
    return !photos.file(name).existsSync();
  }

  test('starts from the 2027 goals', () => expect(s.data.goals.length, seedData().goals.length));
  test('changes are on disk after flush', () async {
    s.setStartKg(120);
    await s.flush();
    expect((await JsonStore(dir).load())!.startKg, 120);
  });

  test('habits: past days yes, future or other years no', () {
    s.toggleHabit('bible', const Day(2027, 1, 1));
    expect(s.data.habits['bible'], {const Day(2027, 1, 1)});
    s.toggleHabit('bible', const Day(2027, 1, 1));
    expect(s.data.habits['bible'], isEmpty);
    expect(() => s.toggleHabit('bible', const Day(2027, 3, 11)), throwsArgumentError);
    expect(() => s.toggleHabit('bible', const Day(2026, 12, 31)), throwsArgumentError);
  });

  test('impossible values are refused', () {
    expect(() => s.setGrade('physics2', ExamStage.exam, -1), throwsArgumentError);
    expect(() => s.setGrade('physics2', ExamStage.exam, 20.1), throwsArgumentError);
    expect(() => s.setPercent('excel', 101), throwsArgumentError);
    expect(() => s.setStartKg(0), throwsArgumentError);
    expect(() => s.setThesisReview(1, const ThesisReview(own: 11)), throwsArgumentError);
    expect(() => s.setQuarterScore('dance', 1, 101), throwsArgumentError);
    expect(() => s.setBook('book1', const BookProgress(read: 11, total: 10)), throwsArgumentError);
    expect(
      () => s.saveDiary(DiaryEntry(id: 'x', day: today, type: DiaryType.clothing, rating: 11)),
      throwsArgumentError,
    );
    expect(
      () => s.saveDiary(DiaryEntry(id: 'x', day: today.addDays(1), type: DiaryType.dance)),
      throwsArgumentError,
    );
  });

  test('correcting the exam grade clears later stages', () {
    s.setGrade('physics2', ExamStage.exam, 5);
    s.setGrade('physics2', ExamStage.resit, 5);
    s.setGrade('physics2', ExamStage.special, 5);
    s.setGrade('physics2', ExamStage.exam, 12);
    final r = s.data.exams['physics2']!;
    expect((r.exam, r.resit, r.special), (12, null, null));
  });
  test('postponing asks again in 3 days; a grade clears it', () {
    s.postponeGrade('physics2');
    expect(s.data.exams['physics2']!.askAgainOn, const Day(2027, 3, 13));
    s.setGrade('physics2', ExamStage.exam, 5);
    expect(s.data.exams['physics2']!.askAgainOn, isNull);
  });
  test('exam photos: only when passed, at most two, removed if the grade falls', () async {
    expect(() => s.addExamPhoto('physics2', 'a'), throwsStateError);
    s.setGrade('physics2', ExamStage.exam, 12);
    final a = await photo(), b = await photo();
    s.addExamPhoto('physics2', a);
    s.addExamPhoto('physics2', b);
    expect(() => s.addExamPhoto('physics2', 'c'), throwsArgumentError);
    s.removeExamPhoto('physics2', b);
    expect(await gone(b), isTrue);
    s.setGrade('physics2', ExamStage.exam, 8);
    expect(s.data.exams['physics2']!.photos, isEmpty);
    expect(await gone(a), isTrue);
  });

  test('defence is locked until both courses pass', () {
    s.setGrade('physics2', ExamStage.exam, 12);
    expect(() => s.setDefence(defence: today, grade: 18), throwsStateError);
    s.setGrade('physics1', ExamStage.exam, 12);
    s.setDefence(defence: today, grade: 18);
    expect(s.data.thesis.grade, 18);
    s.setThesisReview(1, const ThesisReview(own: 8));
    s.setNotDefended();
    expect((s.data.thesis.grade, s.data.thesis.defence, s.data.thesis.notDefended), (null, null, true));
    expect(s.data.thesis.reviews[1]!.own, 8);
  });

  test('weights must total 100%', () {
    expect(() => s.setWeights({'bible': 400}), throwsArgumentError);
    expect(s.data.goal('bible').weight, 500);
    s.setWeights({'bible': 400, 'job': 1300});
    expect(s.data.goal('job').weight, 1300);
    expect(() => s.setWeights({'bible': -100, 'job': 1800}), throwsArgumentError);
  });

  test('photos no longer used are deleted', () async {
    final a = await photo(), b = await photo(), c = await photo();
    s.complete('angotic', today, a);
    s.complete('angotic', today, b);
    expect(await gone(a), isTrue);
    expect(await gone(b), isFalse);
    s.reopen('angotic');
    expect(await gone(b), isTrue);
    s.saveDiary(DiaryEntry(id: 'd', day: today, type: DiaryType.dance, photo: c));
    s.deleteDiary('d');
    expect(await gone(c), isTrue);
  });

  test('one weigh-in per day', () {
    s.saveWeighIn(WeighIn(id: '1', day: today, kg: 100));
    s.saveWeighIn(WeighIn(id: '2', day: today, kg: 99));
    expect(s.data.weighIns.single.kg, 99);
  });

  test('records count as activity, settings do not', () {
    s.updateSettings(s.data.settings.copyWith(theme: 'green'));
    expect(s.data.lastActivity, isNull);
    s.toggleHabit('bible', today);
    expect(s.data.lastActivity, today);
  });

  test('after 15 January 2028 only settings change', () {
    today = const Day(2028, 1, 16);
    expect(s.readOnly, isTrue);
    expect(() => s.setPercent('excel', 10), throwsStateError);
    s.updateSettings(s.data.settings.copyWith(language: 'en'));
    expect(s.data.settings.language, 'en');
  });
}
