import 'package:material_ui/material_ui.dart';

import '../common/format.dart';
import '../common/forms.dart';
import '../common/scope.dart';
import '../common/themes.dart';
import '../common/widgets.dart';
import '../goals/goal_page.dart';

/// Events, films, São Silvestre and the gift: done once there is a photo.
class EventPage extends StatefulWidget {
  const EventPage(this.id, {super.key, this.photo});

  final String id;
  final String? photo;

  @override
  State<EventPage> createState() => _EventPageState();
}

class _EventPageState extends State<EventPage> {
  late String? _photo = widget.photo;

  Future<void> _reopen() async {
    final l = context.l;
    if (!context.ensureOpen()) return;
    if (await confirm(context, title: l.reopenTitle, body: l.reopenBody, action: l.reopen) && mounted) {
      setState(() => _photo = null);
      context.store.reopen(widget.id);
    }
  }

  void _finish() {
    if (!context.ensureOpen()) return;
    context.store.complete(widget.id, context.today, _photo!);
    context.snack(context.l.saved);
  }

  Future<void> _changeImage() async {
    if (!context.ensureOpen()) return;
    final store = context.store;
    final failed = context.l.photoFailed;
    try {
      final file = await context.photoSource.gallery();
      if (file == null) return;
      final name = await store.photos.add(file);
      store.updateGoal(store.data.goal(widget.id).copyWith(customImage: name));
    } catch (_) {
      if (mounted) context.snack(failed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final g = context.data.goal(widget.id);
    final done = context.data.completions[widget.id];
    return GoalPage(
      id: widget.id,
      top: g.image == null ? null : _Cover(widget.id),
      children: [
        if (g.due != null)
          Row(
            children: [
              Icon(Icons.event_outlined, color: context.colors.track),
              const SizedBox(width: 10),
              Expanded(child: Text(l.eventDay(fmtDay(g.due!, context.lang)), style: context.text.titleMedium)),
            ],
          ),
        const SizedBox(height: 16),
        if (done != null) ...[
          Row(
            children: [
              Icon(Icons.check_circle, color: context.colors.done),
              const SizedBox(width: 10),
              Expanded(child: Text(l.doneOn(fmtDay(done.day, context.lang)), style: context.text.titleLarge)),
            ],
          ),
          const SizedBox(height: 14),
          PhotoView(done.photo, height: 260),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: _reopen, child: Text(l.reopen)),
        ] else ...[
          PhotoField(
            photo: _photo,
            target: 'goal:${widget.id}',
            onChanged: (p) => setState(() => _photo = p),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _photo == null ? null : _finish, child: Text(l.finish)),
          if (_photo == null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(l.finishNeedsPhoto, textAlign: TextAlign.center, style: context.text.bodySmall),
            ),
        ],
        if (g.image != null) ...[
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: _changeImage,
            icon: const Icon(Icons.image_outlined),
            label: Text(l.changeImage),
          ),
        ],
      ],
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover(this.id);

  final String id;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: CoverImage(id, height: 240),
      );
}

/// The goal's own picture, or the one chosen to replace it.
class CoverImage extends StatelessWidget {
  const CoverImage(this.id, {super.key, required this.height, this.width});

  final String id;
  final double height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final g = context.data.goal(id);
    if (g.customImage != null) return PhotoView(g.customImage!, height: height, width: width);
    return ClipRRect(
      borderRadius: BorderRadius.circular(width == null ? 14 : 8),
      child: Container(
        color: const Color(0xFF060B14),
        height: height,
        width: width,
        child: Image.asset(
          g.image!,
          // A wide title on black: filling the space would cut its letters.
          fit: width == null && id == 'avengers' ? BoxFit.contain : BoxFit.cover,
          semanticLabel: context.goalName(g),
        ),
      ),
    );
  }
}
