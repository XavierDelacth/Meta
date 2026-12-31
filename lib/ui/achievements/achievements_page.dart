import 'package:material_ui/material_ui.dart';

import '../../data/photo_store.dart';
import '../../domain/day.dart';
import '../../domain/models.dart';
import '../common/format.dart';
import '../common/forms.dart';
import '../common/scope.dart';
import '../common/themes.dart';
import '../common/widgets.dart';

class AchievementsPage extends StatelessWidget {
  const AchievementsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final all = [...context.data.achievements]..sort((a, b) => b.day.compareTo(a.day));
    return Scaffold(
      appBar: AppBar(title: Text(l.achievements)),
      body: PageBody(
        children: [
          Text(l.achievementsIntro, style: context.text.bodyMedium),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: () => openForm(context, const AchievementForm()),
            icon: const Icon(Icons.add),
            label: Text(l.addAchievement),
          ),
          const SizedBox(height: 20),
          if (all.isEmpty) Panel(children: [EmptyNote(l.noAchievements)]),
          for (final a in all) ...[_AchievementCard(a), const SizedBox(height: 16)],
        ],
      ),
    );
  }
}

class _AchievementCard extends StatelessWidget {
  const _AchievementCard(this.a);

  final Achievement a;

  @override
  Widget build(BuildContext context) => Panel(
        children: [
          InkWell(
            onTap: () => openForm(context, AchievementForm(achievement: a), saved: true),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PhotoView(a.photo, height: 210, radius: 0),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(a.name, style: context.text.titleLarge),
                      const SizedBox(height: 2),
                      Text(
                        [fmtDay(a.day, context.lang), if (a.place.isNotEmpty) a.place].join(', '),
                        style: context.text.bodySmall,
                      ),
                      if (a.description.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(a.description, style: context.text.bodyMedium),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      );
}

class AchievementForm extends StatefulWidget {
  const AchievementForm({super.key, this.achievement, this.photo});

  final Achievement? achievement;
  final String? photo;

  @override
  State<AchievementForm> createState() => _AchievementFormState();
}

class _AchievementFormState extends State<AchievementForm> {
  late final _name = TextEditingController(text: widget.achievement?.name);
  late final _place = TextEditingController(text: widget.achievement?.place);
  late final _description = TextEditingController(text: widget.achievement?.description);
  late Day? _day = widget.achievement?.day;
  late String? _photo = widget.photo ?? widget.achievement?.photo;

  @override
  void dispose() {
    _name.dispose();
    _place.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final store = context.store;
    final old = widget.achievement;
    final day = _day ?? context.today;
    return FormBody(
      title: old == null ? l.addAchievement : l.edit,
      onSave: () {
        final name = _name.text.trim();
        final photo = _photo;
        if (name.isEmpty) return l.achievementNameError;
        if (photo == null) return l.achievementPhotoError;
        store.saveAchievement(Achievement(
          id: old?.id ?? newId(),
          name: name,
          day: day,
          photo: photo,
          place: _place.text.trim(),
          description: _description.text.trim(),
        ));
        return null;
      },
      onDelete: old == null ? null : () => store.deleteAchievement(old.id),
      children: [
        TextInput(_name, label: l.achievementName),
        PhotoField(
          photo: _photo,
          label: l.photo,
          target: 'achievement:${old?.id ?? ''}',
          onChanged: (p) => setState(() => _photo = p),
        ),
        DayField(
          label: l.day,
          value: day,
          last: context.today,
          onChanged: (d) => setState(() => _day = d),
        ),
        TextInput(_place, label: l.optional(l.place)),
        TextInput(_description, label: l.optional(l.achievementDescription), lines: 4),
      ],
    );
  }
}
