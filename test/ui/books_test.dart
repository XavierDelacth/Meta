import 'package:flutter_test/flutter_test.dart';
import 'package:minha_app/domain/day.dart';
import 'package:minha_app/domain/models.dart';
import 'package:minha_app/domain/progress.dart';

import 'helpers.dart';

const _day = Day(2027, 4, 2);

Future<TestApp> _add(WidgetTester t, {String pages = '200'}) async {
  final a = await pumpApp(t, today: _day);
  await tapText(t, 'Metas');
  await tapText(t, 'Comecei outro livro');
  await tapText(t, 'Guardar');
  expect(find.text('Escreve o nome do livro.'), findsOneWidget);
  await type(t, 'Nome do livro', 'Sapiens');
  await type(t, 'Total de páginas (opcional)', pages);
  await tapText(t, 'Guardar');
  return a;
}

void main() {
  testWidgets('another book is an extra with its pages', (t) async {
    final a = await _add(t);
    final g = a.store.data.goals.last;
    expect((g.area, g.kind, g.weight, g.start, g.added), (Area.books, GoalKind.book, 0, _day, true));
    expect(a.store.data.books[g.id]!.total, 200);
    expect(AppData.fromJson(a.store.data.toJson()).goals.last.titlePt, 'Sapiens');
    await tapText(t, 'Sapiens');
    expect(find.text('Extra, não conta para os 100%'), findsWidgets);
    await tapOn(t, find.byTooltip('Mais uma página'));
    expect(a.store.data.books[g.id]!.read, 1);
    expect(totalPercent(a.store.data), 0);
  });

  testWidgets('pages can wait', (t) async {
    final a = await _add(t, pages: '');
    expect(a.store.data.books, isEmpty);
    await tapText(t, 'Sapiens');
    expect(t.takeException(), isNull);
  });

  testWidgets('a finished book takes an optional photo', (t) async {
    final a = await pumpApp(t, today: _day);
    await openGoal(t, 'O Príncipe');
    expect(find.text('Foto do livro (opcional)'), findsNothing);
    a.store.setBook('book2', const BookProgress(read: 100, total: 100));
    await t.pumpAndSettle();
    expect(totalPercent(a.store.data), 1);
    await tapText(t, 'Tirar foto');
    expect(a.store.data.completions['book2']!.photo, 'photo1.jpg');
  });

  testWidgets('only an added book can be deleted, with its pages', (t) async {
    final a = await _add(t);
    final id = a.store.data.goals.last.id;
    await tapText(t, 'Sapiens');
    await tapText(t, 'Apagar livro');
    await tapText(t, 'Apagar');
    expect(a.store.data.goals.any((g) => g.id == id), isFalse);
    expect(a.store.data.books, isEmpty);
    expect(t.takeException(), isNull);
    await openGoal(t, 'O Príncipe');
    expect(find.text('Apagar livro'), findsNothing);
  });
}
