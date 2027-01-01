import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'state/app_store.dart';
import 'ui/achievements/achievements_page.dart';
import 'ui/balance/balance_page.dart';
import 'ui/challenges/challenges_page.dart';
import 'ui/common/forms.dart';
import 'ui/common/navigation.dart';
import 'ui/common/scope.dart';
import 'ui/common/themes.dart';
import 'ui/common/widgets.dart';
import 'ui/diary/diary_screen.dart';
import 'ui/goals/goals_screen.dart';
import 'ui/health/charts_page.dart';
import 'ui/health/water.dart';
import 'ui/home/home_screen.dart';
import 'ui/quarter/quarter_review_page.dart';
import 'ui/settings/settings_page.dart';
import 'ui/timeline/timeline_page.dart';
import 'ui/week/week_screen.dart';

class MeuApp extends StatelessWidget {
  const MeuApp({
    super.key,
    required this.store,
    required this.photoSource,
    required this.device,
    this.tapped,
  });

  final AppStore store;
  final PhotoSource photoSource;
  final Device device;

  /// Content of the notification that was tapped.
  final ValueNotifier<String?>? tapped;

  @override
  Widget build(BuildContext context) => AppScope(
        store: store,
        photoSource: photoSource,
        device: device,
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            final s = store.data.settings;
            return MaterialApp(
              title: 'Meu 2027',
              debugShowCheckedModeBanner: false,
              locale: s.language == 'en' ? const Locale('en') : const Locale('pt', 'PT'),
              supportedLocales: const [Locale('pt', 'PT'), Locale('en')],
              localizationsDelegates: const [L10n.delegate, ...GlobalMaterialLocalizations.delegates],
              theme: buildTheme(s.theme, Brightness.light),
              darkTheme: buildTheme(s.theme, Brightness.dark),
              home: store.unreadable ? const BrokenScreen() : Shell(tapped: tapped),
            );
          },
        ),
      );
}

class Shell extends StatefulWidget {
  const Shell({super.key, this.tapped});

  final ValueNotifier<String?>? tapped;

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with WidgetsBindingObserver {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.tapped?.addListener(_onTapped);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _recoverPhoto();
      _onTapped();
    });
  }

  @override
  void dispose() {
    widget.tapped?.removeListener(_onTapped);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// The date may have changed while the app was in the background.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) setState(() {});
  }

  Future<void> _recoverPhoto() async {
    final photos = context.store.photos;
    final source = context.photoSource;
    try {
      final file = await source.recoverLost();
      final target = await photos.takeTarget();
      if (file == null || target == null) return;
      final name = await photos.add(file);
      if (!mounted) return;
      context.snack(context.l.photoRecovered);
      await openPhotoTarget(context, target, name);
    } catch (_) {
      // Nothing to recover is the normal case.
    }
  }

  void _onTapped() {
    final payload = widget.tapped?.value;
    if (payload == null || !mounted) return;
    widget.tapped!.value = null;
    final [text, ...rest] = payload.split('|');
    final goal = rest.firstOrNull ?? '';
    if (goal.isNotEmpty && context.data.goals.any((g) => g.id == goal)) {
      openGoal(context, goal);
      return;
    }
    switch (text) {
      case 'report':
        setState(() => _tab = 2);
      case 'quarterReview':
        push(context, QuarterReviewPage(context.today.year == 2027 ? context.today.addDays(-20).quarter : 4));
      case 'weightClose':
        openGoal(context, 'weight');
      case 'challengeAsk' || 'challengeKept' || 'challengeMissed' || 'challengeOpen'
          when context.data.challenges.any((c) => c.id == goal):
        push(context, ChallengePage(goal));
      case 'waterMissing':
        openForm(context, const WaterForm());
      case 'raceMissing':
        openGoal(context, 'monthly_race');
      case 'interviewTomorrow' || 'interviewToday' || 'interviewAnswer':
        openGoal(context, 'job');
      case 'backup':
        push(context, const SettingsPage());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    // Rebuilds when the data or the date changes.
    context.data;
    return PopScope(
      canPop: _tab == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) setState(() => _tab = 0);
      },
      child: Scaffold(
        // Keyed by date, so a day that changed in the background shows.
        body: KeyedSubtree(key: ValueKey(context.today), child: switch (_tab) {
          0 => const HomeScreen(),
          1 => const GoalsScreen(),
          2 => const DiaryScreen(),
          3 => const WeekScreen(),
          _ => const MoreScreen(),
        }),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: [
            NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home), label: l.home),
            NavigationDestination(icon: const Icon(Icons.flag_outlined), selectedIcon: const Icon(Icons.flag), label: l.goals),
            NavigationDestination(icon: const Icon(Icons.edit_note), label: l.diary),
            NavigationDestination(icon: const Icon(Icons.view_week_outlined), selectedIcon: const Icon(Icons.view_week), label: l.week),
            NavigationDestination(icon: const Icon(Icons.menu), label: l.more),
          ],
        ),
      ),
    );
  }
}

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.more)),
      body: PageBody(
        children: [
          Panel(
            children: [
              for (final (icon, title, page) in [
                (Icons.calendar_month_outlined, l.timeline, const TimelinePage()),
                (Icons.local_fire_department_outlined, l.challenges, const ChallengesPage()),
                (Icons.military_tech_outlined, l.achievements, const AchievementsPage()),
                (Icons.bar_chart, l.charts, const ChartsPage()),
                (Icons.emoji_events_outlined, l.balance, const BalancePage()),
                (Icons.settings_outlined, l.settings, const SettingsPage()),
              ])
                PanelRow(
                  title: title,
                  leading: Icon(icon, color: context.colors.track),
                  onTap: () => push(context, page),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Shown instead of the app when the saved year cannot be opened, so nothing
/// overwrites it.
class BrokenScreen extends StatelessWidget {
  const BrokenScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: PageBody(
            children: [
              const SizedBox(height: 48),
              Icon(Icons.warning_amber_rounded, size: 48, color: context.colors.accent),
              const SizedBox(height: 16),
              Text(context.l.dataBroken, textAlign: TextAlign.center, style: context.text.headlineMedium),
              const SizedBox(height: 10),
              Text(context.l.dataBrokenBody, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              const BackupPanel(canExport: false),
            ],
          ),
        ),
      );
}
