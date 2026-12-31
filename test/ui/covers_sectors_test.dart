import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:minha_app/domain/day.dart';
import 'package:minha_app/domain/models.dart';

import 'helpers.dart';

Finder _cover(String name) => find.byWidgetPredicate(
      (w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName.contains(name),
    );

/// What a phone holds from before the events had covers.
AppData _savedBefore() {
  final j = readyData().toJson();
  for (final g in j['goals'] as List) {
    (g as Map)['image'] = null;
  }
  return AppData.fromJson(j);
}

void main() {
  for (final (title, file) in [
    ('Angotic', 'angotic'),
    ('Angola Developer Summit', 'dev_summit'),
    ('DevFest Luanda', 'devfest'),
    ('Spider-Man: Beyond the Spider-Verse', 'spider_man'),
  ]) {
    testWidgets('$title has a cover that fills its space', (t) async {
      await pumpApp(t, data: _savedBefore());
      await openGoal(t, title);
      expect(_cover(file), findsOneWidget);
      expect(t.widget<Image>(_cover(file)).fit, BoxFit.cover);
      expect(find.text('Trocar a imagem'), findsOneWidget);
    });
  }

  testWidgets('the Avengers title is not cut on its page', (t) async {
    await pumpApp(t);
    await openGoal(t, 'Avengers: Secret Wars');
    expect(t.widget<Image>(_cover('avengers')).fit, BoxFit.contain);
  });

  Future<TestApp> open(WidgetTester t, {AppData? data}) async {
    final a = await pumpApp(t, today: const Day(2027, 4, 14), data: data);
    await openGoal(t, 'Trabalhar numa empresa grande');
    return a;
  }

  testWidgets('sector picked from the list', (t) async {
    final a = await open(t);
    await tapText(t, 'Fui chamado para uma entrevista');
    await type(t, 'Empresa', 'Sonangol');
    for (final s in ['Bancários', 'Auditoria', 'Telecomunicações', 'Petrolífera', 'Minérios', 'Outro setor']) {
      expect(find.widgetWithText(ChoiceChip, s), findsOneWidget);
    }
    await tapText(t, 'Petrolífera');
    await tapText(t, 'Guardar');
    expect(a.store.data.interviews.single.sector, 'oil');
    expect(find.textContaining('Petrolífera'), findsOneWidget);
  });

  testWidgets('a sector of your own', (t) async {
    final a = await open(t);
    await tapText(t, 'Fui chamado para uma entrevista');
    await type(t, 'Empresa', 'TAAG');
    expect(find.text('Qual é o setor?'), findsNothing);
    await tapText(t, 'Outro setor');
    await tapText(t, 'Guardar');
    expect(find.text('Escreve o setor.'), findsOneWidget);
    await type(t, 'Qual é o setor?', 'Aviação');
    await tapText(t, 'Guardar');
    expect(a.store.data.interviews.single.sector, 'Aviação');
    expect(find.textContaining('Aviação'), findsOneWidget);
  });

  testWidgets('an older typed sector is kept, and a sector can be removed', (t) async {
    final a = await open(
      t,
      data: readyData().copyWith(
        interviews: [const Interview(id: 'i', company: 'BAI', sector: 'Banca', day: Day(2027, 4, 1))],
      ),
    );
    await tapText(t, 'BAI');
    expect(find.widgetWithText(TextField, 'Banca'), findsOneWidget);
    await tapText(t, 'Guardar');
    expect(a.store.data.interviews.single.sector, 'Banca');
    await tapText(t, 'BAI');
    await tapText(t, 'Outro setor'); // tapped again: off
    await tapText(t, 'Guardar');
    expect(a.store.data.interviews.single.sector, '');
  });
}
