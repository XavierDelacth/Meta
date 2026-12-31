import 'package:material_ui/material_ui.dart';

import '../../domain/insights.dart';
import '../../domain/models.dart';
import '../../domain/pace.dart';
import '../../domain/progress.dart';
import '../common/format.dart';
import '../common/forms.dart';
import '../common/month_calendar.dart';
import '../common/scope.dart';
import '../common/themes.dart';
import '../common/widgets.dart';
import '../diary/diary_forms.dart';
import '../goals/goal_page.dart';
import 'charts.dart';
import 'weight_forms.dart';

class HealthPage extends StatefulWidget {
  const HealthPage({super.key});

  @override
  State<HealthPage> createState() => _HealthPageState();
}

class _HealthPageState extends State<HealthPage> {
  int? _month;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final lang = context.lang;
    final d = context.data;
    final today = context.today;
    final month = _month ?? (today.year == 2027 ? today.month : (today.year < 2027 ? 1 : 12));
    final days = gymDays(d);
    final gym = gymTotals(d, month);
    final weighIns = [...d.weighIns]..sort((a, b) => b.day.compareTo(a.day));
    return GoalPage(
      id: 'weight',
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            FilledButton.icon(
              onPressed: () => openForm(context, const DiaryForm(DiaryType.gym)),
              icon: const Icon(Icons.fitness_center),
              label: Text(l.gymToday),
            ),
            OutlinedButton.icon(
              onPressed: () => openForm(context, d.startKg == null ? const StartWeightForm() : const WeighInForm()),
              icon: const Icon(Icons.monitor_weight_outlined),
              label: Text(l.addWeighIn),
            ),
          ],
        ),
        SectionTitle(l.evolution),
        if (d.startKg == null)
          Panel(children: [EmptyNote(l.noWeights)])
        else
          Panel(
            children: [
              if (latestWeighIn(d) != null) _Summary(month: today.year == 2027 ? today.month : 12),
              Padding(padding: const EdgeInsets.fromLTRB(16, 14, 12, 16), child: WeightChart(d)),
            ],
          ),
        SectionTitle(l.gymLegend),
        MonthCalendar(
          onMonth: (m) => setState(() => _month = m),
          mark: (day) => switch (days[day]) {
            true => DayMark(l.gymWithCardio, fill: context.colors.track, icon: Icons.favorite),
            false => DayMark(l.gymNoCardio, fill: context.colors.track, icon: Icons.fitness_center),
            null => DayMark(l.noGym),
          },
        ),
        const SizedBox(height: 10),
        Text(l.gymDaysMonth('${gym.cardio}', '${gym.gym}'), style: context.text.titleSmall),
        const SizedBox(height: 14),
        Panel(padding: const EdgeInsets.fromLTRB(12, 14, 12, 16), children: [GymChart(d)]),
        SectionTitle(l.weighIns),
        Panel(
          children: [
            PanelRow(
              title: l.startWeight,
              trailing: Text(
                d.startKg == null ? '?' : l.kg(fmtNumber(d.startKg!, lang)),
                style: context.text.titleLarge,
              ),
              onTap: () => openForm(context, const StartWeightForm()),
            ),
            for (final w in weighIns)
              PanelRow(
                title: fmtDay(w.day, lang),
                subtitle: w.reason,
                trailing: Text(l.kg(fmtNumber(w.kg, lang)), style: context.text.titleLarge),
                onTap: () => openForm(context, WeighInForm(weighIn: w), saved: true),
              ),
          ],
        ),
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.month});

  final int month;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final lang = context.lang;
    final d = context.data;
    final change = monthWeight(d, month).changeKg;
    final last = latestWeighIn(d)!;
    final lost = d.startKg! - last.kg;
    final planned = plannedLoss(context.today);
    final gap = planned - lost;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (change != null)
            Text(
              change.abs() < 0.05
                  ? l.sameKg
                  : change > 0
                      ? l.gainedKg(fmtNumber(change, lang))
                      : l.lostKg(fmtNumber(-change, lang)),
              style: context.text.titleLarge,
            ),
          Text(
            gap > 0.05 ? l.toPlan(fmtNumber(gap, lang)) : l.aheadPlan,
            style: context.text.bodyMedium,
          ),
          const SizedBox(height: 10),
          Text('${l.totalLost}: ${l.kg(fmtNumber(lost, lang))}', style: context.text.bodySmall),
          Text('${l.totalPlanned}: ${l.kg(fmtNumber(planned, lang))}', style: context.text.bodySmall),
        ],
      ),
    );
  }
}
