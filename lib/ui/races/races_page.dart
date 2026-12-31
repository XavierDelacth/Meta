import 'package:material_ui/material_ui.dart';

import '../../data/photo_store.dart';
import '../../domain/day.dart';
import '../../domain/models.dart';
import '../../domain/progress.dart';
import '../common/format.dart';
import '../common/forms.dart';
import '../common/scope.dart';
import '../common/themes.dart';
import '../common/widgets.dart';
import '../goals/goal_page.dart';

const tchacoUrl = 'https://www.tchacosport.ao/eventos';

class RacesPage extends StatelessWidget {
  const RacesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final races = [...context.data.races]..sort((a, b) => b.day.compareTo(a.day));
    return GoalPage(
      id: 'monthly_race',
      children: [
        FilledButton.icon(
          onPressed: () => openForm(context, const RaceForm()),
          icon: const Icon(Icons.add),
          label: Text(l.addRace),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => context.openLink(tchacoUrl),
          icon: const Icon(Icons.open_in_new, size: 20),
          label: Text(l.tchacoCalendar),
        ),
        const SizedBox(height: 20),
        Panel(
          children: [
            if (races.isEmpty) EmptyNote(l.noRaces),
            for (final r in races) RaceTile(r),
          ],
        ),
      ],
    );
  }
}

class RaceTile extends StatelessWidget {
  const RaceTile(this.race, {super.key});

  final Race race;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final lang = context.lang;
    final r = race;
    final counts = raceCounts(r);
    final state = counts
        ? l.raceCounts(fmtMonth(r.day.month, lang))
        : r.km < minRaceKm
            ? l.raceShort
            : l.raceNoPhoto;
    return PanelRow(
      title: r.name,
      subtitle: [
        fmtDay(r.day, lang),
        l.kmValue(fmtNumber(r.km, lang, digits: 2)),
        if (r.place.isNotEmpty) r.place,
      ].join(', '),
      leading: Icon(Icons.directions_run, color: context.colors.track),
      trailing: r.photo == null ? null : PhotoView(r.photo!, height: 48, width: 48, radius: 10),
      below: r.day.isAfter(context.today)
          ? null
          : Text(
              state,
              style: context.text.bodySmall?.copyWith(
                color: counts ? context.colors.done : null,
                fontWeight: counts ? FontWeight.w600 : null,
              ),
            ),
      onTap: () => openForm(context, RaceForm(race: r), saved: true),
    );
  }
}

class RaceForm extends StatefulWidget {
  const RaceForm({super.key, this.race, this.photo});

  final Race? race;
  final String? photo;

  @override
  State<RaceForm> createState() => _RaceFormState();
}

class _RaceFormState extends State<RaceForm> {
  late final _name = TextEditingController(text: widget.race?.name);
  late final _place = TextEditingController(text: widget.race?.place);
  final _km = TextEditingController();
  late Day? _day = widget.race?.day;
  late String? _photo = widget.photo ?? widget.race?.photo;
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_ready) _km.text = fmtNumber(widget.race?.km ?? 5, context.lang, digits: 3);
    _ready = true;
  }

  @override
  void dispose() {
    _name.dispose();
    _place.dispose();
    _km.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final store = context.store;
    final day = _day ?? context.today;
    final past = !day.isAfter(context.today);
    return FormBody(
      title: widget.race == null ? l.addRace : l.edit,
      onSave: () {
        final name = _name.text.trim();
        final km = parseDecimal(_km.text);
        if (name.isEmpty) return l.raceNameError;
        if (km == null || km <= 0) return l.kmError;
        store.saveRace(Race(
          id: widget.race?.id ?? newId(),
          name: name,
          day: day,
          place: _place.text.trim(),
          km: km,
          photo: past ? _photo : null,
        ));
        return null;
      },
      onDelete: widget.race == null ? null : () => store.deleteRace(widget.race!.id),
      children: [
        TextInput(_name, label: l.raceName),
        DayField(label: l.day, value: day, onChanged: (d) => setState(() => _day = d)),
        TextInput(_km, label: l.distanceKm, decimal: true),
        TextInput(_place, label: l.optional(l.place)),
        if (past)
          PhotoField(
            photo: _photo,
            label: l.photo,
            target: 'race:${widget.race?.id ?? ''}',
            onChanged: (p) => setState(() => _photo = p),
          ),
      ],
    );
  }
}
