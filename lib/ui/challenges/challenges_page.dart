import 'package:material_ui/material_ui.dart';

import '../../data/photo_store.dart';
import '../../domain/challenges.dart';
import '../../domain/day.dart';
import '../../domain/models.dart';
import '../common/format.dart';
import '../common/forms.dart';
import '../common/month_calendar.dart';
import '../common/scope.dart';
import '../common/themes.dart';
import '../common/widgets.dart';

class ChallengesPage extends StatelessWidget {
  const ChallengesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final today = context.today;
    final all = [...context.data.challenges]..sort((a, b) => b.end.compareTo(a.end));
    final running = [for (final c in all) if (!challengeState(c, today).over) c];
    final over = [for (final c in all) if (challengeState(c, today).over) c];
    return Scaffold(
      appBar: AppBar(title: Text(l.challenges)),
      body: PageBody(
        children: [
          Text(l.challengesIntro, style: context.text.bodyMedium),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: () => openForm(context, const ChallengeForm()),
            icon: const Icon(Icons.add),
            label: Text(l.newChallenge),
          ),
          const SizedBox(height: 20),
          if (all.isEmpty) Panel(children: [EmptyNote(l.noChallenges)]),
          if (running.isNotEmpty) Panel(children: [for (final c in running) ChallengeRow(c)]),
          if (over.isNotEmpty) ...[
            SectionTitle(l.challengesOver),
            Panel(children: [for (final c in over) ChallengeRow(c)]),
          ],
        ],
      ),
    );
  }
}

class ChallengeRow extends StatelessWidget {
  const ChallengeRow(this.c, {super.key});

  final Challenge c;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final state = challengeState(c, context.today);
    return PanelRow(
      title: c.name,
      subtitle: switch (state) {
        ChallengeState.coming => l.challengeStarts(fmtDay(c.start, context.lang)),
        ChallengeState.active => _progress(context, c),
        ChallengeState.unanswered => l.challengeToAnswer(unansweredDays(c)),
        _ => l.challengeKeptOf(keptDays(c), c.days),
      },
      leading: Icon(
        switch (state) {
          ChallengeState.kept => Icons.check_circle,
          ChallengeState.missed => Icons.cancel_outlined,
          ChallengeState.unanswered => Icons.help_outline,
          _ => Icons.local_fire_department_outlined,
        },
        color: switch (state) {
          ChallengeState.kept => context.colors.done,
          ChallengeState.missed || ChallengeState.unanswered => context.colors.accent,
          _ => context.colors.track,
        },
      ),
      below: Padding(padding: const EdgeInsets.only(top: 6), child: LaneBar(keptDays(c) / c.days)),
      onTap: () => Navigator.push<void>(context, MaterialPageRoute(builder: (_) => ChallengePage(c.id))),
    );
  }
}

String _progress(BuildContext context, Challenge c) {
  final l = context.l;
  final n = context.today.differenceInDays(c.start) + 1;
  final run = challengeStreak(c, context.today);
  return [l.challengeDay(n, c.days), if (run > 0) l.streakDays(run)].join(', ');
}

class ChallengePage extends StatelessWidget {
  const ChallengePage(this.id, {super.key});

  final String id;

