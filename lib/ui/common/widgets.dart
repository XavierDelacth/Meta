import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'scope.dart';
import 'themes.dart';

/// Scrolling page content at a comfortable reading width.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children, this.storageKey});

  final List<Widget> children;
  final String? storageKey;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        key: storageKey == null ? null : PageStorageKey(storageKey!),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
          ),
        ),
      );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 26, bottom: 10, left: 2),
        child: Row(
          children: [
            Expanded(child: Semantics(header: true, child: Text(title, style: context.text.titleLarge))),
            ?trailing,
          ],
        ),
      );
}

/// Rows that belong together, split by hairlines.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.children, this.padding = EdgeInsets.zero});

  final List<Widget> children;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Material(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, c) in children.indexed) ...[
                if (i > 0) const Divider(indent: 16, endIndent: 16),
                c,
              ],
            ],
          ),
        ),
      );
}

class PanelRow extends StatelessWidget {
  const PanelRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.below,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Widget? below;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            child: Row(
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: 14)],
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: context.text.titleMedium),
                      if (subtitle != null) Text(subtitle!, style: context.text.bodySmall),
                      ?below,
                    ],
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: 12), trailing!],
                if (trailing == null && onTap != null)
                  Icon(Icons.chevron_right, color: context.colors.muted),
              ],
            ),
          ),
        ),
      );
}

/// Progress as one running lane; the tick is where the pace should be.
class LaneBar extends StatelessWidget {
  const LaneBar(this.value, {super.key, this.expected, this.height = 8});

  final double value;
  final double? expected;
  final double height;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: SizedBox(
          height: height + 6,
          child: CustomPaint(
            size: Size.infinite,
            painter: _LanePainter(value.clamp(0, 1), expected, height, context.colors),
          ),
        ),
      );
}

class _LanePainter extends CustomPainter {
  _LanePainter(this.value, this.expected, this.height, this.c);

  final double value;
  final double? expected;
  final double height;
  final Palette c;

  @override
  void paint(Canvas canvas, Size s) {
    final top = (s.height - height) / 2;
    final r = Radius.circular(height / 2);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0, top, s.width, height), r), Paint()..color = c.lane);
    if (value > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(0, top, math.max(height, s.width * value), height), r),
        Paint()..color = value >= 1 ? c.done : c.track,
      );
    }
    final e = expected;
    if (e != null && e > 0 && value < 1) {
      final x = (s.width * e).clamp(2.0, s.width - 2);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, s.height / 2), width: 4, height: s.height), const Radius.circular(2)),
        Paint()..color = c.accent,
      );
    }
  }

  @override
  bool shouldRepaint(_LanePainter o) =>
      o.value != value || o.expected != expected || o.c != c;
}

/// Day and month, set like a race bib.
class DateBadge extends StatelessWidget {
  const DateBadge({super.key, required this.day, required this.month});

  final String day;
  final String month;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.15,
        child: SizedBox(
          width: 42,
          child: Column(
            children: [
              Text(day, style: context.text.headlineSmall?.copyWith(height: 1)),
              Text(month, style: context.text.labelMedium?.copyWith(color: context.colors.muted, height: 1.1)),
            ],
          ),
        ),
      );
}

class EmptyNote extends StatelessWidget {
  const EmptyNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        child: Text(text, style: context.text.bodyMedium?.copyWith(color: context.colors.muted)),
      );
}

Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(c.l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(action)),
        ],
      ),
    ) ??
    false;
