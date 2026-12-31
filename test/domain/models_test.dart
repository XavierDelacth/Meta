import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:minha_app/domain/models.dart';
import 'package:minha_app/domain/seed.dart';

import 'fixtures.dart';

void main() {
  test('seed weights total 100%', () {
    expect(seedData().goals.fold(0, (s, g) => s + g.weight), 10000);
  });
  test('seed ids are unique', () {
    final ids = seedData().goals.map((g) => g.id).toList();
    expect(ids.toSet().length, ids.length);
  });
  test('json round trip keeps every field', () {
    final full = fullData();
    final again = AppData.fromJson(
      jsonDecode(jsonEncode(full.toJson())) as Map<String, Object?>,
    );
    expect(again.toJson(), full.toJson());
    expect(again.interviews.single.startedOn, full.interviews.single.startedOn);
    expect(again.thesis.reviews[1]!.professor, 7);
    expect(again.settings.disabledReminders, {ReminderKind.backup});
  });
  test('newer schema is refused', () {
    expect(
      () => AppData.fromJson({...fullData().toJson(), 'schemaVersion': 2}),
      throwsFormatException,
    );
  });
  test('broken content is a FormatException, not a type error', () {
    expect(
      () => AppData.fromJson({...fullData().toJson(), 'goals': 'x'}),
      throwsFormatException,
    );
  });
}
