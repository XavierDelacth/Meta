import 'package:material_ui/material_ui.dart';

import '../../data/backup.dart';
import '../../domain/models.dart';
import '../common/format.dart';
import '../common/forms.dart';
import '../common/navigation.dart';
import '../common/scope.dart';
import '../common/themes.dart';
import '../common/widgets.dart';
import '../goals/goal_page.dart';
import 'notifications_page.dart';
import 'weights_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final s = context.data.settings;
    final store = context.store;
    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: PageBody(
        children: [
          SectionTitle(l.language),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'pt', label: Text('Português')),
              ButtonSegment(value: 'en', label: Text('English')),
            ],
            selected: {s.language},
            onSelectionChanged: (v) => store.updateSettings(s.copyWith(language: v.first)),
          ),
          SectionTitle(l.appearance),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final (id, name) in [
                ('blue', l.themeBlue),
                ('green', l.themeGreen),
                ('sand', l.themeSand),
                ('ember', l.themeEmber),
                ('graphite', l.themeGraphite),
              ])
                Tooltip(
                  message: name,
                  child: Semantics(
                    button: true,
                    selected: s.theme == id,
                    child: InkResponse(
                      radius: 30,
                      onTap: () => store.updateSettings(s.copyWith(theme: id)),
                      child: Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: themeSwatch(id),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: s.theme == id ? context.colors.ink : context.colors.line,
                            width: s.theme == id ? 3 : 1,
                          ),
                        ),
                        child: s.theme == id ? const Icon(Icons.check, color: Colors.white) : null,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          SectionTitle(l.goals),
          Panel(
            children: [
              PanelRow(
                title: l.weights,
                subtitle: l.weightsHelp,
                leading: Icon(Icons.balance, color: context.colors.track),
                onTap: () => push(context, const WeightsPage()),
              ),
              PanelRow(
                title: l.dates,
                leading: Icon(Icons.edit_calendar_outlined, color: context.colors.track),
                onTap: () => push(context, const DatesPage()),
              ),
              PanelRow(
                title: l.notifications,
                leading: Icon(Icons.notifications_outlined, color: context.colors.track),
                onTap: () => push(context, const NotificationsPage()),
              ),
            ],
          ),
          SectionTitle(l.backup),
          const BackupPanel(),
        ],
      ),
    );
  }
}

class BackupPanel extends StatelessWidget {
  const BackupPanel({super.key, this.canExport = true});

  final bool canExport;

  Future<void> _export(BuildContext context) async {
    final failed = context.l.exportFailed;
    try {
      await context.device.shareBackup();
    } catch (_) {
      if (context.mounted) context.snack(failed);
    }
  }

  Future<void> _import(BuildContext context) async {
    final l = context.l;
    final store = context.store;
    final file = await context.device.pickBackup();
    if (file == null || !context.mounted) return;
    if (!await confirm(context, title: l.importTitle, body: l.importBody, action: l.importDo)) return;
    var result = l.importDone;
    try {
      await importBackup(file, store);
    } on BackupException {
      result = l.importBad;
    }
    if (context.mounted) context.snack(result);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Panel(
      children: [
        if (canExport)
          PanelRow(
            title: l.backupExport,
            subtitle: l.backupExportHelp,
            leading: Icon(Icons.upload_file_outlined, color: context.colors.track),
            onTap: () => _export(context),
          ),
        PanelRow(
          title: l.backupImport,
          subtitle: l.backupImportHelp,
          leading: Icon(Icons.settings_backup_restore, color: context.colors.track),
          onTap: () => _import(context),
        ),
      ],
    );
  }
}

class DatesPage extends StatelessWidget {
  const DatesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    String? dates(Goal g) => [
          if (g.start != null) fmtDay(g.start!, lang),
          if (g.due != null) fmtDay(g.due!, lang),
        ].join(' – ');
    return Scaffold(
      appBar: AppBar(title: Text(context.l.dates)),
      body: PageBody(
        children: [
          Panel(
            children: [
              for (final g in context.data.goals)
                PanelRow(
                  title: context.goalName(g),
                  subtitle: dates(g),
                  onTap: () => openForm(context, GoalForm(g)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
