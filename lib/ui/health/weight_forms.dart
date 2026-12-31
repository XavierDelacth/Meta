import 'package:material_ui/material_ui.dart';

import '../../data/photo_store.dart';
import '../../domain/day.dart';
import '../../domain/models.dart';
import '../common/format.dart';
import '../common/forms.dart';
import '../common/scope.dart';

class StartWeightForm extends StatefulWidget {
  const StartWeightForm({super.key});

  @override
  State<StartWeightForm> createState() => _StartWeightFormState();
}

class _StartWeightFormState extends State<StartWeightForm> {
  final _kg = TextEditingController();
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final kg = context.data.startKg;
    if (!_ready && kg != null) _kg.text = fmtNumber(kg, context.lang, digits: 3);
    _ready = true;
  }

  @override
  void dispose() {
    _kg.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FormBody(
        title: context.l.startWeight,
        onSave: () {
          final kg = parseDecimal(_kg.text);
          if (kg == null || kg <= 0 || kg >= 500) return context.l.kgError;
          context.store.setStartKg(kg);
          return null;
        },
        children: [TextInput(_kg, label: context.l.weightKg, decimal: true)],
      );
}

/// With [month], records that month's closing weight.
class WeighInForm extends StatefulWidget {
  const WeighInForm({super.key, this.weighIn, this.month});

  final WeighIn? weighIn;
  final int? month;

  @override
  State<WeighInForm> createState() => _WeighInFormState();
}

class _WeighInFormState extends State<WeighInForm> {
  final _kg = TextEditingController();
  late final _reason = TextEditingController(text: widget.weighIn?.reason);
  late Day? _day =
      widget.weighIn?.day ?? (widget.month == null ? null : Day.lastOfMonth(2027, widget.month!));
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_ready && widget.weighIn != null) _kg.text = fmtNumber(widget.weighIn!.kg, context.lang, digits: 3);
    _ready = true;
  }

  @override
  void dispose() {
    _kg.dispose();
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final store = context.store;
    final day = _day ?? context.today;
    final old = widget.weighIn;
    return FormBody(
      title: widget.month == null ? l.addWeighIn : l.reqMonthWeight(fmtMonth(widget.month!, context.lang)),
      onSave: () {
        final kg = parseDecimal(_kg.text);
        if (kg == null || kg <= 0 || kg >= 500) return l.kgError;
        final reason = _reason.text.trim();
        store.saveWeighIn(
          WeighIn(id: old?.id ?? newId(), day: day, kg: kg, reason: reason.isEmpty ? null : reason),
        );
        return null;
      },
      onDelete: old == null ? null : () => store.deleteWeighIn(old.id),
      children: [
        TextInput(_kg, label: l.weightKg, decimal: true),
        DayField(
          label: l.day,
          value: day,
          last: context.today,
          onChanged: (d) => setState(() => _day = d),
        ),
        TextInput(_reason, label: l.optional(l.weightReason), lines: 2),
      ],
    );
  }
}
