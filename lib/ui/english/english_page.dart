import 'package:material_ui/material_ui.dart';

import '../../domain/insights.dart';
import '../../domain/models.dart';
import '../common/forms.dart';
import '../common/labels.dart';
import '../common/scope.dart';
import '../common/themes.dart';
import '../common/widgets.dart';
import '../diary/diary_forms.dart';
import '../diary/diary_tile.dart';
import '../goals/goal_page.dart';
import '../goals/thesis_page.dart';

class EnglishPage extends StatelessWidget {
  const EnglishPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final d = context.data;
    final names = levelNames(l);
    final entries = d.diary.where((e) => e.type == DiaryType.english).toList()
      ..sort((a, b) => b.day.compareTo(a.day));
    return GoalPage(
      id: 'english',
      children: [
        FilledButton.icon(
          onPressed: () => openForm(context, const DiaryForm(DiaryType.english)),
          icon: const Icon(Icons.translate),
          label: Text(l.studiedToday),
        ),
        const SizedBox(height: 16),
        Panel(
          children: [
            PanelRow(
              title: l.englishStart,
              trailing: Text(names[d.englishStart] ?? '?', style: context.text.headlineSmall),
              onTap: () => openForm(context, const EnglishStartForm()),
            ),
          ],
        ),
        SectionTitle(l.quarters),
        Panel(
          children: [
            for (var q = 1; q <= 4; q++)
              QuarterRow(
                quarter: q,
                done: d.englishReviews.containsKey(q),
                summary: names[d.englishReviews[q]?.level],
                onOpen: () => openForm(context, EnglishReviewForm(q), saved: d.englishReviews.containsKey(q)),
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

class EnglishStartForm extends StatefulWidget {
  const EnglishStartForm({super.key});

  @override
  State<EnglishStartForm> createState() => _EnglishStartFormState();
}

class _EnglishStartFormState extends State<EnglishStartForm> {
  EnglishLevel? _level;

  @override
  Widget build(BuildContext context) {
    final level = _level ?? context.data.englishStart ?? EnglishLevel.a1;
    return FormBody(
      title: context.l.englishStart,
      onSave: () {
        context.store.setEnglishStart(level);
        return null;
      },
      children: [
        ChoiceField(
          label: context.l.reqStartEnglish,
          options: levelNames(context.l),
          value: level,
          onChanged: (v) => setState(() => _level = v),
        ),
      ],
    );
  }
}

class EnglishReviewForm extends StatefulWidget {
  const EnglishReviewForm(this.quarter, {super.key});

  final int quarter;

  @override
  State<EnglishReviewForm> createState() => _EnglishReviewFormState();
}

class _EnglishReviewFormState extends State<EnglishReviewForm> {
  final _how = TextEditingController();
  late EnglishLevel _level;
  bool _using = true;
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    final d = context.data;
    final r = d.englishReviews[widget.quarter];
    final earlier = d.englishReviews.keys.where((q) => q < widget.quarter).toList()..sort();
    _level = r?.level ??
        (earlier.isEmpty ? d.englishStart : d.englishReviews[earlier.last]!.level) ??
        EnglishLevel.a1;
    _using = r?.using ?? true;
    _how.text = r?.how ?? '';
  }

  @override
  void dispose() {
    _how.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final entries = context.data.diary
        .where((e) => e.type == DiaryType.english && inQuarter(e.day, widget.quarter))
        .toList();
    return FormBody(
      title: l.englishReviewTitle(l.quarterName(widget.quarter)),
      onSave: () {
        context.store.setEnglishReview(
          widget.quarter,
          EnglishReview(level: _level, using: _using, how: _how.text.trim()),
        );
        return null;
      },
      children: [
        Text(l.recordsCount(entries.length), style: context.text.titleSmall),
        for (final e in entries.take(5)) Text(e.text.isEmpty ? l.dEnglish : e.text, style: context.text.bodyMedium),
        ChoiceField(
          label: l.englishLevel,
          options: levelNames(l),
          value: _level,
          onChanged: (v) => setState(() => _level = v),
        ),
        ChoiceField<bool>(
          label: l.usingEnglish,
          options: {true: l.yes, false: l.no},
          value: _using,
          onChanged: (v) => setState(() => _using = v),
        ),
        if (_using) TextInput(_how, label: l.optional(l.usingHow), lines: 3),
      ],
    );
  }
}
