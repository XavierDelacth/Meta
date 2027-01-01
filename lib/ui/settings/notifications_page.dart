import 'package:material_ui/material_ui.dart';

import '../../domain/models.dart';
import '../common/scope.dart';
import '../common/themes.dart';
import '../common/widgets.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> with WidgetsBindingObserver {
  bool? _allowed;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Back from the phone settings, where they may have been allowed.
  @override
  Future<void> didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state != AppLifecycleState.resumed || _allowed != false) return;
    final device = context.device;
    if (await device.notificationsAllowed()) await _refresh(device.askNotifications());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_allowed == null) _refresh(context.device.notificationsAllowed());
  }

  Future<void> _refresh(Future<bool> answer) async {
    final v = await answer;
    if (mounted) setState(() => _allowed = v);
  }

  Future<void> _time(bool morning) async {
    final store = context.store;
    final s = store.data.settings;
    final t = await showTimePicker(
      context: context,
      initialTime: morning
          ? TimeOfDay(hour: s.morningHour, minute: s.morningMinute)
          : TimeOfDay(hour: s.eveningHour, minute: s.eveningMinute),
    );
    if (t == null) return;
    store.updateSettings(
      morning
          ? s.copyWith(morningHour: t.hour, morningMinute: t.minute)
          : s.copyWith(eveningHour: t.hour, eveningMinute: t.minute),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final store = context.store;
    final s = context.data.settings;
    final allowed = _allowed ?? true;
    String clock(int h, int m) => '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
    final kinds = {
      ReminderKind.datedGoal: l.kDated,
      ReminderKind.book: l.kBook,
      ReminderKind.grade: l.kGrade,
      ReminderKind.report: l.kReport,
      ReminderKind.quarter: l.kQuarter,
      ReminderKind.weight: l.kWeight,
      ReminderKind.race: l.kRace,
      ReminderKind.interview: l.kInterview,
      ReminderKind.backup: l.kBackup,
      ReminderKind.water: l.kWater,
      ReminderKind.challenge: l.kChallenge,
    };
    return Scaffold(
      appBar: AppBar(title: Text(l.notifications)),
      body: PageBody(
        children: [
          Panel(
            children: [
              PanelRow(
                title: allowed ? l.notifOn : l.notifOff,
                leading: Icon(
                  allowed ? Icons.notifications_active_outlined : Icons.notifications_off_outlined,
                  color: allowed ? context.colors.done : context.colors.accent,
                ),
                onTap: allowed ? null : () => _refresh(context.device.askNotifications()),
              ),
              if (allowed)
                PanelRow(
                  title: l.notifTest,
                  leading: Icon(Icons.send_outlined, color: context.colors.track),
                  onTap: () => context.device.testNotification(l.notifTestTitle, l.notifTestBody),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Panel(
            children: [
              PanelRow(
                title: l.morningTime,
                trailing: Text(clock(s.morningHour, s.morningMinute), style: context.text.titleLarge),
                onTap: () => _time(true),
              ),
              PanelRow(
                title: l.eveningTime,
                trailing: Text(clock(s.eveningHour, s.eveningMinute), style: context.text.titleLarge),
                onTap: () => _time(false),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Panel(
            children: [
              for (final k in kinds.entries)
                SwitchListTile(
                  title: Text(k.value, style: context.text.titleMedium),
                  value: !s.disabledReminders.contains(k.key),
                  onChanged: (on) => store.updateSettings(
                    s.copyWith(
                      disabledReminders: on
                          ? ({...s.disabledReminders}..remove(k.key))
                          : {...s.disabledReminders, k.key},
                    ),
                  ),
                ),
            ],
          ),
          SectionTitle(l.notifHelpTitle),
          Text(l.notifHelpBody, style: context.text.bodyMedium),
        ],
      ),
    );
  }
}