  Future<void> _edit(BuildContext context, Challenge c) async {
    await openForm(context, ChallengeForm(challenge: c));
    if (context.mounted && !context.store.data.challenges.any((x) => x.id == id)) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final lang = context.lang;
    final today = context.today;
    final c = context.data.challenges.where((x) => x.id == id).firstOrNull;
    if (c == null) return const Scaffold();
    final state = challengeState(c, today);
    final yesterday = today.addDays(-1);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: l.edit,
            onPressed: () => _edit(context, c),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: PageBody(
        children: [
          Semantics(header: true, child: Text(c.name, style: context.text.headlineMedium)),
          const SizedBox(height: 4),
          Text(l.challengePeriod(fmtDay(c.start, lang), fmtDay(c.end, lang)), style: context.text.bodyMedium),
          const SizedBox(height: 12),
          LaneBar(keptDays(c) / c.days, height: 12),
          const SizedBox(height: 6),
          Text(
            switch (state) {
              ChallengeState.coming => l.challengeStarts(fmtDay(c.start, lang)),
              ChallengeState.active => _progress(context, c),
              _ => l.challengeKeptOf(keptDays(c), c.days),
            },
            style: context.text.titleSmall,
          ),
          if (bestStreak(c) > 0) Text(l.challengeBest(l.daysCount(bestStreak(c))), style: context.text.bodySmall),
          const SizedBox(height: 16),
          if (c.includes(yesterday) && !c.answers.containsKey(yesterday)) ...[
            _Question(c, yesterday, l.challengeYesterday),
            const SizedBox(height: 10),
          ],
          if (state == ChallengeState.active) _Question(c, today, l.challengeToday),
          if (state.over) _Result(c, state),
          SectionTitle(l.challengeDays),
          MonthCalendar(
            mark: (day) => !c.includes(day)
                ? DayMark(l.challengeOutside)
                : switch (c.answers[day]) {
                    true => DayMark(l.yes, fill: context.colors.track, icon: Icons.check),
                    false => DayMark(l.no, fill: context.colors.accent, icon: Icons.close),
                    null => DayMark(l.challengeNoAnswer, fill: null),
                  },
            onTap: (day) {
              if (c.includes(day)) openForm(context, _AnswerForm(c, day));
            },
          ),
          const SizedBox(height: 10),
          Text(l.challengeCalendarHelp, style: context.text.bodySmall),
        ],
      ),
    );
  }
}

class _Question extends StatelessWidget {
  const _Question(this.c, this.day, this.text);

  final Challenge c;
  final Day day;
  final String text;

  @override
  Widget build(BuildContext context) => Panel(
        padding: const EdgeInsets.all(16),
        children: [
          ChoiceField<bool>(
            label: text,
            options: {true: context.l.yes, false: context.l.no},
            value: c.answers[day],
            onChanged: (kept) {
              if (context.ensureOpen()) context.store.answerChallenge(c.id, day, kept);
            },
          ),
        ],
      );
}

/// How it went, and more time for those who want it.
class _Result extends StatelessWidget {
  const _Result(this.c, this.state);

  final Challenge c;
  final ChallengeState state;

  void _extend(BuildContext context, Day end) {
    if (!context.ensureOpen()) return;
    context.store.extendChallenge(c.id, end.isAfter(challengeLastDay) ? challengeLastDay : end);
    context.snack(context.l.saved);
  }

  Future<void> _pick(BuildContext context, Day first) async {
    DateTime t(Day d) => DateTime(d.year, d.month, d.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: t(first),
      firstDate: t(first),
      lastDate: t(challengeLastDay),
    );
    if (picked != null && context.mounted) _extend(context, Day.fromDateTime(picked));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final base = extensionBase(c, context.today);
    final (icon, color, title) = switch (state) {
      ChallengeState.kept => (Icons.emoji_events, context.colors.done, l.challengeKept),
      ChallengeState.missed => (Icons.cancel_outlined, context.colors.accent, l.challengeMissed),
      _ => (Icons.help_outline, context.colors.accent, l.challengeToAnswer(unansweredDays(c))),
    };
    return Panel(
      padding: const EdgeInsets.symmetric(vertical: 6),
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(width: 14),
              Expanded(child: Text(title, style: context.text.titleLarge)),
            ],
          ),
        ),
        if (base.isBefore(challengeLastDay))
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.challengeContinue, style: context.text.titleMedium),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (text, end) in [
                      (l.challengeMoreDays(7), base.addDays(7)),
                      (l.challengeMoreDays(15), base.addDays(15)),
                      (l.challengeMoreMonth, base.addMonths(1)),
                    ])
                      OutlinedButton(onPressed: () => _extend(context, end), child: Text(text)),
                    OutlinedButton.icon(
                      onPressed: () => _pick(context, base.addDays(1)),
                      icon: const Icon(Icons.calendar_today_outlined, size: 18),
                      label: Text(l.challengePickDate),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _AnswerForm extends StatefulWidget {
  const _AnswerForm(this.c, this.day);

  final Challenge c;
  final Day day;

  @override
  State<_AnswerForm> createState() => _AnswerFormState();
}

class _AnswerFormState extends State<_AnswerForm> {
  late bool? _kept = widget.c.answers[widget.day];

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final store = context.store;
    void answer(bool? kept) => store.answerChallenge(widget.c.id, widget.day, kept);
    return FormBody(
      title: capital(fmtDayLong(widget.day, context.lang)),
      onSave: () {
        if (_kept == null) return l.challengeAnswerError;
        answer(_kept);
        return null;
      },
      onDelete: widget.c.answers.containsKey(widget.day) ? () => answer(null) : null,
      children: [
        ChoiceField<bool>(
          label: l.challengeThatDay,
          options: {true: l.yes, false: l.no},
          value: _kept,
          onChanged: (v) => setState(() => _kept = v),
        ),
      ],
    );
  }
}

