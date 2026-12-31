import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_test/flutter_test.dart';
import 'package:minha_app/domain/day.dart';
import 'package:minha_app/domain/models.dart';
import 'package:minha_app/domain/progress.dart';
import 'package:minha_app/domain/reminders.dart';
import 'package:minha_app/domain/requests.dart';
import 'package:minha_app/notifications/notification_service.dart';
import 'package:minha_app/notifications/reminder_copy.dart';

import 'helpers.dart';

const _march = Day(2027, 3, 31);
AppData _passed() => readyData().copyWith(exams: {
      'physics1': const ExamRecord(exam: 12, photos: ['a']),
      'physics2': const ExamRecord(exam: 7, resit: 12, resitDate: Day(2027, 3, 10), photos: ['b']),
    });

void main() {
  testWidgets('before 2027 a record can be dated today and saved', (t) async {
    final a = await pumpApp(t, today: const Day(2026, 12, 31));
    await tapText(t, 'Diário');
    await tapText(t, 'Dancei');
    await tapText(t, 'Quinta-feira, 31 de dezembro');
    await tapText(t, 'OK');
    await tapText(t, 'Guardar');
    expect(a.store.data.diary.single.day, const Day(2026, 12, 31));
  });

  testWidgets('correcting a failed grade keeps the later stages', (t) async {
    final a = await pumpApp(t, data: _passed(), today: _march);
    a.store.setGrade('physics2', ExamStage.exam, 8);
    final r = a.store.data.exams['physics2']!;
    expect((r.exam, r.resit, r.resitDate, r.photos.length), (8, 12, const Day(2027, 3, 10), 1));
    a.store.setGrade('physics2', ExamStage.exam, 12);
    expect(a.store.data.exams['physics2']!.resit, isNull);
    expect(a.store.data.exams['physics2']!.photos, ['b']);
  });

  testWidgets('allowing notifications in the phone settings is noticed on return', (t) async {
    final a = await pumpApp(t);
    a.device.notifications = false;
    await tapText(t, 'Mais');
    await tapText(t, 'Definições');
    await tapText(t, 'Notificações');
    expect(find.textContaining('Bloqueadas'), findsOneWidget);
    a.device.notifications = true;
    for (final s in [AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      t.binding.handleAppLifecycleStateChanged(s);
    }
    await t.pumpAndSettle();
    expect(find.textContaining('Bloqueadas'), findsNothing);
    expect(a.device.asked, 1);
  });

  test('TCC phases are in the timeline and TCC1 is announced', () {
    final d = readyData();
    final days = [for (final x in yearDates(d)) if (x.goalId == 'thesis') x.day];
    expect(days, [const Day(2027, 2, 28), const Day(2027, 3, 1), const Day(2027, 7, 31)]);
    final r = buildReminders(d, DateTime(2027)).where((r) => r.goalId == 'thesis').toList();
    expect([for (final x in r) x.text],
        [for (var i = 0; i < 2; i++) ...[ReminderText.monthBefore, ReminderText.halfMonthBefore, ReminderText.askGrade]]);
    expect(reminderCopy(r.first, d).title, contains('TCC1'));
    expect(reminderCopy(r.first, d).body, contains('28 fev'));
  });

  testWidgets('a defence can be planned without a grade', (t) async {
    final a = await pumpApp(t, data: _passed(), today: _march);
    await openGoal(t, 'TCC com nota acima de 17');
    await tapText(t, 'Marcar a data');
    await tapText(t, 'Guardar');
    expect(a.store.data.thesis.defence, _march);
    expect(a.store.data.thesis.grade, isNull);
    expect(find.text('Dia da defesa: 31 mar'), findsOneWidget);
  });

  testWidgets('a recorded defence is not erased by one tap', (t) async {
    final a = await pumpApp(t, data: _passed(), today: _march);
    a.store.setDefence(defence: _march, grade: 18);
    await t.pumpAndSettle();
    await openGoal(t, 'TCC com nota acima de 17');
    await tapText(t, 'Ainda não defendi o meu TCC');
    expect(a.store.data.thesis.grade, 18);
    await tapText(t, 'Cancelar');
    expect(a.store.data.thesis.grade, 18);
  });

  testWidgets('the job start date can be corrected', (t) async {
    final a = await pumpApp(
      t,
      today: _march,
      data: readyData().copyWith(interviews: [
        const Interview(
          id: 'i', company: 'BAI', day: Day(2027, 2, 1), status: InterviewStatus.accepted, startedOn: Day(2027, 3, 1)),
      ]),
    );
    await openGoal(t, 'Trabalhar numa empresa grande');
    await tapText(t, 'Começaste a 1 mar');
    expect(find.text('Comecei no dia'), findsOneWidget);
    expect(a.store.data.interviews.single.startedOn, const Day(2027, 3, 1));
  });

  testWidgets('a quarterly review saves only what was answered', (t) async {
    final a = await pumpApp(t, today: _march);
    await tapText(t, 'Avalia o 1.º trimestre');
    await tapText(t, 'Guardar');
    expect(a.store.data.quarterScores, isEmpty);
  });

  testWidgets('editing keeps every decimal', (t) async {
    final a = await pumpApp(
      t,
      today: _march,
      data: readyData().copyWith(races: [const Race(id: 'r', name: 'Curta', day: Day(2027, 3, 7), km: 4.97)]),
    );
    await openGoal(t, 'Correr 5 km por mês');
    await tapText(t, 'Curta');
    await tapText(t, 'Guardar');
    expect(a.store.data.races.single.km, 4.97);
  });

  test('a weigh-in in 2028 does not change 2027', () {
    final d = readyData().copyWith(weighIns: [
      const WeighIn(id: 'a', day: Day(2027, 12, 31), kg: 80),
      const WeighIn(id: 'b', day: Day(2028, 1, 5), kg: 90),
    ]);
    expect(latestWeighIn(d)!.kg, 80);
  });

  test('a race reminder leads to the races', () {
    final d = readyData().copyWith(races: [const Race(id: 'r', name: 'Prova X', day: Day(2027, 5, 9), km: 5)]);
    final r = buildReminders(d, DateTime(2027, 5, 1)).firstWhere((r) => r.name == 'Prova X');
    expect(payloadFor(r), 'today|monthly_race');
    expect(reminderCopy(r, d).title, contains('Prova X'));
  });

  testWidgets('the week moves on when the app wakes the next day', (t) async {
    var today = const Day(2027, 3, 8);
    final a = await pumpApp(t, clock: () => today);
    await tapText(t, 'Semana');
    today = const Day(2027, 3, 9);
    for (final s in [AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      t.binding.handleAppLifecycleStateChanged(s);
    }
    await t.pumpAndSettle();
    await tapOn(t, find.byTooltip('Orar ao acordar, 9 mar'));
    expect(a.store.data.habits['pray_morning'], {today});
  });

  testWidgets('a closed year can still be read', (t) async {
    await pumpApp(
      t,
      today: const Day(2028, 2, 1),
      data: readyData().copyWith(
        diary: [const DiaryEntry(id: 'd', day: Day(2027, 6, 5), type: DiaryType.dance, text: 'Kizomba')],
      ),
    );
    await tapText(t, 'Diário');
    await tapText(t, 'Kizomba');
    expect(find.text('Kizomba'), findsNWidgets(2));
    expect(find.text('Guardar'), findsNothing);
    expect(find.text('Apagar'), findsNothing);
  });
}
