import 'package:material_ui/material_ui.dart';

import '../../data/photo_store.dart';
import '../../domain/day.dart';
import '../../domain/models.dart';
import '../common/format.dart';
import '../common/forms.dart';
import '../common/labels.dart';
import '../common/scope.dart';
import '../common/themes.dart';
import '../common/widgets.dart';
import '../goals/goal_page.dart';

class JobPage extends StatelessWidget {
  const JobPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final all = [...context.data.interviews]..sort((a, b) => b.day.compareTo(a.day));
    return GoalPage(
      id: 'job',
      children: [
        FilledButton.icon(
          onPressed: () => openForm(context, const InterviewForm()),
          icon: const Icon(Icons.add),
          label: Text(l.calledForInterview),
        ),
        if (all.isEmpty) ...[
          const SizedBox(height: 16),
          Panel(children: [EmptyNote(l.noInterviews)]),
        ],
        for (final (status, title) in [
          (InterviewStatus.pending, l.pendingList),
          (InterviewStatus.accepted, l.acceptedList),
          (InterviewStatus.rejected, l.memoryList),
        ])
          if (all.any((i) => i.status == status)) ...[
            SectionTitle(title),
            Panel(
              children: [
                for (final i in all)
                  if (i.status == status) _InterviewRow(i),
              ],
            ),
          ],
      ],
    );
  }
}

Interview _withStatus(Interview i, InterviewStatus s, {Day? startedOn}) => Interview(
      id: i.id,
      company: i.company,
      sector: i.sector,
      day: i.day,
      rating: i.rating,
      comment: i.comment,
      status: s,
      startedOn: startedOn,
    );

class _InterviewRow extends StatelessWidget {
  const _InterviewRow(this.i);

  final Interview i;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    void answer(InterviewStatus s) {
      if (context.ensureOpen()) context.store.saveInterview(_withStatus(i, s));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PanelRow(
          title: i.company,
          subtitle: [
            fmtDay(i.day, context.lang),
            if (i.sector.isNotEmpty) sectorName(l, i.sector),
            if (i.comment.isNotEmpty) i.comment,
          ].join(', '),
          trailing: i.rating == null
              ? null
              : Text(l.outOfTen('${i.rating}'), style: context.text.titleLarge),
          onTap: () => openForm(context, InterviewForm(interview: i), saved: true),
        ),
        if (i.status == InterviewStatus.pending)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton(onPressed: () => answer(InterviewStatus.accepted), child: Text(l.accepted)),
                OutlinedButton(onPressed: () => answer(InterviewStatus.rejected), child: Text(l.rejected)),
              ],
            ),
          ),
        if (i.status == InterviewStatus.accepted)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: i.startedOn == null
                ? FilledButton(
                    onPressed: () => openForm(context, JobStartForm(i)),
                    child: Text(l.setStart, textAlign: TextAlign.center),
                  )
                : TextButton.icon(
                    onPressed: () => openForm(context, JobStartForm(i)),
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    label: Text(l.startedDay(fmtDay(i.startedOn!, context.lang))),
                  ),
          ),
      ],
    );
  }
}

class InterviewForm extends StatefulWidget {
  const InterviewForm({super.key, this.interview});

  final Interview? interview;

  @override
  State<InterviewForm> createState() => _InterviewFormState();
}

class _InterviewFormState extends State<InterviewForm> {
  static const _other = 'other';

  late final _company = TextEditingController(text: widget.interview?.company);
  /// A key of [sectorKeys], [_other], or null when none is chosen.
  late String? _sector = switch (widget.interview?.sector ?? '') {
    '' => null,
    final s when sectorKeys.contains(s) => s,
    _ => _other,
  };
  late final _ownSector = TextEditingController(
    text: sectorKeys.contains(widget.interview?.sector) ? null : widget.interview?.sector,
  );
  late final _comment = TextEditingController(text: widget.interview?.comment);
  late Day? _day = widget.interview?.day;
  late int? _rating = widget.interview?.rating;
  late InterviewStatus _status = widget.interview?.status ?? InterviewStatus.pending;

  @override
  void dispose() {
    _company.dispose();
    _ownSector.dispose();
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final store = context.store;
    final day = _day ?? context.today;
    final old = widget.interview;
    return FormBody(
      title: l.interview,
      onSave: () {
        final company = _company.text.trim();
        if (company.isEmpty) return l.companyError;
        final sector = _sector == _other ? _ownSector.text.trim() : _sector ?? '';
        if (_sector == _other && sector.isEmpty) return l.sectorError;
        store.saveInterview(Interview(
          id: old?.id ?? newId(),
          company: company,
          sector: sector,
          day: day,
          rating: _rating,
          comment: _comment.text.trim(),
          status: _status,
          startedOn: _status == InterviewStatus.accepted ? old?.startedOn : null,
        ));
        return null;
      },
      onDelete: old == null ? null : () => store.deleteInterview(old.id),
      children: [
        TextInput(_company, label: l.company),
        ChoiceField(
          label: l.optional(l.sector),
          options: {for (final k in sectorKeys) k: sectorName(l, k), _other: l.sectorOther},
          value: _sector,
          onChanged: (k) => setState(() => _sector = k == _sector ? null : k),
        ),
        if (_sector == _other) TextInput(_ownSector, label: l.sectorOwn),
        DayField(label: l.interviewDay, value: day, onChanged: (d) => setState(() => _day = d)),
        ScoreField(
          label: l.howItWent,
          value: _rating,
          emptyLabel: l.notRated,
          onChanged: (v) => setState(() => _rating = v),
        ),
        TextInput(_comment, label: l.optional(l.comment), lines: 3),
        if (old != null)
          ChoiceField(
            label: l.interview,
            options: {
              InterviewStatus.pending: l.pendingList,
              InterviewStatus.accepted: l.accepted,
              InterviewStatus.rejected: l.rejected,
            },
            value: _status,
            onChanged: (v) => setState(() => _status = v),
          ),
      ],
    );
  }
}

class JobStartForm extends StatefulWidget {
  const JobStartForm(this.interview, {super.key});

  final Interview interview;

  @override
  State<JobStartForm> createState() => _JobStartFormState();
}

class _JobStartFormState extends State<JobStartForm> {
  late Day? _day = widget.interview.startedOn;

  @override
  Widget build(BuildContext context) {
    final day = _day ?? context.today;
    return FormBody(
      title: widget.interview.company,
      onSave: () {
        context.store.saveInterview(
          _withStatus(widget.interview, InterviewStatus.accepted, startedOn: day),
        );
        return null;
      },
      children: [
        DayField(
          label: context.l.startedOn,
          value: day,
          last: context.today,
          onChanged: (d) => setState(() => _day = d),
        ),
      ],
    );
  }
}
