import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:minha_app/domain/day.dart';
import 'package:minha_app/domain/models.dart';
import 'package:minha_app/domain/progress.dart';

import '../domain/progress_test.dart' show completeYear;
import 'helpers.dart';

void main() {
  const wed = Day(2027, 3, 10);
  testWidgets('past dots toggle, future ones do not', (t) async {
    final a = await pumpApp(t, today: wed);
    await tapText(t, 'Semana');
    await tapOn(t, find.byTooltip('Orar ao acordar, 8 mar'));
    expect(a.store.data.habits['pray_morning'], {const Day(2027, 3, 8)});
    await tapOn(t, find.byTooltip('Orar ao acordar, 12 mar'));
    expect(a.store.data.habits['pray_morning']!.length, 1);
    await tapOn(t, find.byTooltip('Semana anterior'));
    expect(find.byTooltip('Orar ao acordar, 1 mar'), findsOneWidget);
  });
  testWidgets('tasks are added, linked and done without giving points', (t) async {
    final a = await pumpApp(t, today: wed);
    await tapText(t, 'Semana');
    await tapOn(t, find.byTooltip('Adicionar tarefa a 10 mar'));
    await type(t, 'O que vais fazer?', 'Estudar capítulo 3');
    await tapText(t, 'Guardar');
    await tapOn(t, find.byType(Checkbox));
    expect(a.store.data.tasks.single.done, isTrue);
    expect(totalPercent(a.store.data), 0);
  });
  testWidgets('timeline shows June', (t) async {
    await pumpApp(t);
    await tapText(t, 'Mais');
    await tapText(t, 'Cronograma');
    await reveal(t, 'Angotic');
    await reveal(t, 'Spider-Man: Beyond the Spider-Verse');
  });
  testWidgets('a complete year reads 100%', (t) async {
    await pumpApp(t, data: completeYear(), today: const Day(2027, 12, 31));
    await tapText(t, 'Mais');
    await tapText(t, 'Balanço');
    expect(find.text('100%'), findsWidgets);
    expect(find.text('Realizaste 100% do que prometeste para 2027.'), findsOneWidget);
  });

  Future<TestApp> settings(WidgetTester t) async {
    final a = await pumpApp(t);
    await tapText(t, 'Mais');
    await tapText(t, 'Definições');
    return a;
  }

  testWidgets('weights must add up before they are saved', (t) async {
    final a = await settings(t);
    await tapText(t, 'Pesos das metas');
    await t.enterText(find.byKey(const ValueKey('weight-physics2')), '6');
    await t.pumpAndSettle();
    expect(find.text('Falta 1%'), findsOneWidget);
    await tapText(t, 'Guardar');
    expect(a.store.data.goal('physics2').weight, 700);
    await t.enterText(find.byKey(const ValueKey('weight-physics1')), '8');
    await t.pumpAndSettle();
    await tapText(t, 'Guardar');
    expect(a.store.data.goal('physics2').weight, 600);
  });
  testWidgets('language, colour and reminder kinds', (t) async {
    final a = await settings(t);
    await tapText(t, 'English');
    expect(a.store.data.settings.language, 'en');
    await tapOn(t, find.byTooltip('Green'));
    expect(a.store.data.settings.theme, 'green');
    await tapText(t, 'Notifications');
    await reveal(t, 'Backup');
    await tapText(t, 'Backup');
    expect(a.store.data.settings.disabledReminders, {ReminderKind.backup});
  });
  testWidgets('blocked notifications can be allowed and tested', (t) async {
    final a = await pumpApp(t);
    a.device.notifications = false;
    await tapText(t, 'Mais');
    await tapText(t, 'Definições');
    await tapText(t, 'Notificações');
    await tapText(t, 'Bloqueadas. Toca para autorizar.');
    expect(find.text('Autorizadas'), findsOneWidget);
    await tapText(t, 'Enviar notificação de teste');
    expect(a.device.tests, 1);
  });
  testWidgets('import asks before replacing and reports a bad file', (t) async {
    final a = await settings(t);
    a.device.picked = File('pubspec.yaml');
    await reveal(t, 'Importar cópia');
    await tapText(t, 'Importar cópia');
    expect(find.text('Substituir os dados atuais?'), findsOneWidget);
    await tapText(t, 'Substituir');
    // Each step of reading the real file needs its own turn.
    for (var i = 0; i < 40 && find.textContaining('não é uma cópia').evaluate().isEmpty; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
      await t.pump();
    }
    expect(find.textContaining('não é uma cópia válida'), findsOneWidget);
  });
}
