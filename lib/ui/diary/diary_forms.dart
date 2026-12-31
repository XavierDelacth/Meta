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
  late final _exercises = {...?widget.entry?.exercises};

  /// Chosen cardio time; [_custom] means it is typed.
  late int? _time = switch (widget.entry?.minutes) {
    final int m when !_times.contains(m) => _custom,
    final m => m,
  };
  static const _times = [10, 20, 30, 40, 45, 60];
  static const _custom = -1;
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
        final typed = int.tryParse(_minutes.text);
        final timed = t == DiaryType.gym && _cardio;
        if (timed && _time == _custom && (typed ?? 0) <= 0) return l.cardioError;
        store.saveDiary(DiaryEntry(
          id: widget.entry?.id ?? newId(),
          day: day,
          type: t,
          text: _text.text.trim(),
          cardio: t == DiaryType.gym ? _cardio : null,
          exercises: [for (final x in exerciseKeys) if (_exercises.contains(x)) x],
          minutes: t == DiaryType.english || (timed && _time == _custom)
              ? typed
              : (timed ? _time : null),
          clothingType: t == DiaryType.clothing ? _clothing : null,
          rating: t == DiaryType.clothing ? _rating : null,
          photo: _photo,
        ));
        return null;
      },
      onDelete: widget.entry == null ? null : () => store.deleteDiary(widget.entry!.id),
      children: [
        if (t == DiaryType.gym) ...[
          MultiChoiceField(
            label: l.exercises,
            options: exerciseNames(l),
            values: _exercises,
            onToggle: (x) => setState(() => _exercises.remove(x) || _exercises.add(x)),
          ),
          ChoiceField<bool>(
            label: l.didCardio,
            options: {true: l.yes, false: l.no},
            value: _cardio,
            onChanged: (v) => setState(() => _cardio = v),
          ),
          if (_cardio)
            ChoiceField<int>(
              label: l.cardioTime,
              options: {for (final m in _times) m: duration(l, m), _custom: l.customTime},
              value: _time,
              onChanged: (v) => setState(() => _time = v),
            ),
          if (_cardio && _time == _custom) TextInput(_minutes, label: l.minutes, integer: true),
        ],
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
