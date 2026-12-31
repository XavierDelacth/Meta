import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:minha_app/data/json_store.dart';
import 'package:minha_app/data/photo_store.dart';
import 'package:minha_app/domain/seed.dart';

import '../domain/fixtures.dart';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('meu2027'));
  tearDown(() => dir.deleteSync(recursive: true));
  File f(String n) => File('${dir.path}/$n');

  test('no file gives null', () async => expect(await JsonStore(dir).load(), isNull));
  test('what is saved is loaded', () async {
    await JsonStore(dir).save(fullData());
    expect((await JsonStore(dir).load())!.toJson(), fullData().toJson());
  });
  test('a save cut short falls back to the previous one', () async {
    final s = JsonStore(dir);
    await s.save(fullData());
    await s.save(seedData());
    f('data.json').writeAsStringSync('{"goals": [');
    expect((await JsonStore(dir).load())!.toJson(), fullData().toJson());
  });
  test('killed between the two renames: the backup opens', () async {
    final s = JsonStore(dir);
    await s.save(fullData());
    f('data.json').renameSync('${dir.path}/data.json.bak');
    expect((await JsonStore(dir).load())!.toJson(), fullData().toJson());
  });
  test('two unreadable files throw and stay untouched', () async {
    f('data.json').writeAsStringSync('a');
    f('data.json.bak').writeAsStringSync('b');
    await expectLater(JsonStore(dir).load(), throwsFormatException);
    expect(f('data.json').readAsStringSync(), 'a');
    expect(f('data.json.bak').readAsStringSync(), 'b');
  });
  test('a broken main file never replaces a good backup', () async {
    final s = JsonStore(dir);
    await s.save(fullData());
    await s.save(fullData());
    f('data.json').writeAsStringSync('broken');
    final again = JsonStore(dir);
    await again.load();
    await again.save(seedData());
    expect(jsonDecode(f('data.json.bak').readAsStringSync()), jsonDecode(jsonEncode(fullData().toJson())));
  });
  test('quick saves keep their order', () async {
    final s = JsonStore(dir);
    for (var i = 0; i < 20; i++) {
      s.save(seedData().copyWith(startKg: 100.0 + i));
    }
    await s.save(seedData().copyWith(startKg: 200));
    expect((await JsonStore(dir).load())!.startKg, 200);
  });
  test('a photo survives deletion of its source', () async {
    final src = f('camera.jpg')..writeAsBytesSync([1, 2, 3]);
    final photos = PhotoStore(Directory('${dir.path}/photos'));
    final name = await photos.add(src);
    src.deleteSync();
    expect(photos.file(name).readAsBytesSync(), [1, 2, 3]);
    await photos.delete(name);
    expect(photos.file(name).existsSync(), isFalse);
    await photos.delete(name);
  });
}
