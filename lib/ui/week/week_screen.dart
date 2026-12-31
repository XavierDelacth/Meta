import 'package:material_ui/material_ui.dart';

import '../../data/photo_store.dart';
import '../../domain/day.dart';
import '../../domain/insights.dart';
import '../../domain/models.dart';
import '../common/format.dart';
import '../common/forms.dart';
import '../common/scope.dart';
import '../common/themes.dart';
import '../common/widgets.dart';

class WeekScreen extends StatefulWidget {
  const WeekScreen({super.key});

  @override
  State<WeekScreen> createState() => _WeekScreenState();
}

class _WeekScreenState extends State<WeekScreen> {
  int _offset = 0;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final lang = context.lang;
    final d = context.data;
    final monday = context.today.monday.addDays(7 * _offset);
    final days = [for (var i = 0; i < 7; i++) monday.addDays(i)];
    return Scaffold(
      appBar: AppBar(title: Text(l.week)),
      body: PageBody(
        storageKey: 'week',
        children: [
          Row(
            children: [
              IconButton(
                tooltip: l.previousWeek,
                onPressed: () => setState(() => _offset--),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  '${fmtDay(days.first, lang)} – ${fmtDay(days.last, lang)}',
                  textAlign: TextAlign.center,
                  style: context.text.titleLarge,
                ),
              ),
              IconButton(
                tooltip: l.nextWeek,
                onPressed: () => setState(() => _offset++),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          SectionTitle(l.habits),
          Panel(
            children: [
              for (final g in d.goals.where((g) => g.kind == GoalKind.habit)) _HabitWeek(g, days),
            ],
          ),
          SectionTitle(l.tasks),
          Panel(children: [for (final day in days) _DayTasks(day)]),
        ],
      ),
    );
  }
}

class _HabitWeek extends StatelessWidget {
  const _HabitWeek(this.goal, this.days);

  final Goal goal;
  final List<Day> days;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final marks = context.data.habits[goal.id] ?? const {};
    final name = context.goalName(goal);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(name, style: context.text.titleMedium),
              Text(l.streakDays(streak(marks, context.today)), style: context.text.bodySmall),
            ],
          ),
          Row(
            children: [
              for (final d in days)
                Expanded(
                  child: _Dot(
                    label: l.markHabit(name, fmtDay(d, context.lang)),
                    letter: fmtWeekday(d, context.lang).substring(0, 1).toUpperCase(),
                    done: marks.contains(d),
                    onTap: d.isAfter(context.today) || d.year != 2027
                        ? null
                        : () {
                            if (context.ensureOpen()) context.store.toggleHabit(goal.id, d);
                          },
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.label, required this.letter, required this.done, this.onTap});

  final String label;
  final String letter;
  final bool done;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final off = onTap == null;
    return Tooltip(
      message: label,
      child: Semantics(
        checked: done,
        enabled: !off,
        child: InkResponse(
          onTap: onTap,
          radius: 24,
          child: SizedBox(
            height: 48,
            child: Center(
              child: Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? c.track : (off ? Colors.transparent : c.lane),
                  border: off ? Border.all(color: c.line) : null,
                ),
                child: ExcludeSemantics(
                  child: done
                      ? Icon(Icons.check, size: 18, color: Theme.of(context).colorScheme.onPrimary)
                      : Text(
                          letter,
                          textScaler: TextScaler.noScaling,
                          style: context.text.labelMedium?.copyWith(color: off ? c.muted : c.ink),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DayTasks extends StatelessWidget {
  const _DayTasks(this.day);

  final Day day;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final tasks = context.data.tasks.where((t) => t.day == day).toList()..sort((a, b) => a.id.compareTo(b.id));
    final isToday = day == context.today;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 6, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  capital(fmtDayLong(day, context.lang)),
                  style: context.text.titleSmall?.copyWith(color: isToday ? context.colors.track : null),
                ),
              ),
              IconButton(
                tooltip: l.addTaskOn(fmtDay(day, context.lang)),
                onPressed: () => openForm(context, TaskForm(day: day)),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          for (final t in tasks)
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => openForm(context, TaskForm(day: day, task: t)),
              child: Row(
                children: [
                  Checkbox(
                    value: t.done,
                    onChanged: (v) {
                      if (!context.ensureOpen()) return;
                      context.store.saveTask(
                        WeekTask(id: t.id, text: t.text, day: t.day, done: v!, goalId: t.goalId),
                      );
                    },
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.text,
                          style: context.text.bodyMedium?.copyWith(
                            decoration: t.done ? TextDecoration.lineThrough : null,
                            color: t.done ? context.colors.muted : null,
                          ),
                        ),
                        if (t.goalId != null)
                          Text(context.goalNameOf(t.goalId!), style: context.text.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class TaskForm extends StatefulWidget {
  const TaskForm({super.key, required this.day, this.task});

  final Day day;
  final WeekTask? task;

  @override
  State<TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<TaskForm> {
  late final _text = TextEditingController(text: widget.task?.text);
  late Day _day = widget.day;
  late String? _goal = widget.task?.goalId;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final store = context.store;
    final old = widget.task;
    return FormBody(
      title: old == null ? l.newTask : l.edit,
      onSave: () {
        final text = _text.text.trim();
        if (text.isEmpty) return l.taskError;
        store.saveTask(
          WeekTask(id: old?.id ?? newId(), text: text, day: _day, done: old?.done ?? false, goalId: _goal),
        );
        return null;
      },
      onDelete: old == null ? null : () => store.deleteTask(old.id),
      children: [
        TextInput(_text, label: l.taskText, lines: 2),
        DayField(
          label: l.day,
          value: _day,
          first: const Day(2026, 12, 1),
          last: const Day(2028, 1, 15),
          onChanged: (d) => setState(() => _day = d),
        ),
        DropdownButtonFormField<String?>(
          initialValue: _goal,
          isExpanded: true,
          decoration: InputDecoration(labelText: l.optional(l.taskGoal)),
          items: [
            DropdownMenuItem(value: null, child: Text(l.noGoal)),
            for (final g in context.data.goals)
              DropdownMenuItem(value: g.id, child: Text(context.goalName(g), overflow: TextOverflow.ellipsis)),
          ],
          onChanged: (v) => setState(() => _goal = v),
        ),
      ],
    );
  }
}
