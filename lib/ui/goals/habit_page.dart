import 'package:material_ui/material_ui.dart';

import '../../domain/insights.dart';
import '../common/month_calendar.dart';
import '../common/scope.dart';
import '../common/themes.dart';
import 'goal_page.dart';

class HabitPage extends StatelessWidget {
  const HabitPage(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final marks = context.data.habits[id] ?? const {};
    return GoalPage(
      id: id,
      children: [
        Text(l.streakDays(streak(marks, context.today)), style: context.text.titleLarge),
        const SizedBox(height: 12),
        MonthCalendar(
          mark: (d) => marks.contains(d)
              ? DayMark(l.yes, fill: context.colors.track, icon: Icons.check)
              : DayMark(l.no),
          onTap: (d) {
            if (context.ensureOpen()) context.store.toggleHabit(id, d);
          },
        ),
      ],
    );
  }
}
