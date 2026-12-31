import 'package:flutter_test/flutter_test.dart';
import 'package:minha_app/domain/day.dart';

void main() {
  test('months clamp to the last day', () {
    expect(const Day(2027, 12, 31).addMonths(-1), const Day(2027, 11, 30));
    expect(const Day(2027, 1, 15).addMonths(-1), const Day(2026, 12, 15));
  });
  test('15 days before Angotic', () {
    expect(const Day(2027, 6, 11).addDays(-15), const Day(2027, 5, 27));
  });
  test('rejects impossible or malformed dates', () {
    expect(() => Day.parse('2027-02-30'), throwsFormatException);
    expect(() => Day.parse('ontem'), throwsFormatException);
  });
  test('iso, weekday, quarter and difference', () {
    const d = Day(2027, 1, 1);
    expect(d.iso, '2027-01-01');
    expect(Day.parse(d.iso), d);
    expect(d.weekday, DateTime.friday);
    expect(const Day(2027, 9, 30).quarter, 3);
    expect(const Day(2027, 12, 31).differenceInDays(d), 364);
  });
  test('last day of month', () {
    expect(Day.lastOfMonth(2027, 2), const Day(2027, 2, 28));
    expect(Day.lastOfMonth(2027, 12), const Day(2027, 12, 31));
  });
}
