import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../common/format.dart';
import '../common/scope.dart';
import '../common/themes.dart';

/// The year as one lap of a running track, seen from above. The painted part
/// is what was achieved; the marker is where the pace should be today.
class TrackView extends StatelessWidget {
  const TrackView({super.key, required this.earned, required this.expected});

  final double earned;
  final double expected;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final l = context.l;
    final still = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: l.trackSemantics(fmtPercent(earned, lang), fmtPercent(expected, lang)),
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: 1.42,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: earned / 100),
          duration: still ? Duration.zero : const Duration(milliseconds: 900),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) => CustomPaint(
            painter: _TrackPainter(value, expected / 100, context.colors),
            child: child,
          ),
          child: Center(
            child: FractionallySizedBox(
              widthFactor: .56,
              heightFactor: .5,
              child: FittedBox(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(fmtPercent(earned, lang), style: context.text.displayLarge),
                    Text(l.trackEarned, style: context.text.titleSmall?.copyWith(color: context.colors.muted)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TrackPainter extends CustomPainter {
  _TrackPainter(this.earned, this.expected, this.c);

  final double earned;
  final double expected;
  final Palette c;

  /// One lap, anticlockwise from the finish line at the bottom, as on a real
  /// track.
  Path _lap(Rect r) {
    final radius = r.height / 2;
    final right = Rect.fromCircle(center: Offset(r.right - radius, r.center.dy), radius: radius);
    final left = Rect.fromCircle(center: Offset(r.left + radius, r.center.dy), radius: radius);
    return Path()
      ..moveTo(r.center.dx, r.bottom)
      ..lineTo(r.right - radius, r.bottom)
      ..arcTo(right, math.pi / 2, -math.pi, false)
      ..lineTo(r.left + radius, r.top)
      ..arcTo(left, -math.pi / 2, -math.pi, false)
      ..lineTo(r.center.dx, r.bottom);
  }

  @override
  void paint(Canvas canvas, Size s) {
    final band = s.height * .17;
    final middle = Rect.fromLTWH(0, 0, s.width, s.height).deflate(band / 2 + 6);
    final lap = _lap(middle);
    final metric = lap.computeMetrics().first;
    Paint stroke(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color;

    canvas.drawPath(lap, stroke(c.lane, band));
    if (earned > 0) {
      canvas.drawPath(metric.extractPath(0, metric.length * earned.clamp(0, 1)), stroke(c.track, band));
    }
    for (final k in [-1, 1]) {
      canvas.drawPath(_lap(middle.inflate(k * band / 6)), stroke(c.surface.withValues(alpha: .75), 1.5));
    }

    // Finish line: two rows of squares across the band.
    final square = band / 6;
    for (var row = 0; row < 6; row++) {
      for (var col = 0; col < 2; col++) {
        canvas.drawRect(
          Rect.fromLTWH(s.width / 2 + (col - 1) * square, middle.bottom - band / 2 + row * square, square, square),
          Paint()..color = (row + col).isEven ? c.ink : c.surface,
        );
      }
    }

    if (expected > 0) {
      final at = metric.getTangentForOffset(metric.length * expected.clamp(0, 1))!;
      final across = Offset(-at.vector.dy, at.vector.dx);
      final a = at.position + across * (band / 2 + 5), b = at.position - across * (band / 2 + 5);
      canvas.drawLine(a, b, stroke(c.ink, 9)..strokeCap = StrokeCap.round);
      canvas.drawLine(a, b, stroke(c.pace, 5)..strokeCap = StrokeCap.round);
    }
  }

  @override
  bool shouldRepaint(_TrackPainter o) => o.earned != earned || o.expected != expected || o.c != c;
}
