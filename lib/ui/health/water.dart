import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../domain/day.dart';
import '../../domain/models.dart';
import '../common/format.dart';
import '../common/forms.dart';
import '../common/scope.dart';
import '../common/themes.dart';
import '../common/widgets.dart';

const _lastDay = Day(2027, 12, 31);

Day _latest(Day today) => today.isAfter(_lastDay) ? _lastDay : today;

String _litres(int ml, String lang) => fmtNumber(ml / 1000, lang, digits: 3);

/// Water drunk today, with one-tap amounts, and the last seven days.
class WaterPanel extends StatelessWidget {
  const WaterPanel({super.key});

  void _add(BuildContext context, int ml) {
    if (!context.ensureOpen()) return;
    final day = context.today;
    context.store.setWater(day, math.min(maxWaterMl, (context.data.water[day] ?? 0) + ml));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final lang = context.lang;
    final water = context.data.water;
    final end = _latest(context.today);
    final drunk = water[end];
    final open = context.today == end;
    return Panel(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(open ? l.today : fmtDay(end, lang), style: context.text.labelMedium),
              if (drunk != null)
                Text(l.litres(_litres(drunk, lang)), style: context.text.headlineMedium)
              else
                Text(l.waterNone, style: context.text.bodyMedium),
              const SizedBox(height: 12),
              if (open)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (ml, label) in [(250, '+250 ml'), (500, '+500 ml'), (1000, '+1 L')])
                      OutlinedButton(onPressed: () => _add(context, ml), child: Text(label)),
                  ],
                ),
              TextButton.icon(
                onPressed: () => openForm(context, WaterForm(day: end)),
                icon: const Icon(Icons.edit_outlined, size: 20),
                label: Text(l.waterType),
              ),
            ],
          ),
        ),
        Padding(padding: const EdgeInsets.fromLTRB(8, 12, 8, 8), child: _Week(end)),
      ],
    );
  }
}

/// One bar per day. Tap a day to fill it in or correct it.
class _Week extends StatelessWidget {
  const _Week(this.end);

  final Day end;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final lang = context.lang;
    final water = context.data.water;
    final days = [
      for (var i = 6; i >= 0; i--)
        if (end.addDays(-i).year == 2027) end.addDays(-i),
    ];
    // Two litres at least, so a single glass does not fill the chart.
    final most = [2000, for (final d in days) water[d] ?? 0].reduce(math.max);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final d in days)
            Expanded(
              child: Semantics(
                button: true,
                label: '${fmtDayLong(d, lang)}: ${l.litres(_litres(water[d] ?? 0, lang))}',
                excludeSemantics: true,
                child: InkWell(
                  key: ValueKey(d),
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => openForm(context, WaterForm(day: d)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      children: [
                        Text(
                          water[d] == null ? '' : fmtNumber(water[d]! / 1000, lang, digits: 2),
                          style: context.text.labelMedium,
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: 16,
                          height: math.max(2, 64 * (water[d] ?? 0) / most),
                          decoration: BoxDecoration(
                            color: water[d] == null ? context.colors.line : context.colors.track,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          fmtWeekday(d, lang).substring(0, 3),
                          maxLines: 1,
                          style: context.text.labelMedium?.copyWith(color: context.colors.muted),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The whole amount of one day. Starts today unless given a [day].
class WaterForm extends StatefulWidget {
  const WaterForm({super.key, this.day});

  final Day? day;

  @override
  State<WaterForm> createState() => _WaterFormState();
}

class _WaterFormState extends State<WaterForm> {
  final _amount = TextEditingController();
  Day? _day;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_day == null) _show(widget.day ?? _latest(context.today));
  }

  void _show(Day day) {
    _day = day;
    final ml = context.data.water[day];
    _amount.text = ml == null ? '' : _litres(ml, context.lang);
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final store = context.store;
    final day = _day!;
    return FormBody(
      title: l.water,
      onSave: () {
        final ml = ((parseDecimal(_amount.text) ?? 0) * 1000).round();
        if (ml <= 0 || ml > maxWaterMl) return l.waterError;
        store.setWater(day, ml);
        return null;
      },
      onDelete: context.data.water[day] == null ? null : () => store.setWater(day, 0),
      children: [
        TextInput(_amount, label: l.waterLitres, decimal: true),
        DayField(
          label: l.day,
          value: day,
          last: _latest(context.today),
          onChanged: (d) => setState(() => _show(d)),
        ),
      ],
    );
  }
}
