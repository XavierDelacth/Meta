import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../domain/day.dart';
import '../../domain/insights.dart';
import '../../domain/models.dart';
import '../../domain/pace.dart';
import '../common/format.dart';
import '../common/labels.dart';
import '../common/scope.dart';
import '../common/themes.dart';

class ChartLegend extends StatelessWidget {
  const ChartLegend(this.items, {super.key});

  final List<(Color, String, bool)> items;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 18,
        runSpacing: 6,
        children: [
          for (final (color, label, dashed) in items)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (dashed) ...[
                  for (var i = 0; i < 2; i++)
                    Container(width: 7, height: 3, margin: const EdgeInsets.only(right: 3), color: color),
                ] else
                  Container(
                    width: 14,
                    height: 8,
                    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
                  ),
                const SizedBox(width: 7),
                Text(label, style: context.text.labelMedium),
              ],
            ),
        ],
      );
}

/// Weight against the plan. Tap or drag to read a weigh-in.
class WeightChart extends StatefulWidget {
  const WeightChart(this.data, {super.key});

  final AppData data;

  @override
  State<WeightChart> createState() => _WeightChartState();
}

class _WeightChartState extends State<WeightChart> {
  int? _picked;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final lang = context.lang;
    final start = widget.data.startKg!;
    final points = [...widget.data.weighIns.where((w) => w.day.year == 2027)]
      ..sort((a, b) => a.day.compareTo(b.day));
    final i = _picked != null && _picked! < points.length ? _picked! : points.length - 1;
    return LayoutBuilder(
      builder: (context, box) {
        final size = Size(box.maxWidth, 210);
        final plot = Rect.fromLTRB(36, 10, size.width - 10, size.height - 24);
        double x(Day d) => plot.left + plot.width * d.differenceInDays(const Day(2027, 1, 1)) / 364;
        void pick(Offset p) {
          if (points.isEmpty) return;
          var best = 0;
          for (var k = 1; k < points.length; k++) {
            if ((x(points[k].day) - p.dx).abs() < (x(points[best].day) - p.dx).abs()) best = k;
          }
          setState(() => _picked = best);
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (points.isNotEmpty)
              Text(
                '${l.kg(fmtNumber(points[i].kg, lang))}, ${fmtDay(points[i].day, lang)}',
                style: context.text.headlineSmall,
              ),
            const SizedBox(height: 6),
            GestureDetector(
              onTapDown: (e) => pick(e.localPosition),
              onHorizontalDragUpdate: (e) => pick(e.localPosition),
              child: Semantics(
                label: l.chartWeight,
                child: CustomPaint(
                  size: size,
                  painter: _WeightPainter(
                    points: points,
                    startKg: start,
                    picked: points.isEmpty ? null : i,
                    plot: plot,
                    x: x,
                    c: context.colors,
                    label: context.text.labelSmall!.copyWith(color: context.colors.muted),
                    lang: lang,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            ChartLegend([
              (context.colors.track, l.realLine, false),
              (context.colors.muted, l.planLine, true),
            ]),
          ],
        );
      },
    );
  }
}

void _write(Canvas canvas, String text, TextStyle style, Offset at, {bool right = false, bool center = false}) {
  final t = TextPainter(text: TextSpan(text: text, style: style), textDirection: TextDirection.ltr)..layout();
  t.paint(canvas, at - Offset(right ? t.width : (center ? t.width / 2 : 0), t.height / 2));
}

class _WeightPainter extends CustomPainter {
  _WeightPainter({
    required this.points,
    required this.startKg,
    required this.picked,
    required this.plot,
    required this.x,
    required this.c,
    required this.label,
    required this.lang,
  });

  final List<WeighIn> points;
  final double startKg;
  final int? picked;
  final Rect plot;
  final double Function(Day) x;
  final Palette c;
  final TextStyle label;
  final String lang;

  @override
  void paint(Canvas canvas, Size size) {
    final values = [startKg, startKg - 40, for (final p in points) p.kg];
    final low = (values.reduce(math.min) / 10).floor() * 10.0;
    final high = (values.reduce(math.max) / 10).ceil() * 10.0;
    double y(double kg) => plot.bottom - plot.height * (kg - low) / math.max(1, high - low);

    final step = high - low > 60 ? 20.0 : 10.0;
    for (var kg = low; kg <= high; kg += step) {
      canvas.drawLine(Offset(plot.left, y(kg)), Offset(plot.right, y(kg)), Paint()..color = c.line);
      _write(canvas, kg.round().toString(), label, Offset(plot.left - 8, y(kg)), right: true);
    }
    for (final m in [1, 4, 7, 10]) {
      _write(canvas, fmtMonthShort(m, lang), label, Offset(x(Day(2027, m, 1)), plot.bottom + 14), center: m > 1);
    }

    final plan = Paint()
      ..color = c.muted
      ..strokeWidth = 2;
    for (var d = 0; d < 364; d += 12) {
      final a = const Day(2027, 1, 1).addDays(d), b = a.addDays(6);
      canvas.drawLine(Offset(x(a), y(startKg - plannedLoss(a))), Offset(x(b), y(startKg - plannedLoss(b))), plan);
    }

    final line = Path()..moveTo(x(const Day(2027, 1, 1)), y(startKg));
    for (final p in points) {
      line.lineTo(x(p.day), y(p.kg));
    }
    canvas.drawPath(
      line,
      Paint()
        ..color = c.track
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 2.5,
    );
    for (final (i, p) in points.indexed) {
      final o = Offset(x(p.day), y(p.kg));
      canvas.drawCircle(o, i == picked ? 8 : 6, Paint()..color = c.surface);
      canvas.drawCircle(o, i == picked ? 6 : 4, Paint()..color = c.track);
    }
  }

  @override
  bool shouldRepaint(_WeightPainter o) => true;
}

/// Days of gym and of cardio in each month.
class GymChart extends StatelessWidget {
  const GymChart(this.data, {super.key});

  final AppData data;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final lang = context.lang;
    final months = [for (var m = 1; m <= 12; m++) gymTotals(data, m)];
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: [
            for (final (i, t) in months.indexed)
              if (t.gym > 0) '${fmtMonth(i + 1, lang)}: ${l.gymDaysMonth('${t.cardio}', '${t.gym}')}',
          ].join(' '),
          child: CustomPaint(
            size: const Size(double.infinity, 170),
            painter: _MonthBars(
              [for (final t in months) [(t.gym, colors.track), (t.cardio, colors.accent)]],
              10,
              colors,
              context.text.labelSmall!,
              lang,
            ),
          ),
        ),
        const SizedBox(height: 8),
        ChartLegend([
          (context.colors.track, l.gymLegend, false),
          (context.colors.accent, l.cardioLegend, false),
        ]),
      ],
    );
  }
}

