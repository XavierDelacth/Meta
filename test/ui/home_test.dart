import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Size;
import 'package:minha_app/domain/day.dart';
import 'package:minha_app/domain/seed.dart';

import 'helpers.dart';

void main() {
  testWidgets('first day: 0% and the starting questions', (t) async {
    final a = await pumpApp(t, data: seedData());
    expect(find.text('0%'), findsOneWidget);
    await tapText(t, 'Qual é o teu peso inicial?');
    await type(t, 'Peso em kg', '120,5');
    await tapText(t, 'Guardar');
    expect(a.store.data.startKg, 120.5);
    expect(find.text('Qual é o teu peso inicial?'), findsNothing);
  });
  testWidgets('a habit is marked with one tap and undone with another', (t) async {
    final a = await pumpApp(t);
    await tapText(t, 'Orar ao acordar');
    expect(a.store.data.habits['pray_morning'], {const Day(2027, 1, 1)});
    await tapText(t, 'Orar ao acordar');
    expect(a.store.data.habits['pray_morning'], isEmpty);
  });
  testWidgets('before the year starts habits wait', (t) async {
    await pumpApp(t, today: const Day(2026, 12, 31));
    expect(find.text('2027 começa amanhã'), findsOneWidget);
    expect(find.text('Os hábitos começam a contar a 1 de janeiro.'), findsOneWidget);
    expect(find.text('Orar ao acordar'), findsNothing);
  });
  testWidgets('the grade is asked at the end of February', (t) async {
    await pumpApp(t, today: const Day(2027, 2, 28));
    expect(find.text('Que nota tiveste a Física 2?'), findsOneWidget);
  });
  testWidgets('language changes at once and typed names stay', (t) async {
    final a = await pumpApp(t);
    a.store.updateGoal(a.store.data.goal('bible').copyWith(customTitle: 'Bíblia'));
    a.store.updateSettings(a.store.data.settings.copyWith(language: 'en'));
    await t.pumpAndSettle();
    expect(find.text('Home'), findsWidgets);
    expect(find.text('Início'), findsNothing);
    expect(find.text('Bíblia'), findsOneWidget);
    expect(find.text('Pray on waking'), findsOneWidget);
  });
  testWidgets('small phone with large text does not overflow', (t) async {
    await pumpApp(t, size: const Size(320, 640), textScale: 1.5);
    for (final tab in ['Metas', 'Diário', 'Semana', 'Mais', 'Início']) {
      await tapText(t, tab);
      expect(t.takeException(), isNull, reason: tab);
    }
  });
  testWidgets('a closed year says so and refuses changes', (t) async {
    final a = await pumpApp(t, today: const Day(2028, 1, 16));
    expect(find.text('2027 está fechado. Já não é possível alterar registos.'), findsOneWidget);
    await tapText(t, 'Diário');
    await tapText(t, 'Dancei');
    await t.pumpAndSettle();
    expect(find.text('Guardar'), findsNothing);
    expect(a.store.data.diary, isEmpty);
  });
}
