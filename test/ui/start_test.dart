import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:minha_app/data/backup.dart';
import 'package:minha_app/data/json_store.dart';
import 'package:minha_app/data/photo_store.dart';
import 'package:minha_app/domain/day.dart';
import 'package:minha_app/domain/models.dart';
import 'package:minha_app/state/app_store.dart';
import 'package:minha_app/ui/common/forms.dart';

import 'helpers.dart';

void main() {
  for (final (payload, seen) in [
    ('today|angotic', 'Adiciona uma foto para concluir.'),
    ('report|', 'O que fizeste?'),
    ('quarterReview|', 'Avaliação do 1.º trimestre'),
    ('weightClose|', 'Perder 40 kg'),
    ('raceMissing|', 'Adicionar prova'),
    ('interviewAnswer|', 'Fui chamado para uma entrevista'),
    ('backup|', 'Exportar cópia'),
    ('unknown|gone', 'do que prometeste'),
  ]) {
    testWidgets('tapping the notification "$payload" opens its screen', (t) async {
      final tapped = ValueNotifier<String?>(null);
      await pumpApp(t, today: const Day(2027, 3, 31), tapped: tapped);
      tapped.value = payload;
      await t.pumpAndSettle();
      expect(find.text(seen), findsWidgets);
    });
  }

  testWidgets('a notification that started the app also opens its screen', (t) async {
    await pumpApp(t, tapped: ValueNotifier('today|angotic'));
    expect(find.text('Adiciona uma foto para concluir.'), findsOneWidget);
  });

  testWidgets('unreadable data shows a way out, and a restored copy opens the app', (t) async {
    final a = await pumpApp(t, unreadable: true);
    expect(find.text('Importar cópia'), findsOneWidget);
    expect(find.text('Exportar cópia'), findsNothing);
    expect(find.text('do que prometeste'), findsNothing);
    await a.store.replaceAll(readyData());
    await t.pumpAndSettle();
    expect(find.text('do que prometeste'), findsOneWidget);
  });

  testWidgets('a missing photo keeps its place on the page', (t) async {
    await pumpApp(
      t,
      today: const Day(2027, 6, 8),
      data: readyData().copyWith(exams: {'physics2': const ExamRecord(exam: 12, photos: ['gone.jpg'])}),
    );
    await openGoal(t, 'Física 2');
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await t.pumpAndSettle();
    expect(t.getSize(find.byType(PhotoView)).width, greaterThan(300));
  });

  test('restoring over unreadable files keeps them until the copy is safe', () async {
    final dir = Directory.systemTemp.createTempSync('meu2027');
    addTearDown(() => dir.deleteSync(recursive: true));
    final photos = PhotoStore(Directory('${dir.path}/photos'));
    final zip = await exportBackup(readyData(), photos, Directory('${dir.path}/out'), const Day(2027, 3, 1));
    File('${dir.path}/data.json').writeAsStringSync('{bad');
    final store = AppStore(json: JsonStore(dir), photos: photos, today: () => const Day(2027, 3, 1));
    await expectLater(store.init(), throwsFormatException);
    store.unreadable = true;
    await importBackup(zip, store);
    expect(store.unreadable, isFalse);
    expect((await JsonStore(dir).load())!.startKg, 120);
  });
}
