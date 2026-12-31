import 'package:flutter_test/flutter_test.dart';
import 'package:minha_app/domain/day.dart';
import 'package:minha_app/domain/models.dart';
import 'package:minha_app/domain/progress.dart';
import 'package:minha_app/ui/common/forms.dart';

import 'helpers.dart';

const _today = Day(2027, 5, 10);

const _old = Achievement(
  id: 'a',
  name: 'Primeiro salário',
  day: Day(2027, 2, 3),
  photo: 'a.jpg',
  place: 'Luanda',
  description: 'Paguei um almoço à família.',
);

Future<TestApp> _open(WidgetTester t, {AppData? data, String? lostFor}) async {
  final a = await pumpApp(t, today: _today, data: data, lostFor: lostFor);
  await tapText(t, 'Mais');
  await tapText(t, 'Conquistas');
  return a;
}

void main() {
  test('data saved before achievements existed still opens; new data survives', () {
    final j = readyData().toJson()..remove('achievements');
    expect(AppData.fromJson(j).achievements, isEmpty);
    final d = readyData().copyWith(achievements: [_old]);
    expect(AppData.fromJson(d.toJson()).achievements.single.toJson(), _old.toJson());
    expect(d.photoNames, contains('a.jpg')); // so it is in the backup and never cleaned up
  });

  testWidgets('name and photo are needed, the rest is not', (t) async {
    final a = await _open(t);
    expect(find.textContaining('Ainda não tens conquistas'), findsOneWidget);
    await tapText(t, 'Adicionar conquista');
    await tapText(t, 'Guardar');
    expect(find.text('Escreve o nome da conquista.'), findsOneWidget);
    await type(t, 'Nome da conquista', 'Tirei a carta');
    await tapText(t, 'Guardar');
    expect(find.text('Adiciona uma foto da conquista.'), findsOneWidget);
    await tapText(t, 'Tirar foto');
    await tapText(t, 'Guardar');
    final x = a.store.data.achievements.single;
    expect((x.name, x.day, x.photo, x.place, x.description), ('Tirei a carta', _today, 'photo1.jpg', '', ''));
    expect(find.text('Tirei a carta'), findsOneWidget);
    expect(totalPercent(a.store.data), 0);
  });

  testWidgets('newest first, with photo and details', (t) async {
    await _open(
      t,
      data: readyData().copyWith(achievements: [
        _old,
        const Achievement(id: 'b', name: 'Tirei a carta', day: Day(2027, 4, 1), photo: 'b.jpg'),
      ]),
    );
    expect(find.byType(PhotoView), findsNWidgets(2));
    expect(find.text('Paguei um almoço à família.'), findsOneWidget);
    expect(find.text('3 fev, Luanda'), findsOneWidget);
    expect(t.getTopLeft(find.text('Tirei a carta')).dy, lessThan(t.getTopLeft(find.text('Primeiro salário')).dy));
  });

  testWidgets('edited and deleted', (t) async {
    final a = await _open(t, data: readyData().copyWith(achievements: [_old]));
    await tapText(t, 'Primeiro salário');
    await type(t, 'Nome da conquista', 'Primeiro ordenado');
    await tapText(t, 'Guardar');
    expect(a.store.data.achievements.single.name, 'Primeiro ordenado');
    expect(a.store.data.achievements.single.day, _old.day);
    await tapText(t, 'Primeiro ordenado');
    await tapText(t, 'Apagar');
    await tapOn(t, find.text('Apagar').last);
    expect(a.store.data.achievements, isEmpty);
  });

  testWidgets('a photo taken as Android closed the app comes back', (t) async {
    final a = await pumpApp(t, today: _today, lostFor: 'achievement:');
    await type(t, 'Nome da conquista', 'Tirei a carta');
    await tapText(t, 'Guardar');
    expect(a.store.data.achievements.single.photo, 'photo1.jpg');
  });
}
