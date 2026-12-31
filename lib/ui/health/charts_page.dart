import 'package:material_ui/material_ui.dart';

import '../../domain/insights.dart';
import '../common/scope.dart';
import '../common/widgets.dart';
import 'charts.dart';

/// Every health chart, away from the page used to record.
class ChartsPage extends StatelessWidget {
  const ChartsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final d = context.data;
    final exercises = exerciseDays(d);
    final cardio = [for (var m = 1; m <= 12; m++) cardioMinutes(d, m)].any((n) => n > 0);
    Widget chart(Widget child) => Panel(padding: const EdgeInsets.fromLTRB(14, 14, 14, 16), children: [child]);
    return Scaffold(
      appBar: AppBar(title: Text(l.charts)),
      body: PageBody(
        children: [
          SectionTitle(l.chartWeight),
          d.startKg == null ? Panel(children: [EmptyNote(l.noWeights)]) : chart(WeightChart(d)),
          SectionTitle(l.chartGym),
          chart(GymChart(d)),
          SectionTitle(l.chartCardio),
          cardio ? chart(CardioChart(d)) : Panel(children: [EmptyNote(l.noCardio)]),
          SectionTitle(l.chartExercises),
          exercises.isEmpty ? Panel(children: [EmptyNote(l.noExercises)]) : chart(ExerciseChart(exercises)),
        ],
      ),
    );
  }
}
