import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:minha_app/domain/day.dart';
import 'package:minha_app/domain/models.dart';
import 'package:minha_app/domain/progress.dart';

import 'helpers.dart';

void main() {
  const june = Day(2027, 6, 11);
  testWidgets('an event needs a photo, and reopening removes it', (t) async {
    final a = await pumpApp(t, today: june);
    await openGoal(t, 'Angotic');
    await tapText(t, 'Concluir');
    expect(a.store.data.completions, isEmpty);
    await tapText(t, 'Escolher da galeria');
    await tapText(t, 'Concluir');
    expect(totalPercent(a.store.data), 0.5);
    expect(find.text('Concluído a 11 jun'), findsOneWidget);
    await tapText(t, 'Reabrir');
    await tapOn(t, find.text('Reabrir').last);
    expect(a.store.data.completions, isEmpty);
    expect(a.photos.names, isEmpty);
  });
  testWidgets('cancelling the camera changes nothing', (t) async {
    final a = await pumpApp(t, today: june);
    a.source.next = null;
    await openGoal(t, 'Angotic');
    await tapText(t, 'Tirar foto');
    expect(a.photos.names, isEmpty);
    expect(find.text('Tirar foto'), findsOneWidget);
  });
  testWidgets('a photo taken as Android closed the app comes back to its form', (t) async {
    final a = await pumpApp(t, today: june, lostFor: 'goal:angotic');
    expect(find.text('Recuperámos a foto que tinhas tirado.'), findsOneWidget);
    await tapText(t, 'Concluir');
    expect(totalPercent(a.store.data), 0.5);
  });
  testWidgets('a recovered diary photo opens the same kind of record', (t) async {
    final a = await pumpApp(t, lostFor: 'diary:dance');
    await tapText(t, 'Guardar');
    expect(a.store.data.diary.single.type, DiaryType.dance);
    expect(a.store.data.diary.single.photo, 'photo1.jpg');
  });
  testWidgets('films show their picture and accept another', (t) async {
    final a = await pumpApp(t);
    await openGoal(t, 'Avengers: Secret Wars');
    expect(find.byType(Image), findsWidgets);
    await tapText(t, 'Trocar a imagem');
    expect(a.store.data.goal('avengers').customImage, isNotNull);
  });

  testWidgets('a race counts once it has a photo', (t) async {
    final a = await pumpApp(t, today: const Day(2027, 3, 14));
    await openGoal(t, 'Correr 5 km por mês');
    await tapText(t, 'Adicionar prova');
    await type(t, 'Nome da prova', 'Corrida BAI');
    await type(t, 'Distância em km', '5');
    await tapText(t, 'Guardar');
    expect(find.text('Sem foto, ainda não conta'), findsOneWidget);
    await tapText(t, 'Corrida BAI');
    await tapText(t, 'Tirar foto');
    await tapText(t, 'Guardar');
    expect(find.text('Conta para março'), findsOneWidget);
    expect(goalFraction(a.store.data, a.store.data.goal('monthly_race')), closeTo(1 / 12, 1e-9));
  });
  testWidgets('the Tchaco calendar opens, or says why not', (t) async {
    final a = await pumpApp(t);
    a.device.linksWork = false;
    await openGoal(t, 'Correr 5 km por mês');
    await tapText(t, 'Ver calendário da Tchaco');
    expect(a.device.opened, ['https://www.tchacosport.ao/eventos']);
    expect(find.text('Não foi possível abrir a página. Verifica a internet.'), findsOneWidget);
  });

  testWidgets('the eight diary buttons', (t) async {
    await pumpApp(t);
    await tapText(t, 'Diário');
    for (final b in ['Dancei', 'Fui ao ginásio', 'Estudei inglês', 'Comprei roupa', 'Disse não', 'Comuniquei bem', 'Corri', 'Outro']) {
      expect(find.text(b), findsOneWidget, reason: b);
    }
  });
  testWidgets('dancing is saved with or without a photo', (t) async {
    final a = await pumpApp(t);
    await tapText(t, 'Diário');
    await tapText(t, 'Dancei');
    await type(t, 'Que dança? Por exemplo, kizomba', 'Kizomba');
    await tapText(t, 'Guardar');
    expect(find.text('Kizomba'), findsOneWidget);
    await tapText(t, 'Dancei');
    await tapText(t, 'Tirar foto');
    await tapText(t, 'Guardar');
    expect(a.store.data.diary.map((e) => e.photo), [null, 'photo1.jpg']);
  });
  testWidgets('clothing keeps its type and rating', (t) async {
    final a = await pumpApp(t);
    await tapText(t, 'Diário');
    await tapText(t, 'Comprei roupa');
    await tapText(t, 'Sapatos');
    await tapText(t, 'Guardar');
    final e = a.store.data.diary.single;
    expect((e.clothingType, e.rating), ('shoes', 5));
  });
  testWidgets('a deleted record asks first', (t) async {
    final a = await pumpApp(t, data: readyData().copyWith(diary: [
      const DiaryEntry(id: 'e', day: Day(2027, 1, 1), type: DiaryType.dance, text: 'Semba'),
    ]));
    await tapText(t, 'Diário');
    await tapText(t, 'Semba');
    await tapText(t, 'Apagar');
    expect(a.store.data.diary.length, 1);
    await tapOn(t, find.text('Apagar').last);
    expect(a.store.data.diary, isEmpty);
  });
  testWidgets('quarter review shows the records and saves four percentages', (t) async {
    final a = await pumpApp(t, today: const Day(2027, 3, 31), data: readyData().copyWith(diary: [
      const DiaryEntry(id: 'e', day: Day(2027, 2, 1), type: DiaryType.dance, text: 'Semba'),
      const DiaryEntry(id: 'c', day: Day(2027, 2, 1), type: DiaryType.clothing, clothingType: 'shirt', rating: 8),
    ]));
    await tapText(t, 'Avalia o 1.º trimestre');
    await reveal(t, 'Semba');
    await reveal(t, '1 peça, nota média 8');
    for (var i = 0; i < 4; i++) {
      await tapOn(t, find.byType(Slider).at(i));
    }
    await tapText(t, 'Guardar');
    expect(a.store.data.quarterScores.keys, {'communication', 'dance', 'say_no', 'dress'});
  });
}
