import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;

import '../domain/day.dart';
import '../domain/models.dart';
import '../state/app_store.dart';
import 'photo_store.dart';

class BackupException implements Exception {
  const BackupException(this.reason);

  final String reason;
  @override
  String toString() => 'BackupException: $reason';
}

/// Writes `meu-2027-<date>.zip` with the data and every photo in use.
Future<File> exportBackup(AppData d, PhotoStore photos, Directory out, Day today) async {
  final archive = Archive();
  final json = utf8.encode(jsonEncode(d.toJson()));
  archive.addFile(ArchiveFile('data.json', json.length, json));
  for (final name in d.photoNames) {
    final bytes = await photos.file(name).readAsBytes();
    archive.addFile(ArchiveFile('photos/$name', bytes.length, bytes));
  }
  await out.create(recursive: true);
  final file = File(p.join(out.path, 'meu-2027-${today.iso}.zip'));
  return file.writeAsBytes(ZipEncoder().encode(archive), flush: true);
}

/// Checks the whole file before touching anything. Throws [BackupException].
Future<void> importBackup(File zip, AppStore store) async {
  final AppData data;
  final photos = <String, List<int>>{};
  try {
    final archive = ZipDecoder().decodeBytes(await zip.readAsBytes(), verify: true);
    List<int>? json;
    for (final f in archive.files.where((f) => f.isFile)) {
      if (f.name == 'data.json') {
        json = f.content;
      } else if (RegExp(r'^photos/[\w.-]+$').hasMatch(f.name)) {
        photos[f.name.substring('photos/'.length)] = f.content;
      } else {
        throw BackupException('Unexpected file ${f.name}');
      }
    }
    if (json == null) throw const BackupException('No data.json');
    data = AppData.fromJson((jsonDecode(utf8.decode(json)) as Map).cast<String, Object?>());
  } on BackupException {
    rethrow;
  } catch (e) {
    throw BackupException('$e');
  }
  final missing = data.photoNames.difference(photos.keys.toSet());
  if (missing.isNotEmpty) throw BackupException('Missing photos: $missing');

  final before = store.data.photoNames;
  final added = <String>[];
  try {
    await store.photos.dir.create(recursive: true);
    for (final name in data.photoNames) {
      final file = store.photos.file(name);
      if (await file.exists()) continue;
      added.add(name);
      await file.writeAsBytes(photos[name]!, flush: true);
    }
    await store.replaceAll(data);
  } catch (e) {
    for (final name in added) {
      await store.photos.delete(name);
    }
    throw BackupException('$e');
  }
  for (final name in before.difference(data.photoNames)) {
    await store.photos.delete(name);
  }
}
