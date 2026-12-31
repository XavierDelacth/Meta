import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:minha_app/app.dart';
import 'package:minha_app/data/json_store.dart';
import 'package:minha_app/data/photo_store.dart';
import 'package:minha_app/domain/day.dart';
import 'package:minha_app/domain/models.dart';
import 'package:minha_app/domain/seed.dart';
import 'package:minha_app/state/app_store.dart';
import 'package:minha_app/ui/common/scope.dart';

/// Keeps data in memory: real files do not finish inside widget tests.
class MemoryJson extends JsonStore {
  MemoryJson(this.saved) : super(Directory.systemTemp);
  AppData? saved;
  @override
  Future<AppData?> load() async => saved;
  @override
  Future<void> save(AppData d) async => saved = d;
}

class MemoryPhotos extends PhotoStore {
  MemoryPhotos() : super(Directory('${Directory.systemTemp.path}/none'));
  final names = <String>{};
  String? target;
  @override
  Future<void> rememberTarget(String t) async => target = t;
  @override
  Future<String?> takeTarget() async {
    final t = target;
    target = null;
    return t;
  }

  @override
  Future<String> add(File source) async {
    final n = 'photo${names.length + 1}.jpg';
    names.add(n);
    return n;
  }

  @override
  Future<void> delete(String name) async => names.remove(name);
}

class FakeSource implements PhotoSource {
  FakeSource([this.lost]);
  File? next = File('camera.jpg');
  File? lost;
  @override
  Future<File?> camera() async => next;
  @override
  Future<File?> gallery() async => next;
  @override
  Future<File?> recoverLost() async => lost;
}

class FakeDevice implements Device {
  final opened = <String>[];
  bool linksWork = true;
  bool notifications = true;
  int tests = 0;
  int asked = 0;
  File? picked;
  @override
  Future<bool> openLink(String url) async {
    opened.add(url);
    return linksWork;
  }

  @override
  Future<bool> notificationsAllowed() async => notifications;
  @override
  Future<bool> askNotifications() async {
    asked++;
    return notifications = true;
  }
  @override
  Future<void> testNotification(String title, String body) async => tests++;
  @override
  Future<void> shareBackup() async {}
  @override
  Future<File?> pickBackup() async => picked;
}

class TestApp {
  TestApp(this.store, this.photos, this.source, this.device);
  final AppStore store;
  final MemoryPhotos photos;
  final FakeSource source;
  final FakeDevice device;
}

/// The seed with its two starting questions already answered.
AppData readyData() => seedData().copyWith(startKg: 120, englishStart: EnglishLevel.a1);

Future<TestApp> pumpApp(
  WidgetTester t, {
  AppData? data,
  Day today = const Day(2027, 1, 1),
  Size size = const Size(390, 844),
  double textScale = 1,
  String? lostFor,
  ValueNotifier<String?>? tapped,
  bool unreadable = false,
  Day Function()? clock,
}) async {
  await initializeDateFormatting();
  t.view.physicalSize = size * 3;
  t.view.devicePixelRatio = 3;
  t.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  final photos = MemoryPhotos()..target = lostFor;
  final store = AppStore(json: MemoryJson(data ?? readyData()), photos: photos, today: clock ?? () => today);
  await store.init();
  store.unreadable = unreadable;
  final app = TestApp(store, photos, FakeSource(lostFor == null ? null : File('lost.jpg')), FakeDevice());
  await t.pumpWidget(const SizedBox());
  await t.pumpWidget(MeuApp(store: store, photoSource: app.source, device: app.device, tapped: tapped));
  await t.pumpAndSettle();
  return app;
}

Future<void> tapText(WidgetTester t, String text) => tapOn(t, find.text(text));

Future<void> tapOn(WidgetTester t, Finder f) async {
  await t.ensureVisible(f.first);
  await t.pumpAndSettle();
  await t.tap(f.first);
  await t.pumpAndSettle();
}

/// Scrolls lazily built lists until [text] exists.
Future<void> reveal(WidgetTester t, String text) async {
  await t.scrollUntilVisible(find.text(text), 200, scrollable: find.byType(Scrollable).hitTestable().first);
  await t.pumpAndSettle();
}

Future<void> openGoal(WidgetTester t, String title) async {
  await tapText(t, 'Metas');
  await reveal(t, title);
  await tapText(t, title);
}

Future<void> type(WidgetTester t, String label, String value) async {
  await t.enterText(find.widgetWithText(TextField, label), value);
  await t.pumpAndSettle();
}

Future<void> loadFonts() async {
  for (final (family, files) in [
    ('Barlow', ['Barlow-Regular', 'Barlow-Medium', 'Barlow-SemiBold', 'Barlow-Bold']),
    ('BarlowCondensed', ['BarlowCondensed-SemiBold', 'BarlowCondensed-Bold']),
  ]) {
    final loader = FontLoader(family);
    for (final f in files) {
      loader.addFont(File('assets/fonts/$f.ttf').readAsBytes().then((b) => ByteData.view(b.buffer)));
    }
    await loader.load();
  }
}
