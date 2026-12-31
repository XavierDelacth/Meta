import 'package:material_ui/material_ui.dart';

import '../common/forms.dart';
import '../common/labels.dart';
import '../common/navigation.dart';
import '../common/scope.dart';
import '../common/widgets.dart';
import '../diary/diary_forms.dart';
import '../diary/diary_tile.dart';
import '../quarter/quarter_review_page.dart';
import 'goal_page.dart';
import 'thesis_page.dart';

class QuarterlyPage extends StatelessWidget {
  const QuarterlyPage(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final type = goalDiary[id]!;
    final scores = context.data.quarterScores[id] ?? const {};
    final entries = context.data.diary.where((e) => e.type == type).toList()
      ..sort((a, b) => b.day.compareTo(a.day));
    return GoalPage(
      id: id,
      children: [
        FilledButton.icon(
          onPressed: () => openForm(context, DiaryForm(type)),
          icon: Icon(diaryIcon(type)),
          label: Text(diaryName(l, type)),
        ),
        SectionTitle(l.quarters),
        Panel(
          children: [
            for (var q = 1; q <= 4; q++)
              QuarterRow(
                quarter: q,
                done: scores.containsKey(q),
                summary: scores[q] == null ? null : '${scores[q]}%',
                onOpen: () => push(context, QuarterReviewPage(q)),
              ),
          ],
        ),
        SectionTitle(l.diary),
        Panel(
          children: [
            if (entries.isEmpty) EmptyNote(l.recordsCount(0)),
            for (final e in entries) DiaryTile(e),
          ],
        ),
      ],
    );
  }
}
