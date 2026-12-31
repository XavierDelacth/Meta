import 'dart:io';

import 'package:path/path.dart' as p;

int _counter = 0;

/// Unique within this phone; used for records and photo files.
String newId() => '${DateTime.now().microsecondsSinceEpoch}-${_counter++}';

/// The app's own copies of photos.
class PhotoStore {
  PhotoStore(this.dir);

  final Directory dir;

  Future<String> add(File source) async {
    await dir.create(recursive: true);
    final ext = p.extension(source.path).toLowerCase();
    final name = '${newId()}${ext.isEmpty ? '.jpg' : ext}';
    await source.copy(file(name).path);
    return name;
  }

  File file(String name) => File(p.join(dir.path, p.basename(name)));

  File get _target => File(p.join(dir.path, '.target'));

  /// Notes which form is waiting for the camera.
  Future<void> rememberTarget(String target) async {
    await dir.create(recursive: true);
    await _target.writeAsString(target, flush: true);
  }

  /// Returns the waiting form, once.
  Future<String?> takeTarget() async {
    if (!await _target.exists()) return null;
    final t = await _target.readAsString();
    await _target.delete();
    return t;
  }

  Future<void> delete(String name) async {
    final f = file(name);
    if (await f.exists()) await f.delete();
  }
}
