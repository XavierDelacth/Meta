import 'package:material_ui/material_ui.dart';

import '../../domain/day.dart';
import '../../domain/models.dart';
import '../common/format.dart';
import '../common/forms.dart';
import '../common/labels.dart';
import '../common/scope.dart';
import '../common/themes.dart';
import '../common/widgets.dart';
import '../races/races_page.dart';
import 'diary_forms.dart';
import 'diary_tile.dart';

class DiaryScreen extends StatelessWidget {
  const DiaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final d = context.data;
    final rows = <(Day, Widget)>[
      for (final e in d.diary) (e.day, DiaryTile(e, key: ValueKey(e.id))),
      for (final r in d.races)
        if (!r.day.isAfter(context.today)) (r.day, RaceTile(r, key: ValueKey(r.id))),
    ]..sort((a, b) => b.$1.compareTo(a.$1));
    final months = {for (final r in rows) Day(r.$1.year, r.$1.month, 1)}.toList();
    return Scaffold(
      appBar: AppBar(title: Text(l.diary)),
      body: ListView.builder(
        key: const PageStorageKey('diary'),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        itemCount: rows.isEmpty ? 2 : months.length + 1,
        itemBuilder: (context, i) {
          if (i == 0) return const _Buttons();
          if (rows.isEmpty) return Panel(children: [EmptyNote(l.diaryEmpty)]);
          final m = months[i - 1];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionTitle(capital(fmtMonth(m.month, context.lang))),
              Panel(children: [for (final r in rows) if (Day(r.$1.year, r.$1.month, 1) == m) r.$2]),
            ],
          );
        },
      ),
    );
  }
}

class _Buttons extends StatelessWidget {
  const _Buttons();

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    Widget chip(IconData icon, String label, Widget form) => ActionChip(
          avatar: Icon(icon, size: 20, color: context.colors.track),
          label: Text(label),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
          onPressed: () => openForm(context, form),
        );
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.diaryQuestion, style: context.text.titleMedium),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in DiaryType.values.where((t) => t != DiaryType.other))
                chip(diaryIcon(t), diaryName(l, t), DiaryForm(t)),
              chip(Icons.directions_run, l.dRun, const RaceForm()),
              chip(diaryIcon(DiaryType.other), l.dOther, const DiaryForm(DiaryType.other)),
            ],
          ),
        ],
      ),
    );
  }
}
