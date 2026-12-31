import 'package:material_ui/material_ui.dart';

import '../../domain/models.dart';
import '../common/forms.dart';
import '../common/scope.dart';
import '../common/themes.dart';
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
    final url = context.data.goal(widget.id).url;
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
        if (url != null) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => context.openLink(url),
            icon: const Icon(Icons.open_in_new, size: 20),
            label: Text(l.openCourse),
          ),
        ],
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
