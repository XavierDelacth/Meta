import 'package:material_ui/material_ui.dart';

import '../../domain/models.dart';
import '../../domain/pace.dart';
import '../../domain/progress.dart';
import '../common/format.dart';
import '../common/forms.dart';
import '../common/labels.dart';
import '../common/scope.dart';
import '../common/themes.dart';
import '../common/widgets.dart';

String pointsText(BuildContext context, Goal g) => g.weight == 0 ? context.l.extraGoal : context.l.ofWeight(
      fmtNumber(goalPoints(context.data, g), context.lang, digits: 2),
      fmtPercent(g.weight / 100, context.lang, digits: 2),
    );

/// Frame shared by every goal: name, points, how it counts, then its content.
class GoalPage extends StatelessWidget {
  const GoalPage({super.key, required this.id, required this.children, this.top});

  final String id;
  final List<Widget> children;
  final Widget? top;

  @override
  Widget build(BuildContext context) {
    final g = context.data.goal(id);
    final l = context.l;
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: l.edit,
            onPressed: () => openForm(context, GoalForm(g)),
            icon: const Icon(Icons.edit_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: PageBody(
        children: [
          ?top,
          Semantics(header: true, child: Text(context.goalName(g), style: context.text.headlineMedium)),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(pointsText(context, g), style: context.text.titleMedium?.copyWith(color: context.colors.muted)),
              ),
              Text(
                fmtPercent(goalFraction(context.data, g) * 100, context.lang, digits: 0),
                style: context.text.displaySmall,
              ),
            ],
          ),
          const SizedBox(height: 6),
          LaneBar(goalFraction(context.data, g), expected: expectedFraction(g, context.today), height: 14),
          const SizedBox(height: 10),
          Text(howItCounts(l, g.kind), style: context.text.bodySmall),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }
}

/// Changes a goal's name and dates. Weights are edited together in Settings.
class GoalForm extends StatefulWidget {
  const GoalForm(this.goal, {super.key});

  final Goal goal;

  @override
  State<GoalForm> createState() => _GoalFormState();
}

class _GoalFormState extends State<GoalForm> {
  final _name = TextEditingController();
  late final _url = TextEditingController(text: widget.goal.url);
  late var _start = widget.goal.start;
  late var _due = widget.goal.due;
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_ready) _name.text = context.goalName(widget.goal);
    _ready = true;
  }

  @override
  void dispose() {
    _name.dispose();
    _url.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    // These run all year by definition.
    final fixed = const {GoalKind.habit, GoalKind.quarterly, GoalKind.monthlyRace, GoalKind.thesis}
        .contains(widget.goal.kind);
    return FormBody(
      title: l.edit,
      onSave: () {
        final name = _name.text.trim();
        final url = cleanLink(_url.text);
        if (url == null) return l.linkError;
        var g = widget.goal.copyWith(url: url);
        if (name.isNotEmpty && name != context.goalName(g)) g = g.copyWith(customTitle: name);
        final start = _start, due = _due;
        context.store.updateGoal(
          g.copyWith(start: start, due: start != null && due != null && due.isBefore(start) ? start : due),
        );
        return null;
      },
      children: [
        TextInput(_name, label: l.goalName),
        if (widget.goal.kind == GoalKind.percent) TextInput(_url, label: l.optional(l.courseLink)),
        if (!fixed && _start != null)
          DayField(label: l.startDate, value: _start!, onChanged: (d) => setState(() => _start = d)),
        if (!fixed && _due != null)
          DayField(label: l.dueDate, value: _due!, onChanged: (d) => setState(() => _due = d)),
      ],
    );
  }
}
