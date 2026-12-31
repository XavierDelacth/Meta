import 'package:material_ui/material_ui.dart';

import '../../domain/day.dart';
import '../../domain/models.dart';
import '../common/format.dart';
import '../common/forms.dart';
import '../common/scope.dart';
import '../common/themes.dart';
import '../common/widgets.dart';
import 'goal_page.dart';

class PercentPage extends StatefulWidget {
  const PercentPage(this.id, {super.key});

  final String id;

  @override
  State<PercentPage> createState() => _PercentPageState();
}

class _PercentPageState extends State<PercentPage> {
  double? _moving;

  Future<void> _delete() async {
    final l = context.l;
    final store = context.store;
    if (!context.ensureOpen()) return;
    if (store.data.goal(widget.id).weight > 0) return context.snack(l.deleteCourseWeight);
    if (!await confirm(context, title: l.deleteCourse, body: l.deleteBody, action: l.delete)) return;
    if (!mounted) return;
    Navigator.pop(context);
    store.deleteGoal(widget.id);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    // Just deleted: the page is on its way out.
    if (!context.data.goals.any((g) => g.id == widget.id)) return const Scaffold();
    final goal = context.data.goal(widget.id);
    final url = goal.url ?? '';
    final certificate = context.data.completions[widget.id]?.photo;
    final value = _moving ?? (context.data.percents[widget.id] ?? 0).toDouble();
    return GoalPage(
      id: widget.id,
      children: [
        Row(
          children: [
            Expanded(child: Text(l.percentDone, style: context.text.titleMedium)),
            Text('${value.round()}%', style: context.text.headlineSmall),
          ],
        ),
        Slider(
          value: value,
          max: 100,
          divisions: 100,
          semanticFormatterCallback: (v) => '${v.round()}%',
          onChanged: (v) => setState(() => _moving = v),
          onChangeEnd: (v) {
            if (context.ensureOpen()) context.store.setPercent(widget.id, v.round());
            setState(() => _moving = null);
          },
        ),
        if (url.isNotEmpty) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => context.openLink(url),
            icon: const Icon(Icons.open_in_new, size: 20),
            label: Text(l.openCourse),
          ),
        ],
        if (certificate != null || value >= 100) ...[
          const SizedBox(height: 22),
          PhotoField(
            key: ValueKey(certificate),
            photo: certificate,
            label: l.optional(l.certificate),
            target: 'certificate:${widget.id}',
            confirmRemoval: true,
            onChanged: (p) => p == null
                ? context.store.reopen(widget.id)
                : context.store.complete(widget.id, context.today, p),
          ),
        ],
        if (goal.added) ...[
          const SizedBox(height: 22),
          TextButton(
            onPressed: _delete,
            style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
            child: Text(l.deleteCourse),
          ),
        ],
      ],
    );
  }
}

class NewCourseForm extends StatefulWidget {
  const NewCourseForm({super.key});

  @override
  State<NewCourseForm> createState() => _NewCourseFormState();
}

class _NewCourseFormState extends State<NewCourseForm> {
  final _name = TextEditingController();
  final _url = TextEditingController();
  Day? _start;
  Day _due = const Day(2027, 12, 31);

  @override
  void dispose() {
    _name.dispose();
    _url.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    const first = Day(2027, 1, 1);
    final start = _start ?? (context.today.isBefore(first) ? first : context.today);
    return FormBody(
      title: l.newCourse,
      onSave: () {
        final name = _name.text.trim();
        final url = cleanLink(_url.text);
        if (name.isEmpty) return l.courseNameError;
        if (url == null) return l.linkError;
        context.store.addCourse(name: name, url: url, start: start, due: _due.isBefore(start) ? start : _due);
        return null;
      },
      children: [
        TextInput(_name, label: l.courseName),
        TextInput(_url, label: l.optional(l.courseLink)),
        DayField(label: l.startDate, value: start, onChanged: (d) => setState(() => _start = d)),
        DayField(label: l.dueDate, value: _due, onChanged: (d) => setState(() => _due = d)),
        Text(l.newCourseHelp, style: context.text.bodySmall),
      ],
    );
  }
}

class BookPage extends StatelessWidget {
  const BookPage(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final b = context.data.books[id];
    void step(int n) {
      if (context.ensureOpen()) {
        context.store.setBook(id, BookProgress(read: b!.read + n, total: b.total));
      }
    }

    return GoalPage(
      id: id,
      children: [
        if (b != null && b.total > 0) ...[
          Row(
            children: [
              IconButton.filledTonal(
                tooltip: l.lessPage,
                iconSize: 30,
                onPressed: b.read > 0 ? () => step(-1) : null,
                icon: const Icon(Icons.remove),
              ),
              Expanded(
                child: Text(
                  l.pagesRead('${b.read}', '${b.total}'),
                  textAlign: TextAlign.center,
                  style: context.text.titleLarge,
                ),
              ),
              IconButton.filledTonal(
                tooltip: l.morePage,
                iconSize: 30,
                onPressed: b.read < b.total ? () => step(1) : null,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: 18),
        ],
        FilledButton(onPressed: () => openForm(context, PagesForm(id)), child: Text(l.setPages)),
      ],
    );
  }
}

class PagesForm extends StatefulWidget {
  const PagesForm(this.id, {super.key});

  final String id;

  @override
  State<PagesForm> createState() => _PagesFormState();
}

class _PagesFormState extends State<PagesForm> {
  final _read = TextEditingController();
  final _total = TextEditingController();
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final b = context.data.books[widget.id];
    if (!_ready && b != null) {
      _read.text = '${b.read}';
      _total.text = '${b.total}';
    }
    _ready = true;
  }

  @override
  void dispose() {
    _read.dispose();
    _total.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return FormBody(
      title: context.goalNameOf(widget.id),
      onSave: () {
        final read = int.tryParse(_read.text) ?? 0;
        final total = int.tryParse(_total.text) ?? 0;
        if (total <= 0 || read > total) return l.pagesError;
        context.store.setBook(widget.id, BookProgress(read: read, total: total));
        return null;
      },
      children: [
        TextInput(_read, label: l.pages, integer: true),
        TextInput(_total, label: l.totalPages, integer: true),
      ],
    );
  }
}
