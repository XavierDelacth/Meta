import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../domain/models.dart';

/// Keeps the current data and the previous version, so a save that is cut
/// short never loses the year.
class JsonStore {
  JsonStore(this.dir);

  final Directory dir;
  Future<void> _last = Future.value();
  bool _mainIsGood = true;

  File get _main => File(p.join(dir.path, 'data.json'));
  File get _backup => File(p.join(dir.path, 'data.json.bak'));
  File get _temp => File(p.join(dir.path, 'data.json.tmp'));

  /// Null on first use. Throws [FormatException] if nothing can be read.
  Future<AppData?> load() async {
    Object? error;
    for (final file in [_main, _backup]) {
      if (!await file.exists()) continue;
      try {
        final json = jsonDecode(await file.readAsString());
        final data = AppData.fromJson((json as Map).cast<String, Object?>());
        _mainIsGood = file.path == _main.path;
        return data;
      } catch (e) {
        error = e;
      }
    }
    if (error != null) throw FormatException('Saved data is unreadable: $error');
    return null;
  }

  /// Saves run one after another, in the order they were asked for.
  Future<void> save(AppData d) {
    final text = jsonEncode(d.toJson());
    final next = _last.then((_) => _write(text));
    _last = next.catchError((_) {});
    return next;
  }

  Future<void> _write(String text) async {
    await dir.create(recursive: true);
    await _temp.writeAsString(text, flush: true);
    if (_mainIsGood && await _main.exists()) await _main.rename(_backup.path);
    await _temp.rename(_main.path);
    _mainIsGood = true;
  }
}
