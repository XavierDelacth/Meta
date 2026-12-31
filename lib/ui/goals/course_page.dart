import 'package:material_ui/material_ui.dart';

import '../../domain/day.dart';
import '../../domain/progress.dart';
import '../common/format.dart';
import '../common/forms.dart';
import '../common/scope.dart';
import '../common/themes.dart';
import '../common/widgets.dart';
import 'goal_page.dart';

class CoursePage extends StatelessWidget {
  const CoursePage(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final r = context.data.exams[id];
    final stage = examStage(r);
    final due = context.data.goal(id).due;
    final passed = stage == ExamStage.passed;
    final reached = [
      (ExamStage.exam, l.examTitle, r?.exam, due),
      if (r?.exam != null && r!.exam! < passGrade) (ExamStage.resit, l.resitTitle, r.resit, r.resitDate),
      if (r?.resit != null && r!.resit! < passGrade) (ExamStage.special, l.specialTitle, r.special, const Day(2027, 9, 30)),
    ];
    return GoalPage(
      id: id,
      children: [
        Panel(
          children: [
            for (final (s, name, grade, day) in reached)
              _StageRow(id: id, stage: s, name: name, grade: grade, day: day, open: s == stage),
          ],
        ),
        if (passed || stage == ExamStage.failed) ...[
          const SizedBox(height: 20),
          Row(
            children: [
              Icon(
                passed && r!.photos.isNotEmpty
                    ? Icons.check_circle
                    : passed
                        ? Icons.photo_camera_outlined
                        : Icons.cancel_outlined,
                color: passed && r!.photos.isNotEmpty ? context.colors.done : context.colors.accent,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  !passed ? l.courseFailed : (r!.photos.isEmpty ? l.photoMissing : l.coursePassed),
                  style: context.text.titleLarge,
                ),
              ),
            ],
          ),
        ],
        if (passed) ...[
          if (r!.photos.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(l.coursePhotoHelp, style: context.text.bodySmall),
            ),
          const SizedBox(height: 14),
          for (final p in r.photos) ...[
            _photo(context, p),
            const SizedBox(height: 14),
          ],
          if (r.photos.length < 2) _photo(context, null, label: r.photos.isEmpty ? null : l.optional(l.secondPhoto)),
        ],
      ],
    );
  }

  Widget _photo(BuildContext context, String? photo, {String? label}) => PhotoField(
        key: ValueKey(photo),
        photo: photo,
        label: label,
        target: 'exam:$id',
        confirmRemoval: true,
        onChanged: (p) => p == null
            ? context.store.removeExamPhoto(id, photo!)
            : context.store.addExamPhoto(id, p),
      );
}

class _StageRow extends StatelessWidget {
  const _StageRow({
    required this.id,
    required this.stage,
    required this.name,
    required this.grade,
    required this.day,
    required this.open,
  });

  final String id;
  final ExamStage stage;
  final String name;
  final double? grade;
  final Day? day;
  final bool open;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final lang = context.lang;
    final again = context.data.exams[id]?.askAgainOn;
    void enter() => openForm(context, GradeForm(id: id, stage: stage, name: name, grade: grade));
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(name, style: context.text.titleMedium)),
              if (grade != null)
                Text(
                  l.gradeValue(fmtNumber(grade!, lang, digits: 2)),
                  style: context.text.titleLarge?.copyWith(
                    color: grade! >= passGrade ? context.colors.done : Theme.of(context).colorScheme.error,
                  ),
                )
              else if (day != null)
                Text(fmtDay(day!, lang), style: context.text.bodySmall),
              if (grade != null)
                IconButton(tooltip: l.edit, onPressed: enter, icon: const Icon(Icons.edit_outlined, size: 20)),
            ],
          ),
          if (open && again != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(l.askAgain(fmtDay(again, lang)), style: context.text.bodySmall),
            ),
          if (open) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton(onPressed: enter, child: Text(l.enterGrade)),
                if (stage == ExamStage.resit)
                  OutlinedButton(
                    onPressed: () => openForm(context, ResitDateForm(id: id, day: day)),
                    child: Text(l.resitDate),
                  ),
                if (day != null && !context.today.isBefore(day!))
                  OutlinedButton(
                    onPressed: () {
                      if (context.ensureOpen()) context.store.postponeGrade(id);
                    },
                    child: Text(l.notOutYet),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class GradeForm extends StatefulWidget {
  const GradeForm({super.key, required this.id, required this.stage, required this.name, this.grade});

  final String id;
  final ExamStage stage;
  final String name;
  final double? grade;

  @override
  State<GradeForm> createState() => _GradeFormState();
}

class _GradeFormState extends State<GradeForm> {
  final _grade = TextEditingController();
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_ready && widget.grade != null) _grade.text = fmtNumber(widget.grade!, context.lang, digits: 2);
    _ready = true;
  }

  @override
  void dispose() {
    _grade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FormBody(
        title: '${context.goalNameOf(widget.id)}, ${widget.name.toLowerCase()}',
        onSave: () {
          final g = parseDecimal(_grade.text);
          if (g == null || g > 20) return context.l.gradeError;
          context.store.setGrade(widget.id, widget.stage, g);
          return null;
        },
        children: [
          TextInput(_grade, label: context.l.grade, decimal: true, helper: context.l.gradeHint),
        ],
      );
}

class ResitDateForm extends StatefulWidget {
  const ResitDateForm({super.key, required this.id, this.day});

  final String id;
  final Day? day;

  @override
  State<ResitDateForm> createState() => _ResitDateFormState();
}

class _ResitDateFormState extends State<ResitDateForm> {
  Day? _day;

  @override
  Widget build(BuildContext context) {
    final day = _day ?? widget.day ?? context.today;
    return FormBody(
      title: context.l.resitDate,
      onSave: () {
        context.store.setResitDate(widget.id, day);
        return null;
      },
      children: [
        DayField(label: context.l.day, value: day, onChanged: (d) => setState(() => _day = d)),
      ],
    );
  }
}
