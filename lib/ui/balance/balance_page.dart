import 'package:material_ui/material_ui.dart';

import '../../domain/day.dart';
import '../../domain/models.dart';
import '../../domain/pace.dart';
import '../../domain/progress.dart';
import '../common/format.dart';
import '../common/labels.dart';
import '../common/navigation.dart';
import '../common/scope.dart';
import '../common/themes.dart';
import '../common/widgets.dart';
import '../goals/goal_page.dart';
import '../home/track_view.dart';
import '../quarter/quarter_review_page.dart';

class BalancePage extends StatelessWidget {
  const BalancePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final lang = context.lang;
    final d = context.data;
    final total = totalPercent(d);
    return Scaffold(
      appBar: AppBar(title: Text(l.balance)),
      body: PageBody(
        children: [
          TrackView(earned: total, expected: expectedPercent(d, context.today)),
          const SizedBox(height: 14),
          Text(
            l.finalSentence(fmtPercent(total, lang)),
            textAlign: TextAlign.center,
            style: context.text.titleLarge,
          ),
          SectionTitle(l.goals),
          Panel(
            children: [
              for (final a in Area.values)
                ExpansionTile(
                  shape: const Border(),
                  leading: Icon(areaIcon(a), color: context.colors.track),
                  title: Text(areaName(l, a), style: context.text.titleMedium),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      LaneBar(areaWeight(d, a) == 0 ? 0 : areaPercent(d, a) / areaWeight(d, a)),
                      Text(
                        l.ofWeight(fmtNumber(areaPercent(d, a), lang, digits: 2), fmtPercent(areaWeight(d, a), lang)),
                        style: context.text.bodySmall,
                      ),
                    ],
                  ),
                  children: [
                    for (final g in d.goals.where((g) => g.area == a))
                      PanelRow(
                        title: context.goalName(g),
                        subtitle: pointsText(context, g),
                        onTap: () => openGoal(context, g.id),
                      ),
                  ],
                ),
            ],
          ),
          SectionTitle(l.quarters),
          Panel(
            children: [
              for (var q = 1; q <= 4; q++)
                PanelRow(
                  title: l.quarterName(q),
                  subtitle: context.today.isBefore(Day.lastOfMonth(2027, q * 3))
                      ? l.quarterNotYet(fmtDay(Day.lastOfMonth(2027, q * 3), lang))
                      : null,
                  onTap: context.today.isBefore(Day.lastOfMonth(2027, q * 3))
                      ? null
                      : () => push(context, QuarterReviewPage(q)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
