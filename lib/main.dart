import 'dart:async';
import 'dart:io';

import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'data/json_store.dart';
import 'data/photo_store.dart';
import 'domain/day.dart';
import 'l10n/app_localizations.dart';
import 'notifications/android_gateway.dart';
import 'notifications/notification_service.dart';
import 'phone.dart';
import 'state/app_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  final dir = Directory(p.join((await getApplicationDocumentsDirectory()).path, 'meu2027'));
  final firstUse = !await dir.exists();
  final store = AppStore(
    json: JsonStore(dir),
    photos: PhotoStore(Directory(p.join(dir.path, 'photos'))),
    today: () => Day.fromDateTime(DateTime.now()),
  );
  try {
    await store.init();
  } on FormatException {
    store.unreadable = true;
  }

  final tapped = ValueNotifier<String?>(null);
  final gateway = AndroidGateway(
    channelName: () => lookupL10n(Locale(store.data.settings.language)).notifications,
  );
  final reminders = NotificationService(gateway, now: DateTime.now);
  final phone = Phone(store, gateway, reminders);
  try {
    await gateway.init((payload) => tapped.value = payload);
  } catch (_) {
    // Settings shows that notifications are off; the rest works without them.
  }

  // Wait for a pause in the changes before scheduling again.
  Timer? pause;
  store.onChanged = (d) {
    pause?.cancel();
    pause = Timer(const Duration(seconds: 1), () => reminders.sync(d));
  };

  runApp(MeuApp(store: store, photoSource: PhonePhotos(), device: phone, tapped: tapped));

  if (store.unreadable) return;
  if (firstUse) {
    await dir.create(recursive: true);
    try {
      await gateway.requestPermission();
    } catch (_) {
      // Settings offers it again.
    }
  }
  await reminders.sync(store.data);
}
