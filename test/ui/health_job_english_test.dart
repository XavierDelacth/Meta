import 'package:flutter_test/flutter_test.dart';
import 'package:minha_app/domain/day.dart';
import 'package:minha_app/domain/models.dart';
import 'package:minha_app/domain/progress.dart';

import 'helpers.dart';

void main() {
  testWidgets('gaining weight is recorded with its reason and the gap to the plan', (t) async {
    final a = await pumpApp(t, today: const Day(2027, 1, 31));
    await openGoal(t, 'Perder 40 kg');
    await tapText(t, 'Registar peso');
    await type(t, 'Peso em kg', '122');
    await type(t, 'Motivo (opcional)', 'Festas');
    await tapText(t, 'Guardar');
    expect(a.store.data.weighIns.single.reason, 'Festas');
    expect(find.text('Ganhaste 2 kg este mês'), findsOneWidget);
    expect(find.text('Faltam 6 kg para voltares ao plano'), findsOneWidget);
  });
  testWidgets('gym asks about cardio', (t) async {
    final a = await pumpApp(t);
    await openGoal(t, 'Perder 40 kg');
    await tapText(t, 'Hoje fui ao ginásio');
    expect(find.text('Fizeste cardio?'), findsOneWidget);
    await tapText(t, 'Sim');
    await tapText(t, 'Guardar');
    expect(a.store.data.diary.single.cardio, isTrue);
    await reveal(t, 'Dias de ginásio: 1. Com cardio: 1.');
    expect(find.bySemanticsLabel(RegExp('1 jan.*Ginásio com cardio')), findsWidgets);
  });
  testWidgets('charts draw with zero, one and twelve months', (t) async {
    for (final n in [0, 1, 12]) {
      await pumpApp(
        t,
        today: const Day(2027, 12, 31),
        data: readyData().copyWith(weighIns: [
          for (var m = 1; m <= n; m++) WeighIn(id: '$m', day: Day.lastOfMonth(2027, m), kg: 120.0 - m),
        ], diary: [
          for (var m = 1; m <= n; m++) DiaryEntry(id: 'g$m', day: Day(2027, m, 3), type: DiaryType.gym, cardio: m.isEven),
        ]),
      );
      await openGoal(t, 'Perder 40 kg');
      await tapText(t, 'Ver gráficos');
      expect(t.takeException(), isNull, reason: '$n');
    }
  });
  testWidgets('interview: pending, accepted, start date, points', (t) async {
    final a = await pumpApp(t, today: const Day(2027, 4, 14));
    await openGoal(t, 'Trabalhar numa empresa grande');
    await tapText(t, 'Fui chamado para uma entrevista');
    await tapText(t, 'Guardar');
    expect(find.text('Escreve o nome da empresa.'), findsOneWidget);
    await type(t, 'Empresa', 'BAI');
    await tapText(t, 'Guardar');
    expect(find.text('Pendentes'), findsOneWidget);
    await tapText(t, 'Fui aceite');
    expect(find.text('Aceites'), findsOneWidget);
    expect(totalPercent(a.store.data), 0);
    await tapText(t, 'Indicar o dia em que comecei');
    await tapText(t, 'Guardar');
    expect(totalPercent(a.store.data), 12);
  });
  testWidgets('a rejected interview becomes a memory', (t) async {
    await pumpApp(
      t,
      today: const Day(2027, 4, 20),
      data: readyData().copyWith(interviews: [const Interview(id: 'i', company: 'PwC', day: Day(2027, 4, 14), rating: 6)]),
    );
    await openGoal(t, 'Trabalhar numa empresa grande');
    await tapText(t, 'Não fui aceite');
    expect(find.text('Lembranças'), findsOneWidget);
    expect(find.text('Pendentes'), findsNothing);
  });
  testWidgets('english: study record and quarterly review', (t) async {
    final a = await pumpApp(t, today: const Day(2027, 3, 31));
    await openGoal(t, 'Inglês até B2');
    await tapText(t, 'Hoje estudei inglês');
    await type(t, 'O que estudaste?', 'Phrasal verbs');
    await tapText(t, 'Guardar');
    await tapText(t, 'Avaliar');
    expect(find.text('Phrasal verbs'), findsWidgets);
    await tapText(t, 'A2');
    await tapText(t, 'Guardar');
    expect(a.store.data.englishReviews[1]!.level, EnglishLevel.a2);
  });
}
