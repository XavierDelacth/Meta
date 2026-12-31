import 'package:material_ui/material_ui.dart';

import '../../domain/requests.dart';
import '../common/format.dart';
import '../common/scope.dart';
import '../common/widgets.dart';
import '../home/home_screen.dart';

class TimelinePage extends StatelessWidget {
  const TimelinePage({super.key});

  @override
  Widget build(BuildContext context) {
    final dates = yearDates(context.data).where((x) => x.day.year == 2027).toList();
    return Scaffold(
      appBar: AppBar(title: Text(context.l.timeline)),
      body: PageBody(
        children: [
          for (var m = 1; m <= 12; m++) ...[
            SectionTitle(capital(fmtMonth(m, context.lang))),
            Panel(
              children: [
                if (!dates.any((x) => x.day.month == m)) EmptyNote(context.l.timelineEmpty),
                for (final x in dates)
                  if (x.day.month == m) DatedRow(x),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
