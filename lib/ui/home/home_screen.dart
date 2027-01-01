import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/day.dart';
import '../../domain/insights.dart';
import '../../domain/models.dart';
import '../../domain/pace.dart';
import '../../domain/progress.dart';
import '../../domain/requests.dart';
import '../challenges/challenges_page.dart';
import '../common/format.dart';
import '../common/navigation.dart';
import '../common/scope.dart';
import '../common/themes.dart';
import '../common/widgets.dart';
import '../events/event_page.dart';
import 'track_view.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final d = context.data;
    final today = context.today;
    final requests = context.store.readOnly ? const <PendingRequest>[] : pendingRequests(d, today);
    // A finished one stays a week, for its result and for more time.
    final challenges = [
      for (final c in d.challenges)
        if (!today.isBefore(c.start) && !today.isAfter(c.end.addDays(7))) c,
    ];
    final next = upcoming(d, today).take(5).toList();
    return Scaffold(
      body: SafeArea(
        child: PageBody(
          storageKey: 'home',
          children: [
            const SizedBox(height: 10),
            _Header(today),
            if (context.store.readOnly) _Notice(l.yearClosed, Icons.lock_outline),
            if (context.store.saveError != null) _Notice(l.saveFailed, Icons.error_outline),
            const SizedBox(height: 12),
            TrackView(earned: totalPercent(d), expected: expectedPercent(d, today)),
            const SizedBox(height: 12),
            _Pace(totalPercent(d), expectedPercent(d, today)),
            if (requests.isNotEmpty) ...[
              SectionTitle(l.toAnswer),
              Panel(children: [for (final r in requests) _RequestRow(r)]),
            ],
            SectionTitle(l.today),
            _Habits(today),
            if (challenges.isNotEmpty) ...[
              SectionTitle(l.challenges),
              Panel(children: [for (final c in challenges) ChallengeRow(c)]),
            ],
            SectionTitle(l.nextUp),
            Panel(
              children: [
                if (next.isEmpty) EmptyNote(l.nothingNext),
                for (final x in next) DatedRow(x),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.today);

  final Day today;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final text = today.year < 2027
        ? l.startsIn(const Day(2027, 1, 1).differenceInDays(today))
        : today.year > 2027
            ? l.yearOver
            : l.daysLeft(const Day(2027, 12, 31).differenceInDays(today));
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: 12,
      children: [
        Semantics(header: true, child: Text('Meu 2027', style: context.text.headlineMedium)),
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(text, style: context.text.titleSmall?.copyWith(color: context.colors.muted)),
        ),
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice(this.text, this.icon);

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Panel(
          padding: const EdgeInsets.all(14),
          children: [
            Row(
              children: [
                Icon(icon, color: context.colors.accent),
                const SizedBox(width: 12),
                Expanded(child: Text(text, style: context.text.bodyMedium)),
              ],
            ),
          ],
        ),
      );
}

class _Pace extends StatelessWidget {
  const _Pace(this.earned, this.expected);

  final double earned;
  final double expected;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final lang = context.lang;
    final gap = earned - expected;
    final n = fmtNumber(gap.abs(), lang);
    return Column(
      children: [
        Text(
          gap.abs() < 0.5 ? l.paceOn : (gap > 0 ? l.paceAhead(n) : l.paceBehind(n)),
          textAlign: TextAlign.center,
          style: context.text.titleLarge,
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 5,
              height: 16,
              decoration: BoxDecoration(color: context.colors.pace, borderRadius: BorderRadius.circular(3)),
            ),
            const SizedBox(width: 8),
            Flexible(child: Text(l.paceMarker(fmtPercent(expected, lang)), style: context.text.bodySmall)),
          ],
        ),
      ],
    );
  }
}

class _Habits extends StatelessWidget {
  const _Habits(this.today);

