import 'package:material_ui/material_ui.dart';

import '../../domain/day.dart';
import '../../domain/models.dart';
import '../../domain/progress.dart';
import '../common/format.dart';
import '../common/forms.dart';
import '../common/scope.dart';
import '../common/themes.dart';
import '../common/widgets.dart';
import 'goal_page.dart';

class ThesisPage extends StatelessWidget {
  const ThesisPage({super.key});

  Future<void> _notDefended(BuildContext context) async {
    final l = context.l;
    final store = context.store;
    if (!context.ensureOpen()) return;
    if (store.data.thesis.grade == null ||
        await confirm(context, title: l.notDefended, body: l.notDefendedBody, action: l.delete)) {
      store.setNotDefended();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final lang = context.lang;
    final d = context.data;
    final t = d.thesis;
    final phase = thesisPhase(d, context.today);
    final missing = [
      for (final g in d.goals)
        if (g.kind == GoalKind.course && examStage(d.exams[g.id]) != ExamStage.passed) context.goalName(g),
    ];
    return GoalPage(
      id: 'thesis',
      children: [
        Panel(
          children: [
            PanelRow(
              title: l.currentPhase(phase.name.toUpperCase()),
              subtitle: phase == ThesisPhase.tcc1
                  ? l.until(fmtDay(t.phase1End, lang))
                  : l.from(fmtDay(t.phase2Start, lang)),
              leading: Icon(Icons.flag_outlined, color: context.colors.track),
              onTap: () => openForm(context, const ThesisPhasesForm()),
            ),
          ],
        ),
        SectionTitle(l.thesisGrades),
        Panel(
          children: [
            for (final part in [1, 2]) _GradeRow(part),
            if (t.average != null)
              PanelRow(
                title: l.averageTitle,
                trailing: Text(
                  l.gradeValue(fmtNumber(t.average!, lang, digits: 2)),
                  style: context.text.headlineSmall?.copyWith(
                    color: t.average! > thesisTarget ? context.colors.done : null,
                  ),
                ),
              ),
          ],
        ),
        SectionTitle(l.quarters),
        Panel(
          children: [
            for (var q = 1; q <= 4; q++)
              QuarterRow(
                quarter: q,
                done: t.reviews.containsKey(q),
                summary: t.reviews[q] == null ? null : l.averageOf(fmtNumber(t.reviews[q]!.average, lang)),
                onOpen: () => openForm(context, ThesisReviewForm(q), saved: t.reviews.containsKey(q)),
              ),
          ],
        ),
        SectionTitle(l.defence),
        if (missing.isNotEmpty) ...[
          Text(l.defenceLocked(missing.join(', ')), style: context.text.bodyMedium),
          const SizedBox(height: 12),
        ],
        if (t.grade != null && t.defence != null) ...[
          Text(
            '${l.gradeValue(fmtNumber(t.grade!, lang, digits: 2))}, ${fmtDay(t.defence!, lang)}',
            style: context.text.headlineSmall,
          ),
          const SizedBox(height: 12),
        ] else if (t.defence != null) ...[
          Text('${l.defenceDay}: ${fmtDay(t.defence!, lang)}', style: context.text.titleLarge),
          const SizedBox(height: 12),
        ],
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            if (missing.isEmpty)
              FilledButton(onPressed: () => openForm(context, const DefenceForm()), child: Text(l.defended)),
            if (missing.isEmpty && t.grade == null)
              OutlinedButton(
                onPressed: () => openForm(context, const DefenceDayForm()),
                child: Text(l.planDefence),
              ),
            OutlinedButton.icon(
              onPressed: () => _notDefended(context),
              icon: Icon(t.notDefended ? Icons.check : Icons.schedule),
              label: Text(l.notDefended),
            ),
          ],
        ),
      ],
    );
  }
}

/// Final grade of TCC1 or TCC2.
class _GradeRow extends StatelessWidget {
  const _GradeRow(this.part);

  final int part;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final lang = context.lang;
    final t = context.data.thesis;
    final grade = t.gradeOf(part);
    final again = t.askAgainOn(part);
    final due = !context.today.isBefore(again ?? t.endOf(part));
    void enter() => openForm(context, ThesisGradeForm(part));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PanelRow(
          title: 'TCC$part',
          subtitle: grade != null
              ? null
              : again != null
                  ? l.askAgain(fmtDay(again, lang))
                  : l.until(fmtDay(t.endOf(part), lang)),
          trailing: grade == null
              ? null
              : Text(l.gradeValue(fmtNumber(grade, lang, digits: 2)), style: context.text.titleLarge),
          onTap: enter,
        ),
        if (grade == null && due)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton(onPressed: enter, child: Text(l.enterGrade)),
                OutlinedButton(
                  onPressed: () {
                    if (context.ensureOpen()) context.store.postponeThesisGrade(part);
                  },
                  child: Text(l.notOutYet),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class ThesisGradeForm extends StatefulWidget {
  const ThesisGradeForm(this.part, {super.key});

  final int part;

  @override
  State<ThesisGradeForm> createState() => _ThesisGradeFormState();
}

class _ThesisGradeFormState extends State<ThesisGradeForm> {
  final _grade = TextEditingController();
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final g = context.data.thesis.gradeOf(widget.part);
    if (!_ready && g != null) _grade.text = fmtNumber(g, context.lang, digits: 3);
    _ready = true;
  }

  @override
  void dispose() {
    _grade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FormBody(
        title: context.l.reqThesisGrade('TCC${widget.part}'),
        onSave: () {
          final g = parseDecimal(_grade.text);
          if (g == null || g > 20) return context.l.gradeError;
          context.store.setThesisGrade(widget.part, g);
          return null;
        },
        children: [TextInput(_grade, label: context.l.grade, decimal: true, helper: context.l.gradeHint)],
      );
}

/// A quarter that opens for review on its last day.
class QuarterRow extends StatelessWidget {
  const QuarterRow({
    super.key,
    required this.quarter,
    required this.done,
    required this.onOpen,
    this.summary,
  });

  final int quarter;
  final bool done;
  final String? summary;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final last = Day.lastOfMonth(2027, quarter * 3);
    final open = !context.today.isBefore(last);
    return PanelRow(
      title: l.quarterName(quarter),
      subtitle: summary ?? (open ? l.notReviewed : l.quarterNotYet(fmtDay(last, context.lang))),
      leading: Icon(
        done ? Icons.check_circle : Icons.circle_outlined,
        color: done ? context.colors.done : context.colors.muted,
      ),
      onTap: open && done ? onOpen : null,
      trailing: open && !done ? FilledButton(onPressed: onOpen, child: Text(l.reviewAction)) : null,
    );
  }
}

class ThesisReviewForm extends StatefulWidget {
  const ThesisReviewForm(this.quarter, {super.key});

