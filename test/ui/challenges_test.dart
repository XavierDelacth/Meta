import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:minha_app/domain/challenges.dart';
import 'package:minha_app/domain/day.dart';
import 'package:minha_app/domain/models.dart';
import 'package:minha_app/domain/progress.dart';
import 'package:minha_app/domain/reminders.dart';
import 'package:minha_app/notifications/notification_service.dart';
import 'package:minha_app/notifications/reminder_copy.dart';

import 'helpers.dart';

const _start = Day(2027, 5, 1);
const _end = Day(2027, 5, 10);

/// Ten days; [no] were failed and [open] never answered.
Challenge _ten({Set<int> no = const {}, Set<int> open = const {}}) => Challenge(
      id: 'c',
      name: 'Sem açúcar',
      start: _start,
      end: _end,
      answers: {
        for (var i = 1; i <= 10; i++)
          if (!open.contains(i)) Day(2027, 5, i): !no.contains(i),
      },
    );

AppData _with(Challenge c) => readyData().copyWith(challenges: [c]);

List<Reminder> _of(AppData d, DateTime now) =>
    [for (final r in buildReminders(d, now)) if (r.kind == ReminderKind.challenge) r];

void main() {
  setUpAll(initializeDateFormatting);

  test('data saved before challenges existed still opens; new data survives', () {
    final j = readyData().toJson()..remove('challenges');
    expect(AppData.fromJson(j).challenges, isEmpty);
    final c = _ten(no: {2}, open: {10});
    expect(AppData.fromJson(_with(c).toJson()).challenges.single.toJson(), c.toJson());
  });

  group('result', () {
    test('kept only when every day was', () {
      expect(challengeState(_ten(), _end), ChallengeState.kept);
      expect(challengeState(_ten(no: {4}), _end), ChallengeState.missed);
      expect(challengeState(_ten(open: {4}), _end), ChallengeState.unanswered);
    });
    test('the last day stays open until it is answered or over', () {
      final c = _ten(open: {10});
      expect(challengeState(c, _end), ChallengeState.active);
      expect(challengeState(c, _end.addDays(1)), ChallengeState.unanswered);
      expect(challengeState(c, _start.addDays(-1)), ChallengeState.coming);
    });
    test('days count only inside the period', () {
      final c = Challenge(id: 'c', name: 'x', start: _start, end: _start.addDays(1), answers: _ten().answers);
      expect((c.days, keptDays(c)), (2, 2));
    });
    test('sequence and best sequence', () {
      final c = _ten(no: {4}, open: {10});
      expect(challengeStreak(c, _end), 5);
      expect(bestStreak(c), 5);
      expect(bestStreak(_ten(no: {8})), 7);
    });
    test('more time counts from the end, or from today when it ended long ago', () {
      expect(extensionBase(_ten(), _end), _end);
      expect(extensionBase(_ten(), const Day(2027, 5, 20)), const Day(2027, 5, 19));
    });
  });

  group('reminders', () {
    test('every day at 21:00 while unanswered, then the result next morning', () {
      final c = _ten(open: {9, 10});
      final r = _of(_with(c), DateTime(2027, 5, 9, 12));
      expect(r.map((x) => x.at), [DateTime(2027, 5, 9, 21), DateTime(2027, 5, 10, 21), DateTime(2027, 5, 11, 8)]);
      expect(r.first.text, ReminderText.challengeAsk);
      expect(payloadFor(r.first), 'challengeAsk|c');
      expect(reminderCopy(r.first, _with(c)).title, contains('Sem açúcar'));
    });
    test('the result says whether it was kept', () {
      for (final (c, text, words) in [
        (_ten(), ReminderText.challengeKept, '10'),
        (_ten(no: {4, 5}), ReminderText.challengeMissed, '8 de 10'),
        (_ten(open: {3}), ReminderText.challengeOpen, '1 dia'),
      ]) {
        final r = _of(_with(c), DateTime(2027, 5, 10, 22)).single;
        expect((r.at, r.text), (DateTime(2027, 5, 11, 8), text));
        expect(reminderCopy(r, _with(c)).body, contains(words));
      }
    });
    test('a result on 1 January 2028 still arrives', () {
      final c = Challenge(id: 'c', name: 'x', start: _start, end: const Day(2027, 12, 31));
      expect(_of(_with(c), DateTime(2027, 12, 31, 22)).single.at, DateTime(2028, 1, 1, 8));
    });
    test('many long challenges never push other reminders out', () {
      final now = DateTime(2027, 1, 1, 7);
      final d = readyData().copyWith(challenges: [
        for (var i = 0; i < 5; i++)
          Challenge(id: '$i', name: '$i', start: const Day(2027, 1, 1), end: const Day(2027, 12, 31)),
      ]);
      bool daily(Reminder r) => r.text == ReminderText.challengeAsk || r.kind == ReminderKind.water;
      final all = buildReminders(d, now);
      expect(all.length, lessThanOrEqualTo(maxReminders));
      expect(all.where((r) => !daily(r) && r.kind != ReminderKind.challenge).length,
          buildReminders(readyData(), now).where((r) => !daily(r)).length);
      // The nearest days come first for all of them.
      expect(all.where((r) => daily(r) && r.at.isBefore(DateTime(2027, 1, 8))).length, 7 * 6);
    });
    test('can be switched off', () {
      final d = _with(_ten(open: {10})).copyWith(
          settings: const Settings(disabledReminders: {ReminderKind.challenge}));
      expect(_of(d, DateTime(2027, 5, 9, 12)), isEmpty);
    });
  });

  testWidgets('store refuses impossible periods and answers', (t) async {
    final s = (await pumpApp(t, today: const Day(2027, 5, 5))).store;
    Challenge c(Day a, Day b) => Challenge(id: 'c', name: 'x', start: a, end: b);
    expect(() => s.saveChallenge(c(_end, _start)), throwsArgumentError);
    expect(() => s.saveChallenge(c(_start, const Day(2028, 1, 1))), throwsArgumentError);
    s.saveChallenge(c(_start, _end));
    expect(() => s.answerChallenge('c', const Day(2027, 5, 6), true), throwsArgumentError);
    expect(() => s.answerChallenge('c', const Day(2027, 4, 30), true), throwsArgumentError);
    s.answerChallenge('c', _start, false);
    expect(s.data.challenges.single.answers, {_start: false});
    s.answerChallenge('c', _start, null);
    expect(s.data.challenges.single.answers, isEmpty);
    expect(s.data.lastActivity, isNull);
  });

  Future<void> openPage(WidgetTester t) async {
    await tapText(t, 'Mais');
    await tapText(t, 'Desafios');
  }

  testWidgets('created with a number of days', (t) async {
    final a = await pumpApp(t, today: _start);
    await openPage(t);
    await tapText(t, 'Novo desafio');
    await tapText(t, 'Guardar');
    expect(find.text('Escreve o nome do desafio.'), findsOneWidget);
    await type(t, 'O que queres cumprir?', 'Sem açúcar');
    await type(t, 'Quantos dias?', '0');
    await tapText(t, 'Guardar');
    expect(find.text('Escreve quantos dias, a partir de 1.'), findsOneWidget);
    await type(t, 'Quantos dias?', '400');
    await tapText(t, 'Guardar');
    expect(find.text('O desafio tem de acabar até 31 de dezembro de 2027.'), findsOneWidget);
    await type(t, 'Quantos dias?', '10');
    await tapText(t, 'Guardar');
    final c = a.store.data.challenges.single;
    expect((c.name, c.start, c.end), ('Sem açúcar', _start, _end));
    expect(totalPercent(a.store.data), 0);
  });

  testWidgets('created from one date to another', (t) async {
    final a = await pumpApp(t, today: _start);
    await openPage(t);
    await tapText(t, 'Novo desafio');
    await type(t, 'O que queres cumprir?', 'Sem açúcar');
    await tapText(t, 'Até uma data');
    await tapText(t, 'Fim');
    await t.tap(find.text('20').last);
    await t.pumpAndSettle();
    await tapText(t, 'OK');
    await tapText(t, 'Guardar');
    expect(a.store.data.challenges.single.end, const Day(2027, 5, 20));
  });

  testWidgets('answered from the notification, yesterday included', (t) async {
    final tapped = ValueNotifier<String?>(null);
    final a = await pumpApp(t, today: const Day(2027, 5, 9), data: _with(_ten(open: {8, 9, 10})), tapped: tapped);
    tapped.value = 'challengeAsk|c';
    await t.pumpAndSettle();
    expect(find.text('Ontem cumpriste?'), findsOneWidget);
    await tapOn(t, find.text('Não'));
    expect(a.store.data.challenges.single.answers[const Day(2027, 5, 8)], isFalse);
    expect(find.text('Ontem cumpriste?'), findsNothing);
    expect(find.text('Hoje cumpriste?'), findsOneWidget);
    await tapText(t, 'Sim');
    expect(a.store.data.challenges.single.answers[const Day(2027, 5, 9)], isTrue);
  });

  testWidgets('the last answer shows the result and offers more time', (t) async {
    final a = await pumpApp(t, today: _end, data: _with(_ten(open: {10})));
    await openPage(t);
    await tapText(t, 'Sem açúcar');
    expect(find.text('Queres continuar?'), findsNothing);
    await tapText(t, 'Sim');
    expect(find.text('Cumpriste o desafio!'), findsOneWidget);
    await tapText(t, '+1 mês');
    expect(a.store.data.challenges.single.end, const Day(2027, 6, 10));
    expect(a.store.data.challenges.single.answers.length, 10);
    expect(find.text('Queres continuar?'), findsNothing);
  });

  testWidgets('a failed challenge can go on to a chosen date', (t) async {
    final a = await pumpApp(t, today: const Day(2027, 5, 11), data: _with(_ten(no: {4})));
    await openPage(t);
    await tapText(t, 'Sem açúcar');
    expect(find.text('Não cumpriste todos os dias'), findsOneWidget);
    await tapText(t, 'Escolher data');
    await t.tap(find.text('25').last);
    await t.pumpAndSettle();
    await tapText(t, 'OK');
    expect(a.store.data.challenges.single.end, const Day(2027, 5, 25));
  });

  testWidgets('more time stops at the end of 2027', (t) async {
    final c = Challenge(id: 'c', name: 'Sem açúcar', start: const Day(2027, 12, 28), end: const Day(2027, 12, 29), answers: {
      const Day(2027, 12, 28): true,
      const Day(2027, 12, 29): true,
    });
    final a = await pumpApp(t, today: const Day(2027, 12, 29), data: _with(c));
    await openPage(t);
    await tapText(t, 'Sem açúcar');
    await tapText(t, '+7 dias');
    expect(a.store.data.challenges.single.end, const Day(2027, 12, 31));
  });

  testWidgets('a past day is corrected in the calendar', (t) async {
    final a = await pumpApp(t, today: const Day(2027, 5, 9), data: _with(_ten(open: {3, 9, 10})));
    await openPage(t);
    await tapText(t, 'Sem açúcar');
    await tapOn(t, find.text('3'));
    await tapOn(t, find.text('Não').last);
    await tapText(t, 'Guardar');
    expect(a.store.data.challenges.single.answers[const Day(2027, 5, 3)], isFalse);
  });

  testWidgets('home shows running challenges; small screens fit', (t) async {
    await pumpApp(t,
        today: const Day(2027, 5, 9), data: _with(_ten(open: {9, 10})), size: const Size(320, 640), textScale: 1.5);
    await reveal(t, 'Sem açúcar');
    expect(find.textContaining('Dia 9 de 10'), findsOneWidget);
    await tapText(t, 'Sem açúcar');
    expect(find.text('Hoje cumpriste?'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('edited and deleted', (t) async {
    final a = await pumpApp(t, today: const Day(2027, 5, 9), data: _with(_ten(open: {9, 10})));
    await openPage(t);
    await tapText(t, 'Sem açúcar');
    await tapOn(t, find.byTooltip('Editar'));
    await type(t, 'O que queres cumprir?', 'Sem doces');
    await tapText(t, 'Guardar');
    expect(a.store.data.challenges.single.name, 'Sem doces');
    expect(a.store.data.challenges.single.answers.length, 8);
    await tapOn(t, find.byTooltip('Editar'));
    await tapText(t, 'Apagar');
    await tapOn(t, find.text('Apagar').last);
    expect(a.store.data.challenges, isEmpty);
    expect(t.takeException(), isNull);
    expect(find.text('Novo desafio'), findsOneWidget);
  });
}