/// Minutes of cardio in each month.
class CardioChart extends StatelessWidget {
  const CardioChart(this.data, {super.key});

  final AppData data;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final lang = context.lang;
    final months = [for (var m = 1; m <= 12; m++) cardioMinutes(data, m)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.inYear(duration(l, months.fold(0, (a, b) => a + b))), style: context.text.titleLarge),
        const SizedBox(height: 6),
        Semantics(
          label: [
            for (final (i, m) in months.indexed)
              if (m > 0) '${fmtMonth(i + 1, lang)}: ${duration(l, m)}.',
          ].join(' '),
          child: CustomPaint(
            size: const Size(double.infinity, 170),
            painter: _MonthBars(
              [for (final m in months) [(m, context.colors.accent)]],
              60,
              context.colors,
              context.text.labelSmall!,
              lang,
            ),
          ),
        ),
        const SizedBox(height: 8),
        ChartLegend([(context.colors.accent, l.minutes, false)]),
      ],
    );
  }
}

/// How many days each exercise was done, as ranked bars.
class ExerciseChart extends StatelessWidget {
  const ExerciseChart(this.ranked, {super.key});

  final List<(String, int)> ranked;

  @override
  Widget build(BuildContext context) {
    final names = exerciseNames(context.l);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, (key, days)) in ranked.indexed) ...[
          if (i > 0) const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: Text(names[key]!, style: context.text.titleSmall)),
              Text(context.l.daysCount(days), style: context.text.titleSmall),
            ],
          ),
          const SizedBox(height: 4),
          FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: days / ranked.first.$2,
            child: Container(
              height: 12,
              decoration: BoxDecoration(
                color: context.colors.track,
                borderRadius: const BorderRadius.horizontal(right: Radius.circular(4)),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Twelve months with one bar per series. [least] keeps small values small.
class _MonthBars extends CustomPainter {
  _MonthBars(this.months, this.least, this.c, this.style, this.lang);

  final List<List<(int, Color)>> months;
  final int least;
  final Palette c;
  final TextStyle style;
  final String lang;

  @override
  void paint(Canvas canvas, Size s) {
    const top = 18.0, bottom = 20.0, gap = 2.0;
    final base = s.height - bottom;
    final slot = s.width / 12;
    final most = [least, for (final m in months) for (final b in m) b.$1].reduce(math.max);
    canvas.drawLine(Offset(0, base), Offset(s.width, base), Paint()..color = c.line);
    for (final (i, bars) in months.indexed) {
      final mid = slot * (i + .5);
      final width = bars.length == 1 ? math.min(16.0, slot - 8) : math.min(10.0, (slot - 6) / bars.length);
      var x = mid - (width * bars.length + gap * (bars.length - 1)) / 2;
      for (final (value, color) in bars) {
        if (value > 0) {
          final h = (base - top) * value / most;
          canvas.drawRRect(
            RRect.fromRectAndCorners(
              Rect.fromLTWH(x, base - h, width, h),
              topLeft: const Radius.circular(4),
              topRight: const Radius.circular(4),
            ),
            Paint()..color = color,
          );
          _write(canvas, '$value', style.copyWith(color: c.ink, fontSize: 11), Offset(x + width / 2, base - h - 8),
              center: true);
        }
        x += width + gap;
      }
      _write(canvas, fmtMonthShort(i + 1, lang).substring(0, 1).toUpperCase(), style.copyWith(color: c.muted),
          Offset(mid, base + 11), center: true);
    }
  }

  @override
  bool shouldRepaint(_MonthBars o) => true;
}