  final int quarter;

  @override
  State<ThesisReviewForm> createState() => _ThesisReviewFormState();
}

class _ThesisReviewFormState extends State<ThesisReviewForm> {
  final _comment = TextEditingController();
  int _own = 5;
  int? _tutor, _professor;
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final r = context.data.thesis.reviews[widget.quarter];
    if (!_ready && r != null) {
      _own = r.own;
      _tutor = r.tutor;
      _professor = r.professor;
      _comment.text = r.comment;
    }
    _ready = true;
  }

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return FormBody(
      title: l.thesisReviewTitle(l.quarterName(widget.quarter)),
      onSave: () {
        context.store.setThesisReview(
          widget.quarter,
          ThesisReview(own: _own, tutor: _tutor, professor: _professor, comment: _comment.text.trim()),
        );
        return null;
      },
      children: [
        ScoreField(label: l.reviewOwn, value: _own, onChanged: (v) => setState(() => _own = v!)),
        ScoreField(
          label: l.reviewTutor,
          value: _tutor,
          emptyLabel: l.noFeedback,
          onChanged: (v) => setState(() => _tutor = v),
        ),
        ScoreField(
          label: l.reviewProfessor,
          value: _professor,
          emptyLabel: l.noFeedback,
          onChanged: (v) => setState(() => _professor = v),
        ),
        TextInput(_comment, label: l.optional(l.comment), lines: 3),
      ],
    );
  }
}

class ThesisPhasesForm extends StatefulWidget {
  const ThesisPhasesForm({super.key});

  @override
  State<ThesisPhasesForm> createState() => _ThesisPhasesFormState();
}

class _ThesisPhasesFormState extends State<ThesisPhasesForm> {
  Day? _start;
  Day? _end;

  @override
  Widget build(BuildContext context) {
    final start = _start ?? context.data.thesis.phase2Start;
    final end = _end ?? context.data.thesis.phase2End;
    return FormBody(
      title: 'TCC2',
      onSave: () {
        if (!start.isBefore(end)) return context.l.phasesError;
        context.store.setThesisPhases(start.addDays(-1), start, end);
        return null;
      },
      children: [
        DayField(
          label: context.l.startDate,
          value: start,
          first: const Day(2027, 1, 2),
          onChanged: (d) => setState(() => _start = d),
        ),
        DayField(label: context.l.tcc2Ends, value: end, onChanged: (d) => setState(() => _end = d)),
      ],
    );
  }
}

class DefenceForm extends StatefulWidget {
  const DefenceForm({super.key});

  @override
  State<DefenceForm> createState() => _DefenceFormState();
}

class _DefenceFormState extends State<DefenceForm> {
  final _grade = TextEditingController();
  Day? _day;

  @override
  void dispose() {
    _grade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final planned = context.data.thesis.defence;
    final day = _day ?? (planned == null || planned.isAfter(context.today) ? context.today : planned);
    return FormBody(
      title: context.l.defended,
      onSave: () {
        final g = parseDecimal(_grade.text);
        if (g == null || g > 20) return context.l.gradeError;
        context.store.setDefence(defence: day, grade: g);
        return null;
      },
      children: [
        DayField(
          label: context.l.defenceDay,
          value: day,
          last: context.today,
          onChanged: (d) => setState(() => _day = d),
        ),
        TextInput(_grade, label: context.l.grade, decimal: true, helper: context.l.gradeHint),
      ],
    );
  }
}

/// Plans the defence before there is a grade, so the app can remind of it.
class DefenceDayForm extends StatefulWidget {
  const DefenceDayForm({super.key});

  @override
  State<DefenceDayForm> createState() => _DefenceDayFormState();
}

class _DefenceDayFormState extends State<DefenceDayForm> {
  Day? _day;

  @override
  Widget build(BuildContext context) {
    final day = _day ?? context.data.thesis.defence ?? context.today;
    return FormBody(
      title: context.l.planDefence,
      onSave: () {
        context.store.setDefence(defence: day);
        return null;
      },
      children: [
        DayField(label: context.l.defenceDay, value: day, onChanged: (d) => setState(() => _day = d)),
      ],
    );
  }
}
