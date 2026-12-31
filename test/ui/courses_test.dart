import 'package:flutter_test/flutter_test.dart';
import 'package:minha_app/domain/day.dart';
import 'package:minha_app/domain/models.dart';
import 'package:minha_app/domain/progress.dart';

import 'helpers.dart';

const _day = Day(2027, 4, 2);

Future<TestApp> _add(WidgetTester t, {String link = 'udemy.com/python'}) async {
  final a = await pumpApp(t, today: _day);
  await tapText(t, 'Metas');
  await tapText(t, 'Comecei outro curso');
  await type(t, 'Nome do curso', 'Python');
  await type(t, 'Link do curso (opcional)', link);
  await tapText(t, 'Guardar');
  return a;
}

void main() {
  testWidgets('another course is an extra: it opens, moves and leaves the 100% alone', (t) async {
    final a = await _add(t);
    final g = a.store.data.goals.last;
    expect((g.area, g.kind, g.weight, g.start), (Area.courses, GoalKind.percent, 0, _day));
    expect(AppData.fromJson(a.store.data.toJson()).goals.last.titlePt, 'Python');
    await tapText(t, 'Python');
    expect(find.text('Extra, não conta para os 100%'), findsWidgets);
    await tapText(t, 'Abrir o curso');
    expect(a.device.opened, ['https://udemy.com/python']);
    a.store.setPercent(g.id, 100);
    expect(totalPercent(a.store.data), 0);
  });

  testWidgets('a course needs a name and a usable link', (t) async {
    final a = await _add(t, link: 'não sei');
    expect(find.text('O link não parece certo. Copia-o do navegador.'), findsOneWidget);
    await type(t, 'Link do curso (opcional)', '');
    await type(t, 'Nome do curso', ' ');
    await tapText(t, 'Guardar');
    expect(find.text('Escreve o nome do curso.'), findsOneWidget);
    expect(a.store.data.goals.any((g) => g.added), isFalse);
  });

  testWidgets('the certificate photo appears at 100% and stays optional', (t) async {
    final a = await pumpApp(t, today: _day);
    await openGoal(t, 'Oracle Cloud Foundations');
    expect(find.text('Foto do certificado (opcional)'), findsNothing);
    a.store.setPercent('oracle', 100);
    await t.pumpAndSettle();
    expect(totalPercent(a.store.data), 4);
    expect(find.text('Foto do certificado (opcional)'), findsOneWidget);
    await tapText(t, 'Tirar foto');
    expect(a.store.data.completions['oracle']!.photo, 'photo1.jpg');
    await tapOn(t, find.byTooltip('Remover foto'));
    await tapText(t, 'Apagar');
    expect(a.store.data.completions, isEmpty);
    expect(totalPercent(a.store.data), 4);
  });

  testWidgets('a certificate photo survives Android closing the app', (t) async {
    final a = await pumpApp(t, today: _day, data: readyData().copyWith(percents: {'oracle': 100}), lostFor: 'certificate:oracle');
    expect(a.store.data.completions.keys, ['oracle']);
    expect(find.text('Oracle Cloud Foundations'), findsOneWidget);
  });

  testWidgets('an added course can be deleted with everything about it', (t) async {
    final a = await _add(t);
    final id = a.store.data.goals.last.id;
    a.store
      ..setPercent(id, 50)
      ..complete(id, _day, 'photo9.jpg')
      ..saveTask(WeekTask(id: 't', text: 'Estudar', day: _day, goalId: id));
    await tapText(t, 'Python');
    await tapText(t, 'Apagar curso');
    await tapText(t, 'Apagar');
    final d = a.store.data;
    expect((d.goals.any((g) => g.id == id), d.percents[id], d.completions[id], d.tasks.single.goalId), (false, null, null, null));
    expect(find.text('Metas'), findsWidgets);
    expect(t.takeException(), isNull);
  });

  testWidgets('a course with weight must give it back before being deleted; the first two cannot go', (t) async {
    final a = await _add(t);
    final d = a.store.data;
    final id = d.goals.last.id;
    a.store.setWeights({for (final g in d.goals) g.id: g.weight, 'oracle': 300, id: 100});
    expect(() => a.store.deleteGoal(id), throwsStateError);
    expect(() => a.store.deleteGoal('oracle'), throwsStateError);
    await tapText(t, 'Python');
    await tapText(t, 'Apagar curso');
    expect(find.text('Primeiro passa o peso deste curso para 0% em Pesos das metas.'), findsOneWidget);
    expect(a.store.data.goals.last.id, id);
  });
}
