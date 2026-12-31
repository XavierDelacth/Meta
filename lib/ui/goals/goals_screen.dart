import 'package:material_ui/material_ui.dart';

import '../../domain/models.dart';
import '../../domain/pace.dart';
import '../../domain/progress.dart';
import '../common/format.dart';
import '../common/forms.dart';
import '../common/labels.dart';
import '../common/navigation.dart';
import '../common/scope.dart';
import '../common/themes.dart';
import '../common/widgets.dart';
import 'goal_page.dart';
import 'study_pages.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final d = context.data;
    return Scaffold(
      appBar: AppBar(title: Text(context.l.goals)),
      body: PageBody(
        storageKey: 'goals',
        children: [
          for (final a in Area.values) ...[
            Padding(
              padding: const EdgeInsets.only(top: 18, bottom: 10, left: 2, right: 2),
              child: Row(
                children: [
                  Icon(areaIcon(a), color: context.colors.track, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Semantics(header: true, child: Text(areaName(context.l, a), style: context.text.titleLarge)),
                  ),
                  Text(
                    context.l.ofWeight(
                      fmtNumber(areaPercent(d, a), context.lang, digits: 2),
                      fmtPercent(areaWeight(d, a), context.lang),
                    ),
                    style: context.text.titleSmall?.copyWith(color: context.colors.muted),
                  ),
                ],
              ),
            ),
            Panel(
              children: [
                for (final g in d.goals.where((g) => g.area == a)) _GoalRow(g),
                if (a == Area.courses || a == Area.books)
                  PanelRow(
                    title: a == Area.books ? context.l.newBook : context.l.newCourse,
                    leading: Icon(Icons.add, color: context.colors.track),
                    trailing: const SizedBox(),
                    onTap: () => openForm(context, NewExtraForm(book: a == Area.books)),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _GoalRow extends StatelessWidget {
  const _GoalRow(this.goal);

  final Goal goal;

  @override
  Widget build(BuildContext context) {
    final f = goalFraction(context.data, goal);
    return PanelRow(
      title: context.goalName(goal),
      onTap: () => openGoal(context, goal.id),
      trailing: f >= 1 ? Icon(Icons.check_circle, color: context.colors.done) : null,
      below: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 6),
          LaneBar(f, expected: expectedFraction(goal, context.today)),
          const SizedBox(height: 2),
          Text(pointsText(context, goal), style: context.text.bodySmall),
        ],
      ),
    );
  }
}
