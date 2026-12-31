import 'package:material_ui/material_ui.dart';

import '../../data/photo_store.dart';
import '../../domain/day.dart';
import '../../domain/models.dart';
import '../common/forms.dart';
import '../common/labels.dart';
import '../common/scope.dart';

class DiaryForm extends StatefulWidget {
  const DiaryForm(this.type, {super.key, this.entry, this.photo});

  final DiaryType type;
  final DiaryEntry? entry;
  final String? photo;

  @override
  State<DiaryForm> createState() => _DiaryFormState();
}

class _DiaryFormState extends State<DiaryForm> {
  late final _text = TextEditingController(text: widget.entry?.text);
  late final _minutes = TextEditingController(text: widget.entry?.minutes?.toString());
  late Day? _day = widget.entry?.day;
  late bool _cardio = widget.entry?.cardio ?? false;
  late String _clothing = widget.entry?.clothingType ?? 'shirt';
  late int _rating = widget.entry?.rating ?? 5;
  late String? _photo = widget.photo ?? widget.entry?.photo;

  @override
  void dispose() {
    _text.dispose();
    _minutes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = widget.type;
    final store = context.store;
    final day = _day ?? context.today;
    return FormBody(
      title: diaryName(l, t),
      onSave: () {
        store.saveDiary(DiaryEntry(
          id: widget.entry?.id ?? newId(),
          day: day,
          type: t,
          text: _text.text.trim(),
          cardio: t == DiaryType.gym ? _cardio : null,
          minutes: t == DiaryType.english ? int.tryParse(_minutes.text) : null,
          clothingType: t == DiaryType.clothing ? _clothing : null,
          rating: t == DiaryType.clothing ? _rating : null,
          photo: _photo,
        ));
        return null;
      },
      onDelete: widget.entry == null ? null : () => store.deleteDiary(widget.entry!.id),
      children: [
        if (t == DiaryType.gym)
          ChoiceField<bool>(
            label: l.didCardio,
            options: {true: l.yes, false: l.no},
            value: _cardio,
            onChanged: (v) => setState(() => _cardio = v),
          ),
        TextInput(_text, label: diaryHint(l, t), lines: 3),
        if (t == DiaryType.clothing) ...[
          ChoiceField(
            label: l.clothingType,
            options: clothingNames(l),
            value: _clothing,
            onChanged: (v) => setState(() => _clothing = v),
          ),
          ScoreField(label: l.quality, value: _rating, onChanged: (v) => setState(() => _rating = v!)),
        ],
        if (t == DiaryType.english) TextInput(_minutes, label: l.optional(l.minutes), integer: true),
        DayField(
          label: l.day,
          value: day,
          last: context.today,
          onChanged: (d) => setState(() => _day = d),
        ),
        PhotoField(
          photo: _photo,
          label: l.optional(l.photo),
          target: 'diary:${t.name}',
          onChanged: (p) => setState(() => _photo = p),
        ),
      ],
    );
  }
}
