import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:minha_app/domain/day.dart';
import 'package:minha_app/domain/models.dart';
import 'package:minha_app/domain/progress.dart';
import 'package:minha_app/domain/reminders.dart';
import 'package:minha_app/domain/requests.dart';
import 'package:minha_app/notifications/reminder_copy.dart';

import 'helpers.dart';

AppData _grades(double? one, double? two, {double review = 0}) {
  final d = readyData();
  return d.copyWith(
    thesis: d.thesis.copyWith(
      grade1: one,
      grade2: two,
      reviews: review == 0 ? null : {for (var q = 1; q <= 4; q++) q: ThesisReview(own: review.round())},
    ),
  );
}

double _points(AppData d) => goalPoints(d, d.goal('thesis'));
List<int?> _asked(AppData d, Day today) =>
    [for (final r in pendingRequests(d, today)) if (r.kind == RequestKind.thesisGrade) r.number];

void main() {
  setUpAll(initializeDateFormatting);

  test('the average of both grades decides the points', () {
    expect(_grades(18, 17).thesis.average, 17.5);
    expect(_grades(18, null).thesis.average, isNull);
    expect(_points(_grades(18, 17)), 6);
    expect(_points(_grades(18, 16)), 4.5); // exactly 17 is not above 17
    expect(_points(_grades(18, 16, review: 9)), closeTo(5.4, 1e-9));
    expect(_points(_grades(9, 9, review: 5)), 3);
    expect(_points(_grades(19, null)), 0);
  });

  test('data saved before these grades existed still opens', () {
    final j = readyData().thesis.toJson()
      ..removeWhere((k, _) => ['phase2End', 'grade1', 'grade2', 'askAgain1', 'askAgain2'].contains(k));
    final t = ThesisRecord.fromJson(j);
    expect((t.phase2End, t.grade1), (const Day(2027, 7, 31), null));
    final full = _grades(15, 18.5).thesis;
    expect(ThesisRecord.fromJson(full.toJson()).average, full.average);
  });

  test('asked at the end of February and of July', () {
    final d = readyData();
    expect(_asked(d, const Day(2027, 2, 27)), isEmpty);
    expect(_asked(d, const Day(2027, 2, 28)), [1]);
    expect(_asked(_grades(15, null), const Day(2027, 7, 30)), isEmpty);
    expect(_asked(_grades(15, null), const Day(2027, 7, 31)), [2]);
    final r = buildReminders(d, DateTime(2027)).where((r) => r.goalId == 'thesis').toList();
    expect([for (final x in r) if (x.text == ReminderText.askGrade) Day.fromDateTime(x.at)],
        [const Day(2027, 2, 28), const Day(2027, 7, 31)]);
    expect(reminderCopy(r.last, d).title, 'Já saiu a nota de TCC2?');
    expect(yearDates(d).where((x) => x.goalId == 'thesis').last.day, const Day(2027, 7, 31));
  });

  testWidgets('answered from Home, with the average on the TCC page', (t) async {
    final a = await pumpApp(t, today: const Day(2027, 7, 31), data: _grades(18, null));
    await tapText(t, 'Que nota final tiveste a TCC2?');
    await type(t, 'Nota', '25');
    await tapText(t, 'Guardar');
    expect(find.text('Escreve uma nota entre 0 e 20.'), findsOneWidget);
    await type(t, 'Nota', '17,5');
    await tapText(t, 'Guardar');
    expect(a.store.data.thesis.grade2, 17.5);
    expect(find.text('Que nota final tiveste a TCC2?'), findsNothing);
    await openGoal(t, 'TCC com nota acima de 17');
    expect(find.text('17,75 valores'), findsOneWidget);
    expect(find.text('6 de 6%'), findsOneWidget);
  });

  testWidgets('not out yet asks again in 3 days', (t) async {
    final a = await pumpApp(t, today: const Day(2027, 2, 28));
    await openGoal(t, 'TCC com nota acima de 17');
    await tapText(t, 'Ainda não saiu');
    expect(_asked(a.store.data, const Day(2027, 3, 2)), isEmpty);
    expect(_asked(a.store.data, const Day(2027, 3, 3)), [1]);
    expect(find.text('Volto a perguntar a 3 mar'), findsOneWidget);
  });

  testWidgets('a planned or erased defence keeps the grades', (t) async {
    final a = await pumpApp(t, today: const Day(2027, 8, 1), data: _grades(18, 17));
    a.store.setNotDefended();
    expect(a.store.data.thesis.average, 17.5);
    expect(a.store.data.thesis.phase2End, const Day(2027, 7, 31));
  });
}
