import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:minha_app/domain/day.dart';
import 'package:minha_app/domain/insights.dart';
import 'package:minha_app/domain/models.dart';

import 'helpers.dart';

DiaryEntry _gym(String id, Day day, List<String> exercises, {int? minutes}) => DiaryEntry(
      id: id, day: day, type: DiaryType.gym, cardio: minutes != null, minutes: minutes, exercises: exercises);

void main() {
  test('records saved before exercises existed still open', () {
    final old = _gym('a', const Day(2027, 1, 2), ['legs']).toJson()..remove('exercises');
    expect(DiaryEntry.fromJson(old).exercises, isEmpty);
    expect(DiaryEntry.fromJson(_gym('a', const Day(2027, 1, 2), ['legs', 'chest']).toJson()).exercises, ['legs', 'chest']);
  });

  test('cardio minutes add up by month; only gym cardio counts', () {
    final d = readyData().copyWith(diary: [
      _gym('a', const Day(2027, 3, 2), [], minutes: 30),
      _gym('b', const Day(2027, 3, 2), [], minutes: 45),
      _gym('c', const Day(2027, 4, 1), [], minutes: 10),
      const DiaryEntry(id: 'e', day: Day(2027, 3, 3), type: DiaryType.english, minutes: 60),
    ]);
    expect((cardioMinutes(d, 3), cardioMinutes(d, 4), cardioMinutes(d, 5)), (75, 10, 0));
  });

  test('exercises are ranked by days, most done first', () {
    final d = readyData().copyWith(diary: [
      _gym('a', const Day(2027, 3, 2), ['legs', 'chest']),
      _gym('b', const Day(2027, 3, 2), ['legs']),
      _gym('c', const Day(2027, 3, 4), ['chest', 'abs']),
      _gym('d', const Day(2027, 3, 6), ['chest', 'legs']),
      _gym('x', const Day(2026, 12, 31), ['back']),
    ]);
    expect(exerciseDays(d), [('chest', 3), ('legs', 2), ('abs', 1)]);
  });

  testWidgets('several exercises and the cardio time are recorded', (t) async {
    final a = await pumpApp(t);
    await openGoal(t, 'Perder 40 kg');
    await tapText(t, 'Hoje fui ao ginásio');
    expect(find.text('45 min'), findsNothing);
    for (final x in ['Perna', 'Peito', 'Ombro', 'Ombro', 'Sim', '45 min', 'Guardar']) {
      await tapText(t, x);
    }
    final e = a.store.data.diary.single;
    expect((e.exercises.join(','), e.cardio, e.minutes), ('legs,chest', true, 45));
  });

  testWidgets('a custom cardio time, checked and kept when edited', (t) async {
    final a = await pumpApp(t);
    await tapText(t, 'Diário');
    await tapText(t, 'Fui ao ginásio');
    await tapText(t, 'Sim');
    await tapText(t, 'Outro tempo');
    await tapText(t, 'Guardar');
    expect(find.text('Escreve os minutos de cardio.'), findsOneWidget);
    await type(t, 'Minutos', '25');
    await tapText(t, 'Guardar');
    expect(a.store.data.diary.single.minutes, 25);
    expect(find.textContaining('cardio 25 min'), findsOneWidget);
    await tapOn(t, find.textContaining('cardio 25 min'));
    expect(find.widgetWithText(TextField, '25'), findsOneWidget);
    await tapText(t, 'Não');
    await tapText(t, 'Guardar');
    expect(a.store.data.diary.single.minutes, isNull);
  });

  testWidgets('the charts have their own screen', (t) async {
    await pumpApp(
      t,
      today: const Day(2027, 3, 31),
      size: const Size(320, 640),
      textScale: 1.5,
      data: readyData().copyWith(diary: [
        _gym('a', const Day(2027, 3, 2), ['legs', 'back'], minutes: 60),
        _gym('b', const Day(2027, 3, 4), ['legs'], minutes: 45),
      ]),
    );
    await openGoal(t, 'Perder 40 kg');
    expect(find.text('Exercícios mais feitos'), findsNothing);
    await tapText(t, 'Ver gráficos');
    for (final x in ['Peso', 'Dias de ginásio', 'Tempo de cardio', 'Exercícios mais feitos', '2 dias', '1 dia']) {
      expect(find.text(x), findsWidgets, reason: x);
    }
    expect(find.text('1 h 45 min em 2027'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('empty charts say what to do, and open from Mais', (t) async {
    await pumpApp(t);
    await tapText(t, 'Mais');
    await tapText(t, 'Gráficos');
    expect(find.text('Ainda não há cardio com minutos registados.'), findsOneWidget);
    expect(find.text('Escolhe os exercícios quando registares o ginásio.'), findsOneWidget);
  });
}
