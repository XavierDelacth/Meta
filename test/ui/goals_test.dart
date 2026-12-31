import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:minha_app/domain/day.dart';
import 'package:minha_app/domain/models.dart';
import 'package:minha_app/domain/progress.dart';
import 'package:minha_app/ui/common/format.dart';

import 'helpers.dart';

void main() {
  test('decimal comma and point', () {
    expect(parseDecimal('9,5'), 9.5);
    expect(parseDecimal('82.4'), 82.4);
    expect(parseDecimal(' 100 '), 100);
    for (final s in ['', 'abc', '-1', '1,2,3']) {
      expect(parseDecimal(s), isNull, reason: s);
    }
  });

  group('course', () {
    const day = Day(2027, 2, 28);
    testWidgets('failing opens the resit', (t) async {
      final a = await pumpApp(t, today: day);
      await openGoal(t, 'Física 2');
      expect(find.text('Recurso'), findsNothing);
      await tapText(t, 'Inserir nota');
      await type(t, 'Nota', '9,4');
      await tapText(t, 'Guardar');
      expect(find.text('Recurso'), findsOneWidget);
      expect(find.text('Exame especial'), findsNothing);
      expect(a.store.data.exams['physics2']!.exam, 9.4);
    });
    testWidgets('passing asks for the photo, which gives the points', (t) async {
      final a = await pumpApp(t, today: day);
      await openGoal(t, 'Física 2');
      await tapText(t, 'Inserir nota');
      await type(t, 'Nota', '9,5');
      await tapText(t, 'Guardar');
      expect(find.text('Falta a foto'), findsOneWidget);
      expect(find.text('Recurso'), findsNothing);
      await tapText(t, 'Tirar foto');
      expect(find.text('Eliminada'), findsOneWidget);
      expect(totalPercent(a.store.data), 7);
      await tapOn(t, find.byTooltip('Remover foto'));
      await tapText(t, 'Apagar');
      expect(find.text('Falta a foto'), findsOneWidget);
      expect(totalPercent(a.store.data), 0);
    });
    testWidgets('an impossible grade is explained', (t) async {
      final a = await pumpApp(t, today: day);
      await openGoal(t, 'Física 2');
      await tapText(t, 'Inserir nota');
      await type(t, 'Nota', '95');
      await tapText(t, 'Guardar');
      expect(find.text('Escreve uma nota entre 0 e 20.'), findsOneWidget);
      expect(a.store.data.exams, isEmpty);
    });
    testWidgets('not out yet asks again in 3 days', (t) async {
      await pumpApp(t, today: day);
      await openGoal(t, 'Física 2');
      await tapText(t, 'Ainda não saiu');
      expect(find.text('Volto a perguntar a 3 mar'), findsOneWidget);
    });
  });

  group('thesis', () {
    testWidgets('locked defence names what is missing; review works', (t) async {
      final a = await pumpApp(
        t,
        data: readyData().copyWith(exams: {'physics2': const ExamRecord(exam: 12)}),
        today: const Day(2027, 3, 31),
      );
      await openGoal(t, 'TCC com nota acima de 17');
      expect(find.text('Fase atual: TCC2'), findsOneWidget);
      await reveal(t, 'Para registares a defesa, falta eliminar: Física 1.');
      expect(find.text('Já defendi'), findsNothing);
      expect(find.text('Ainda não defendi o meu TCC'), findsOneWidget);
      await tapOn(t, find.text('Avaliar'));
      expect(find.text('Ainda sem feedback'), findsNWidgets(2));
      await tapText(t, 'Guardar');
      expect(a.store.data.thesis.reviews[1]!.tutor, isNull);
    });
    testWidgets('unlocks once both courses pass', (t) async {
      await pumpApp(
        t,
        data: readyData().copyWith(exams: {
          'physics1': const ExamRecord(exam: 12),
          'physics2': const ExamRecord(exam: 12),
        }),
        today: const Day(2027, 11, 20),
      );
      await openGoal(t, 'TCC com nota acima de 17');
      await reveal(t, 'Já defendi');
    });
  });

  testWidgets('book pages stop at 0 and at the total', (t) async {
    final a = await pumpApp(t, data: readyData().copyWith(books: {'book1': const BookProgress(read: 1, total: 2)}));
    await openGoal(t, 'Hábitos Atómicos');
    await tapOn(t, find.byTooltip('Mais uma página'));
    await tapOn(t, find.byTooltip('Mais uma página'));
    expect(a.store.data.books['book1']!.read, 2);
    for (var i = 0; i < 3; i++) {
      await tapOn(t, find.byTooltip('Menos uma página'));
    }
    expect(a.store.data.books['book1']!.read, 0);
  });
  testWidgets('a course link that fails says so', (t) async {
    final a = await pumpApp(t);
    a.device.linksWork = false;
    await openGoal(t, 'Oracle Cloud Foundations');
    await tapText(t, 'Abrir o curso');
    expect(a.device.opened.single, contains('mylearn.oracle.com'));
    expect(find.text('Não foi possível abrir a página. Verifica a internet.'), findsOneWidget);
  });
  testWidgets('every goal page opens on a small phone with large text', (t) async {
    final a = await pumpApp(t, size: const Size(320, 640), textScale: 1.5);
    for (final g in a.store.data.goals) {
      await openGoal(t, g.titlePt);
      expect(t.takeException(), isNull, reason: g.id);
      Navigator.of(t.element(find.byType(Scaffold).last)).pop();
      await t.pumpAndSettle();
      await tapText(t, 'Início');
    }
  });
}
