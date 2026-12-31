import 'package:material_ui/material_ui.dart';

import '../../domain/models.dart';
import '../common/format.dart';
import '../common/labels.dart';
import '../common/scope.dart';
import '../common/themes.dart';
import '../common/widgets.dart';

class WeightsPage extends StatefulWidget {
  const WeightsPage({super.key});

  @override
  State<WeightsPage> createState() => _WeightsPageState();
}

class _WeightsPageState extends State<WeightsPage> {
  final _fields = <String, TextEditingController>{};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final g in context.data.goals) {
      _fields.putIfAbsent(
        g.id,
        () => TextEditingController(text: fmtNumber(g.weight / 100, context.lang, digits: 2)),
      );
    }
  }

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  /// Null when any field is not a number from 0 to 100.
  Map<String, int>? get _weights {
    final out = <String, int>{};
    for (final e in _fields.entries) {
      final v = parseDecimal(e.value.text);
      if (v == null || v > 100) return null;
      out[e.key] = (v * 100).round();
    }
    return out;
  }

  void _save(Map<String, int> w) {
    if (!context.ensureOpen()) return;
    context.store.setWeights(w);
    context.snack(context.l.saved);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final w = _weights;
    final gap = w == null ? null : AppData.totalWeight - w.values.fold(0, (a, b) => a + b);
    final ok = gap == 0;
    String amount() => fmtPercent(gap!.abs() / 100, context.lang, digits: 2);
    return Scaffold(
      appBar: AppBar(title: Text(l.weights)),
      bottomNavigationBar: Material(
        color: context.colors.surface,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      gap == null
                          ? l.weightError
                          : ok
                              ? l.weightsOk
                              : (gap > 0 ? l.weightsMissing(amount()) : l.weightsOver(amount())),
                      style: context.text.titleLarge?.copyWith(color: ok ? context.colors.done : null),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton(onPressed: ok ? () => _save(w!) : null, child: Text(l.save)),
              ],
            ),
          ),
        ),
      ),
      body: PageBody(
        children: [
          Text(l.weightsHelp, style: context.text.bodyMedium),
          for (final a in Area.values) ...[
            SectionTitle(areaName(l, a)),
            Panel(
              children: [
                for (final g in context.data.goals.where((g) => g.area == a))
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Row(
                      children: [
                        Expanded(child: Text(context.goalName(g), style: context.text.titleSmall)),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: 92,
                          child: TextField(
                            key: ValueKey('weight-${g.id}'),
                            controller: _fields[g.id],
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            textAlign: TextAlign.end,
                            decoration: const InputDecoration(suffixText: '%', isDense: true),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
