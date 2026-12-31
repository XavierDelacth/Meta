import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minha_app/data/backup.dart';
import 'package:minha_app/data/json_store.dart';
import 'package:minha_app/data/photo_store.dart';
import 'package:minha_app/domain/day.dart';
import 'package:minha_app/domain/models.dart';
import 'package:minha_app/domain/seed.dart';
import 'package:minha_app/state/app_store.dart';

const _today = Day(2027, 6, 11);

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('meu2027'));
  tearDown(() => dir.deleteSync(recursive: true));

  Future<AppStore> store(String name) async {
    final d = Directory('${dir.path}/$name')..createSync();
    final s = AppStore(json: JsonStore(d), photos: PhotoStore(Directory('${d.path}/photos')), today: () => _today);
    await s.init();
    return s;
  }

  Future<AppStore> withPhoto(String name) async {
    final s = await store(name);
    final p = await s.photos.add(File('${dir.path}/s.jpg')..writeAsBytesSync([7, 8, 9]));
    s.complete('angotic', _today, p);
    await s.flush();
    return s;
  }

  File zip(Map<String, List<int>> files) {
    final a = Archive();
    files.forEach((n, b) => a.addFile(ArchiveFile(n, b.length, b)));
    return File('${dir.path}/t.zip')..writeAsBytesSync(ZipEncoder().encode(a));
  }

  test('a backup restores records and photos on another phone', () async {
    final a = await withPhoto('a');
    final file = await exportBackup(a.data, a.photos, dir, _today);
    expect(file.path, endsWith('meu-2027-2027-06-11.zip'));
    final b = await store('b');
    await importBackup(file, b);
    expect(b.data.toJson(), a.data.toJson());
    expect(b.photos.file(b.data.completions['angotic']!.photo).readAsBytesSync(), [7, 8, 9]);
    expect((await JsonStore(Directory('${dir.path}/b')).load())!.toJson(), a.data.toJson());
  });

  test('restoring removes photos that are no longer used', () async {
    final a = await withPhoto('a');
    final old = a.data.completions['angotic']!.photo;
    final empty = await store('b');
    final file = await exportBackup(empty.data, empty.photos, dir, _today);
    await importBackup(file, a);
    expect(a.data.completions, isEmpty);
    expect(a.photos.file(old).existsSync(), isFalse);
  });

  test('bad files are refused and nothing changes', () async {
    final a = await withPhoto('a');
    final before = jsonEncode(a.data.toJson());
    final good = await exportBackup(a.data, a.photos, dir, _today);
    final bytes = good.readAsBytesSync();
    List<int> data(AppData d, [Map<String, Object?> extra = const {}]) =>
        utf8.encode(jsonEncode({...d.toJson(), ...extra}));

    final bad = <String, File>{
      'text': File('${dir.path}/x.txt')..writeAsStringSync('hello'),
      'truncated': File('${dir.path}/c.zip')..writeAsBytesSync(bytes.sublist(0, bytes.length ~/ 2)),
    };
    for (final e in bad.entries) {
      await expectLater(importBackup(e.value, a), throwsA(isA<BackupException>()), reason: e.key);
    }
    for (final files in [
      {'data.json': data(seedData(), {'schemaVersion': 2})},
      {'data.json': data(a.data)}, // its photo is missing
      {'data.json': data(seedData()), '../x': [1]},
      {'other.json': data(seedData())},
    ]) {
      await expectLater(importBackup(zip(files), a), throwsA(isA<BackupException>()), reason: '${files.keys}');
    }
    expect(jsonEncode(a.data.toJson()), before);
    expect(a.photos.file(a.data.completions['angotic']!.photo).existsSync(), isTrue);
  });
}
