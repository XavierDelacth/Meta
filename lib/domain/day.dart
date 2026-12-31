/// A calendar date with no time zone, so daylight changes can never move it.
class Day implements Comparable<Day> {
  const Day(this.year, this.month, this.day);

  factory Day.fromDateTime(DateTime t) => Day(t.year, t.month, t.day);

  factory Day.parse(String iso) {
    final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(iso);
    if (m == null) throw FormatException('Invalid date', iso);
    final d = Day(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
    if (Day.fromDateTime(d._utc) != d) throw FormatException('Invalid date', iso);
    return d;
  }

  factory Day.lastOfMonth(int year, int month) =>
      Day.fromDateTime(DateTime.utc(year, month + 1, 0));

  final int year;
  final int month;
  final int day;

  DateTime get _utc => DateTime.utc(year, month, day);

  String get iso =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';

  /// Monday is 1.
  int get weekday => _utc.weekday;
  int get quarter => (month - 1) ~/ 3 + 1;
  Day get monday => addDays(1 - weekday);

  Day addDays(int n) => Day.fromDateTime(DateTime.utc(year, month, day + n));

  Day addMonths(int n) {
    final first = DateTime.utc(year, month + n, 1);
    final last = Day.lastOfMonth(first.year, first.month).day;
    return Day(first.year, first.month, day < last ? day : last);
  }

  int differenceInDays(Day other) => _utc.difference(other._utc).inDays;
  bool isBefore(Day o) => compareTo(o) < 0;
  bool isAfter(Day o) => compareTo(o) > 0;
  DateTime at(int hour, int minute) => DateTime(year, month, day, hour, minute);

  @override
  int compareTo(Day o) => _utc.compareTo(o._utc);
  @override
  bool operator ==(Object other) =>
      other is Day && other.year == year && other.month == month && other.day == day;
  @override
  int get hashCode => Object.hash(year, month, day);
  @override
  String toString() => iso;
}