class ChallengeForm extends StatefulWidget {
  const ChallengeForm({super.key, this.challenge});

  final Challenge? challenge;

  @override
  State<ChallengeForm> createState() => _ChallengeFormState();
}

class _ChallengeFormState extends State<ChallengeForm> {
  late final _name = TextEditingController(text: widget.challenge?.name);
  late final _days = TextEditingController(text: '${widget.challenge?.days ?? 30}');
  late bool _byDays = widget.challenge == null;
  late Day? _start = widget.challenge?.start;
  late Day? _end = widget.challenge?.end;

  @override
  void initState() {
    super.initState();
    _days.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    _days.dispose();
    super.dispose();
  }

  Day _within(Day d) {
    const first = Day(2027, 1, 1);
    return d.isBefore(first) ? first : (d.isAfter(challengeLastDay) ? challengeLastDay : d);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final store = context.store;
    final old = widget.challenge;
    final start = _start ?? _within(context.today);
    final days = int.tryParse(_days.text) ?? 0;
    // A longer number than a year is refused anyway.
    final byDays = days >= 1 && days <= 999 ? start.addDays(days - 1) : null;
    final picked = _end != null && !_end!.isBefore(start) ? _end! : _within(start.addDays(29));
    return FormBody(
      title: old == null ? l.newChallenge : l.edit,
      onSave: () {
        final name = _name.text.trim();
        if (name.isEmpty) return l.challengeNameError;
        if (_byDays && days < 1) return l.challengeDaysError;
        final end = _byDays ? byDays : picked;
        if (end == null || end.isAfter(challengeLastDay)) return l.challengeEndError;
        store.saveChallenge(
          Challenge(id: old?.id ?? newId(), name: name, start: start, end: end, answers: old?.answers ?? const {}),
        );
        return null;
      },
      onDelete: old == null ? null : () => store.deleteChallenge(old.id),
      children: [
        TextInput(_name, label: l.challengeName, helper: l.challengeNameHelp),
        DayField(label: l.startDate, value: start, onChanged: (d) => setState(() => _start = d)),
        ChoiceField<bool>(
          label: l.challengeLength,
          options: {true: l.challengeByDays, false: l.challengeByDate},
          value: _byDays,
          onChanged: (v) => setState(() => _byDays = v),
        ),
        if (_byDays)
          TextInput(
            _days,
            label: l.challengeHowMany,
            integer: true,
            helper: byDays == null || byDays.isAfter(challengeLastDay)
                ? null
                : l.challengeEnds(fmtDay(byDays, context.lang)),
          )
        else
          DayField(
            label: l.challengeEnd,
            value: picked,
            first: start,
            onChanged: (d) => setState(() => _end = d),
          ),
      ],
    );
  }
}
