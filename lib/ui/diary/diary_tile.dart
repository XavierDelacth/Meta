import 'package:material_ui/material_ui.dart';

import '../../domain/models.dart';
import '../common/format.dart';
import '../common/forms.dart';
import '../common/labels.dart';
import '../common/scope.dart';
import '../common/themes.dart';
import '../common/widgets.dart';
import 'diary_forms.dart';

class DiaryTile extends StatelessWidget {
  const DiaryTile(this.entry, {super.key});

  final DiaryEntry entry;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final e = entry;
    final kind = diaryName(l, e.type);
    final details = [
      fmtDay(e.day, context.lang),
      if (e.text.isNotEmpty) kind,
      if (e.clothingType != null) ?clothingNames(l)[e.clothingType],
      if (e.rating != null) l.outOfTen('${e.rating}'),
      if (e.minutes != null) l.minutesValue('${e.minutes}'),
      if (e.type == DiaryType.gym) (e.cardio ?? false) ? l.gymWithCardio : l.gymNoCardio,
    ];
    return PanelRow(
      title: e.text.isEmpty ? kind : e.text,
      subtitle: details.join(', '),
      leading: Icon(diaryIcon(e.type), color: context.colors.track),
      trailing: e.photo == null ? null : PhotoView(e.photo!, height: 48, width: 48, radius: 10),
      onTap: () => openForm(context, DiaryForm(e.type, entry: e), saved: true),
    );
  }
}
