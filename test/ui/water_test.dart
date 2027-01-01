import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:minha_app/domain/day.dart';
import 'package:minha_app/domain/models.dart';
import 'package:minha_app/domain/reminders.dart';
import 'package:minha_app/domain/progress.dart';

import 'helpers.dart';

const _today = Day(2027, 5, 10);

List<Reminder> _water(AppData d, DateTime now) =>
    [for (final r in buildReminders(d, now)) if (r.kind == ReminderKind.water) r];

void main() {
  test('data saved before water existed still opens; new data survives', () {
    final j = readyData().toJson()..remove('water');
    expect(AppData.fromJson(j).water, isEmpty);
    final d = readyData().copyWith(water: {_today: 1250});
    expect(AppData.fromJson(d.toJson()).water, {_today: 1250});
  });

  group('reminder', () {
    final morning = _today.at(9, 0);
    test('at 20:30 today when nothing was recorded, whatever the evening hour', () {
      final d = readyData().copyWith(settings: const Settings(eveningHour: 18));
      expect(_water(d, morning).first.at, _today.at(20, 30));
    });
    test('quiet today once recorded, back tomorrow', () {
      final d = readyData().copyWith(water: {_today: 250});
      expect(_water(d, morning).first.at, _today.addDays(1).at(20, 30));
    });
    test('after 20:30 waits for tomorrow, and can be switched off', () {
      expect(_water(readyData(), _today.at(20, 31)).first.at, _today.addDays(1).at(20, 30));
      final off = readyData().copyWith(settings: const Settings(disabledReminders: {ReminderKind.water}));
      expect(_water(off, morning), isEmpty);
    });
    test('never takes the place of another reminder or leaves 2027', () {
      final now = DateTime(2027, 1, 1, 7);
      final on = buildReminders(readyData(), now);
      final off = buildReminders(
          readyData().copyWith(settings: const Settings(disabledReminders: {ReminderKind.water})), now);
      expect(on.where((r) => r.kind != ReminderKind.water).length, off.length);
      expect(on.length, lessThanOrEqualTo(maxReminders));
      expect(_water(readyData(), now).length, 60);
      expect(_water(readyData(), DateTime(2027, 12, 30, 9)).length, 2);
      expect(_water(readyData(), DateTime(2026, 12, 30, 9)).first.at, DateTime(2027, 1, 1, 20, 30));
    });
  });

  testWidgets('store: bounds, clearing, and not counted as a report', (t) async {
    final s = (await pumpApp(t, today: _today)).store;
    s.setWater(_today, 1500);
    expect(s.data.water, {_today: 1500});
    expect(s.data.lastActivity, isNull);
    s.setWater(_today, 0);
    expect(s.data.water, isEmpty);
    expect(() => s.setWater(_today.addDays(1), 500), throwsArgumentError);
    expect(() => s.setWater(const Day(2026, 12, 31), 500), throwsArgumentError);
    expect(() => s.setWater(_today, 20001), throwsArgumentError);
  });

  testWidgets('quick buttons add up in the gym page and give no points', (t) async {
    final a = await pumpApp(t, today: _today);
    await openGoal(t, 'Perder 40 kg');
    expect(find.text('Ainda não registaste água hoje.'), findsOneWidget);
    for (final x in ['+250 ml', '+500 ml', '+1 L']) {
      await tapText(t, x);
    }
    expect(a.store.data.water, {_today: 1750});
    expect(find.text('1,75 L'), findsOneWidget);
    expect(totalPercent(a.store.data), 0);
  });

  testWidgets('litres can be typed, corrected and deleted', (t) async {
    final a = await pumpApp(t, today: _today);
    await openGoal(t, 'Perder 40 kg');
    await tapText(t, 'Escrever os litros');
    await tapText(t, 'Guardar');
    expect(find.textContaining('Escreve os litros'), findsOneWidget);
    await type(t, 'Litros de água', '2,5');
    await tapText(t, 'Guardar');
    expect(a.store.data.water, {_today: 2500});
    await tapText(t, 'Escrever os litros');
    expect(find.widgetWithText(TextField, '2,5'), findsOneWidget);
    await type(t, 'Litros de água', '25');
    await tapText(t, 'Guardar');
    expect(a.store.data.water, {_today: 2500});
    await tapText(t, 'Apagar');
    await tapOn(t, find.text('Apagar').last);
    expect(a.store.data.water, isEmpty);
  });

  testWidgets('a day of the last week opens to be filled in', (t) async {
    final a = await pumpApp(t, today: _today, size: const Size(320, 640), textScale: 1.5);
    await openGoal(t, 'Perder 40 kg');
    for (final x in ['ter', 'qua', 'qui', 'sex', 'sáb', 'dom', 'seg']) {
      expect(find.text(x), findsOneWidget); // whole words are cut in this width
    }
    await tapOn(t, find.byKey(const ValueKey(Day(2027, 5, 8))));
    await type(t, 'Litros de água', '1');
    await tapText(t, 'Guardar');
    expect(a.store.data.water, {const Day(2027, 5, 8): 1000});
    expect(t.takeException(), isNull);
  });

  testWidgets('tapping the notification asks for the litres', (t) async {
    final tapped = ValueNotifier<String?>(null);
    await pumpApp(t, today: _today, tapped: tapped);
    tapped.value = 'waterMissing|';
    await t.pumpAndSettle();
    expect(find.text('Litros de água'), findsWidgets);
  });

  testWidgets('can be switched off in the settings', (t) async {
    final a = await pumpApp(t, today: _today);
    await tapText(t, 'Mais');
    await tapText(t, 'Definições');
    await tapText(t, 'Notificações');
    await tapText(t, 'Água, às 20:30');
    expect(a.store.data.settings.disabledReminders, {ReminderKind.water});
  });
}
