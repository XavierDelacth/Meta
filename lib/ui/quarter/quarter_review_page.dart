import 'package:material_ui/material_ui.dart';

import '../../domain/insights.dart';
import '../../domain/models.dart';
import '../common/format.dart';
import '../common/forms.dart';
import '../common/labels.dart';
import '../common/scope.dart';
import '../common/themes.dart';
import '../common/widgets.dart';
import '../diary/diary_tile.dart';
import '../english/english_page.dart';
import '../goals/thesis_page.dart';

/// The quarter's records by theme, each with the percentage the user gives.
class QuarterReviewPage extends StatefulWidget {
  const QuarterReviewPage(this.quarter, {super.key});

  final int quarter;

  @override
  State<QuarterReviewPage> createState() => _QuarterReviewPageState();
}

class _QuarterReviewPageState extends State<QuarterReviewPage> {
  final _scores = <String, int>{};

  void _save() {
    if (!context.ensureOpen()) return;
    final store = context.store;
    for (final id in goalDiary.keys) {
      final v = _value(id);
      if (v != null) store.setQuarterScore(id, widget.quarter, v);
    }
    context.snack(context.l.saved);
  }

  int? _value(String id) => _scores[id] ?? context.data.quarterScores[id]?[widget.quarter];

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final d = context.data;
    final q = widget.quarter;
    final saved = goalDiary.keys.every((id) => d.quarterScores[id]?.containsKey(q) ?? false);
    return Scaffold(
      appBar: AppBar(title: Text(l.quarterReviewTitle(l.quarterName(q)))),
      body: PageBody(
        children: [
          Text(l.quarterIntro, style: context.text.bodyMedium),
          for (final MapEntry(key: id, value: type) in goalDiary.entries) ...[
            SectionTitle(context.goalNameOf(id)),
            Panel(
              children: [
                ..._records(context, type),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                  child: ScoreField(
                    label: l.reviewAction,
                    value: _value(id),
                    max: 100,
                    divisions: 20,
                    emptyLabel: _value(id) == null ? l.notReviewed : null,
                    onChanged: (v) => setState(() => _scores[id] = v!),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: goalDiary.keys.any((id) => _value(id) != null) ? _save : null,
            icon: Icon(saved ? Icons.check : Icons.save_outlined),
            label: Text(l.save),
          ),
          SectionTitle(l.alsoReview),
          Panel(
            children: [
              QuarterRow(
                quarter: q,
                done: d.thesis.reviews.containsKey(q),
                summary: l.thesisReviewTitle(l.quarterName(q)),
                onOpen: () => openForm(context, ThesisReviewForm(q)),
              ),
              QuarterRow(
                quarter: q,
                done: d.englishReviews.containsKey(q),
                summary: l.englishReviewTitle(l.quarterName(q)),
                onOpen: () => openForm(context, EnglishReviewForm(q)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _records(BuildContext context, DiaryType type) {
    final l = context.l;
    final items = context.data.diary.where((e) => e.type == type && inQuarter(e.day, widget.quarter)).toList();
    if (items.isEmpty) return [EmptyNote(l.recordsCount(0))];
    return [
      if (type == DiaryType.clothing) _clothing(context),
      for (final e in items) DiaryTile(e),
    ];
  }

  Widget _clothing(BuildContext context) {
    final l = context.l;
    final r = clothingReport(context.data, widget.quarter);
    final names = clothingNames(l);
    return PanelRow(
      title: l.clothingSummary(r.pieces, fmtNumber(r.average ?? 0, context.lang)),
      subtitle: [for (final e in r.byType.entries) '${names[e.key] ?? e.key}: ${e.value}'].join(', '),
      leading: Icon(Icons.summarize_outlined, color: context.colors.track),
    );
  }
}