  final Day today;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    if (today.year != 2027) {
      return Panel(children: [EmptyNote(today.year < 2027 ? l.habitsStart : l.habitsEnded)]);
    }
    final d = context.data;
    return Panel(
      children: [
        for (final g in d.goals.where((g) => g.kind == GoalKind.habit)) _HabitRow(g, today),
      ],
    );
  }
}

class _HabitRow extends StatelessWidget {
  const _HabitRow(this.goal, this.today);

  final Goal goal;
  final Day today;

  @override
  Widget build(BuildContext context) {
    final marks = context.data.habits[goal.id] ?? const {};
    final done = marks.contains(today);
    return Semantics(
      checked: done,
      child: PanelRow(
        title: context.goalName(goal),
        subtitle: context.l.streakDays(streak(marks, today)),
        onTap: () {
          if (!context.ensureOpen()) return;
          HapticFeedback.lightImpact();
          context.store.toggleHabit(goal.id, today);
        },
        trailing: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? context.colors.track : Colors.transparent,
            border: Border.all(color: done ? context.colors.track : context.colors.muted, width: 2),
          ),
          child: done ? Icon(Icons.check, color: Theme.of(context).colorScheme.onPrimary) : null,
        ),
      ),
    );
  }
}

class _RequestRow extends StatelessWidget {
  const _RequestRow(this.r);

  final PendingRequest r;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    String goal() => context.goalNameOf(r.goalId!);
    final (icon, text) = switch (r.kind) {
      RequestKind.startWeight => (Icons.monitor_weight_outlined, l.reqStartWeight),
      RequestKind.startEnglish => (Icons.translate, l.reqStartEnglish),
      RequestKind.grade => (Icons.school_outlined, l.reqGrade(goal())),
      RequestKind.thesisGrade => (Icons.school_outlined, l.reqThesisGrade('TCC${r.number}')),
      RequestKind.resitDate => (Icons.event_outlined, l.reqResitDate(goal())),
      RequestKind.examPhoto => (Icons.photo_camera_outlined, l.reqExamPhoto(goal())),
      RequestKind.monthWeight => (
          Icons.monitor_weight_outlined,
          l.reqMonthWeight(fmtMonth(r.number!, context.lang))
        ),
      RequestKind.quarter => (Icons.rate_review_outlined, l.reqQuarter(l.quarterName(r.number!))),
      RequestKind.interviewAnswer => (Icons.work_outline, l.reqInterviewAnswer(r.interview!.company)),
      RequestKind.jobStart => (Icons.work_outline, l.reqJobStart(r.interview!.company)),
    };
    return PanelRow(
      title: text,
      leading: Icon(icon, color: context.colors.accent),
      onTap: () => openRequest(context, r),
    );
  }
}

class DatedRow extends StatelessWidget {
  const DatedRow(this.item, {super.key, this.showDistance = true});

  final DatedItem item;
  final bool showDistance;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final goal = item.goalId == null ? null : context.data.goal(item.goalId!);
    final n = item.day.differenceInDays(context.today);
    final done = goal != null && goalFraction(context.data, goal) >= 1;
    return PanelRow(
      title: switch (item.phase) {
        ThesisDate.tcc1Ends => l.tcc1Ends,
        ThesisDate.tcc2Starts => l.tcc2Starts,
        ThesisDate.tcc2Ends => l.tcc2Ends,
        null => goal == null ? item.name! : context.goalName(goal),
      },
      subtitle: !showDistance || n < 0
          ? null
          : n == 0
              ? l.today
              : (n == 1 ? l.tomorrow : l.inDays(n)),
      leading: DateBadge(day: '${item.day.day}', month: fmtMonthShort(item.day.month, context.lang)),
      trailing: done
          ? Icon(Icons.check_circle, color: context.colors.done)
          : goal?.image != null
              ? CoverImage(goal!.id, height: 56, width: 56)
              : null,
      onTap: () => openDated(context, item),
    );
  }
}
