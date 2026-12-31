import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../domain/day.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../notifications/reminder_copy.dart' as copy;
import '../../state/app_store.dart';

abstract class PhotoSource {
  /// Null when the user cancels.
  Future<File?> camera();
  Future<File?> gallery();

  /// A photo taken just before Android closed the app.
  Future<File?> recoverLost();
}

/// The parts of the phone that screens use.
abstract class Device {
  Future<bool> openLink(String url);
  Future<bool> notificationsAllowed();
  Future<bool> askNotifications();
  Future<void> testNotification(String title, String body);
  Future<void> shareBackup();
  Future<File?> pickBackup();
}

class AppScope extends InheritedNotifier<AppStore> {
  const AppScope({
    super.key,
    required AppStore store,
    required this.photoSource,
    required this.device,
    required super.child,
  }) : super(notifier: store);

  final PhotoSource photoSource;
  final Device device;

  static AppScope of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<AppScope>()!;
}

extension AppContext on BuildContext {
  AppStore get store => AppScope.of(this).notifier!;
  AppData get data => store.data;
  Day get today => store.today();
  String get lang => data.settings.language;
  L10n get l => L10n.of(this);
  PhotoSource get photoSource => AppScope.of(this).photoSource;
  Device get device => AppScope.of(this).device;

  String goalName(Goal g) => copy.goalTitle(g, lang);
  String goalNameOf(String id) => goalName(data.goal(id));

  void snack(String text) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  /// False, with an explanation, once the year is closed.
  bool ensureOpen() {
    if (!store.readOnly) return true;
    snack(l.yearClosed);
    return false;
  }

  Future<void> openLink(String url) async {
    final failed = l.linkFailed;
    if (!await device.openLink(url) && mounted) snack(failed);
  }
}
