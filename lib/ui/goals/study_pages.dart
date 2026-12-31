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

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    // Just deleted: the page is on its way out.
    if (!context.data.goals.any((g) => g.id == widget.id)) return const Scaffold();
    final goal = context.data.goal(widget.id);
    final url = goal.url ?? '';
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
        _FinishPhoto(widget.id, label: l.certificate, finished: value >= 100),
        if (goal.added) _DeleteExtra(goal),
      ],
    );
  }
}

/// An optional keepsake once a course or book is finished.
class _FinishPhoto extends StatelessWidget {
  const _FinishPhoto(this.id, {required this.label, required this.finished});

  final String id;
  final String label;
  final bool finished;

  @override
  Widget build(BuildContext context) {
    final photo = context.data.completions[id]?.photo;
    if (photo == null && !finished) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: PhotoField(
        key: ValueKey(photo),
        photo: photo,
        label: context.l.optional(label),
        target: 'certificate:$id',
        confirmRemoval: true,
        onChanged: (p) =>
            p == null ? context.store.reopen(id) : context.store.complete(id, context.today, p),
      ),
    );
  }
}

class _DeleteExtra extends StatelessWidget {
  const _DeleteExtra(this.goal);

  final Goal goal;

  Future<void> _delete(BuildContext context, String title) async {
    final l = context.l;
    final store = context.store;
    if (!context.ensureOpen()) return;
    if (goal.weight > 0) {
      return context.snack(goal.kind == GoalKind.book ? l.deleteBookWeight : l.deleteCourseWeight);
    }
    if (!await confirm(context, title: title, body: l.deleteBody, action: l.delete)) return;
    if (!context.mounted) return;
    Navigator.pop(context);
    store.deleteGoal(goal.id);
  }

  @override
  Widget build(BuildContext context) {
    final title = goal.kind == GoalKind.book ? context.l.deleteBook : context.l.deleteCourse;
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: TextButton(
        onPressed: () => _delete(context, title),
        style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
        child: Text(title),
      ),
    );
  }
}

/// Adds a course or a book beyond the ones promised for the year.
class NewExtraForm extends StatefulWidget {
  const NewExtraForm({super.key, required this.book});

  final bool book;

  @override
  State<NewExtraForm> createState() => _NewExtraFormState();
}

class _NewExtraFormState extends State<NewExtraForm> {
  final _name = TextEditingController();

  /// The course's link or the book's pages.
  final _detail = TextEditingController();
  Day? _start;
  Day _due = const Day(2027, 12, 31);

  @override
  void dispose() {
    _name.dispose();
    _detail.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    const first = Day(2027, 1, 1);
    final start = _start ?? (context.today.isBefore(first) ? first : context.today);
    return FormBody(
      title: widget.book ? l.newBook : l.newCourse,
      onSave: () {
        final name = _name.text.trim();
        final due = _due.isBefore(start) ? start : _due;
        if (name.isEmpty) return widget.book ? l.bookNameError : l.courseNameError;
        if (widget.book) {
          context.store.addBook(name: name, pages: int.tryParse(_detail.text) ?? 0, start: start, due: due);
          return null;
        }
        final url = cleanLink(_detail.text);
        if (url == null) return l.linkError;
        context.store.addCourse(name: name, url: url, start: start, due: due);
        return null;
      },
      children: [
        TextInput(_name, label: widget.book ? l.bookName : l.courseName),
        TextInput(_detail, label: l.optional(widget.book ? l.totalPages : l.courseLink), integer: widget.book),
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
    // Just deleted: the page is on its way out.
    if (!context.data.goals.any((g) => g.id == id)) return const Scaffold();
    final goal = context.data.goal(id);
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
        _FinishPhoto(id, label: l.bookPhoto, finished: b != null && b.total > 0 && b.read >= b.total),
        if (goal.added) _DeleteExtra(goal),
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
