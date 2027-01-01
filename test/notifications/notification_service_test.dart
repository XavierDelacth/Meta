import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:minha_app/domain/day.dart';
import 'package:minha_app/domain/models.dart';
import 'package:minha_app/domain/reminders.dart';
import 'package:minha_app/domain/seed.dart';
import 'package:minha_app/notifications/notification_service.dart';
import 'package:minha_app/notifications/reminder_copy.dart';

class FakeGateway implements NotificationGateway {
  final scheduled = <int, ({DateTime at, String title, String body, String payload})>{};
  bool allowed = true;
  Completer<void>? hold;

  @override
  Future<void> init(void Function(String) onTap) async {}
  @override
  Future<bool> requestPermission() async => allowed;
  @override
  Future<bool> isAllowed() async => allowed;
  @override
  Future<void> openSettings() async {}
  @override
  Future<void> cancelAll() async => scheduled.clear();
  @override
  Future<void> schedule(int id, DateTime at, String title, String body, String payload) async {
    await hold?.future;
    if (!allowed) throw Exception('denied');
    expect(scheduled.containsKey(id), isFalse, reason: 'ids must be unique');
    scheduled[id] = (at: at, title: title, body: body, payload: payload);
  }
  @override
  Future<void> showTest(String title, String body) async {}
}

void main() {
  late FakeGateway g;
  late NotificationService s;
  setUpAll(initializeDateFormatting);
  setUp(() {
    g = FakeGateway();
    s = NotificationService(g, now: () => DateTime(2027, 6, 1, 12));
  });

  test('schedules only what is still to come', () async {
    await s.sync(seedData());
    expect(g.scheduled, isNotEmpty);
    expect(g.scheduled.values.every((n) => n.at.isAfter(DateTime(2027, 6, 1, 12))), isTrue);
  });
  test('a second sync replaces the first', () async {
    await s.sync(seedData());
    final n = g.scheduled.length;
    await s.sync(seedData());
    expect(g.scheduled.length, n);
  });
  test('overlapping syncs end with the latest data', () async {
    g.hold = Completer();
    final a = s.sync(seedData());
    final b = s.sync(seedData().copyWith(settings: const Settings(language: 'en')));
    g.hold!.complete();
    await Future.wait([a, b]);
    expect(g.scheduled.values.map((n) => n.title), contains('What have you done these days?'));
    expect(g.scheduled.values.map((n) => n.title), isNot(contains('O que fizeste nestes dias?')));
  });
  test('refused permission does not break the app', () async {
    g.allowed = false;
    await s.sync(seedData());
  });
  test('every reminder has words in both languages', () {
    for (final lang in ['pt', 'en']) {
      final d = seedData().copyWith(settings: Settings(language: lang));
      for (final t in ReminderText.values) {
        final c = reminderCopy(
          Reminder(at: DateTime(2027, 5, 11, 8), kind: ReminderKind.datedGoal, text: t, goalId: 'angotic',
              challenge: const Challenge(id: 'c', name: 'x', start: Day(2027, 5, 1), end: Day(2027, 5, 9))), d);
        expect(c.title, isNotEmpty);
        expect(c.body, isNotEmpty);
      }
    }
  });
  test('copy names the event and its real date', () {
    final c = reminderCopy(
      Reminder(at: DateTime(2027, 5, 11, 8), kind: ReminderKind.datedGoal, text: ReminderText.monthBefore, goalId: 'angotic'),
      seedData(),
    );
    expect(c.title, 'Falta 1 mês: Angotic');
    expect(c.body, 'É a 11 jun.');
  });
}
