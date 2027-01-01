import '../domain/models.dart';
import '../domain/reminders.dart';
import 'reminder_copy.dart';

/// What the app needs from the phone's notifications.
abstract class NotificationGateway {
  Future<void> init(void Function(String payload) onTap);
  Future<bool> requestPermission();
  Future<bool> isAllowed();

  /// The phone's own page, for when Android no longer asks.
  Future<void> openSettings();
  Future<void> cancelAll();
  Future<void> schedule(int id, DateTime at, String title, String body, String payload);
  Future<void> showTest(String title, String body);
}

class NotificationService {
  NotificationService(this.gateway, {required this.now});

  final NotificationGateway gateway;
  final DateTime Function() now;
  AppData? _next;
  Future<void>? _running;

  /// Replaces everything scheduled. Calls made meanwhile collapse into one
  /// more run with the latest data.
  Future<void> sync(AppData d) {
    _next = d;
    return _running ??= _run().whenComplete(() => _running = null);
  }

  Future<void> _run() async {
    while (_next != null) {
      final d = _next!;
      _next = null;
      try {
        await gateway.cancelAll();
        if (!await gateway.isAllowed()) continue;
        final all = buildReminders(d, now());
        for (var i = 0; i < all.length && _next == null; i++) {
          final r = all[i];
          final c = reminderCopy(r, d);
          await gateway.schedule(i + 1, r.at, c.title, c.body, payloadFor(r));
        }
      } catch (_) {
        // Reminders are a help, never a reason for the app to stop. Settings
        // shows whether they are allowed.
      }
    }
  }
}

/// Read back by the app when the notification is tapped.
String payloadFor(Reminder r) => [r.text.name, r.challenge?.id ?? r.goalId ?? ''].join('|');
