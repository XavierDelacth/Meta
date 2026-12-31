import 'package:flutter_test/flutter_test.dart';
import 'package:minha_app/domain/day.dart';
import 'package:minha_app/domain/pace.dart';
import 'package:minha_app/domain/seed.dart';

void main() {
  final d = seedData();
  double pts(String id, Day day) => expectedFraction(d.goal(id), day) * d.goal(id).weight / 100;

  test('nothing is expected before the year, everything at its end', () {
    expect(expectedPercent(d, const Day(2026, 12, 31)), 0);
    expect(expectedPercent(d, const Day(2027, 12, 31)), closeTo(100, 1e-9));
    expect(expectedPercent(d, const Day(2028, 1, 10)), closeTo(100, 1e-9));
  });
  test('one-off goals are expected on their due day', () {
    expect(pts('mother_pc', const Day(2027, 9, 29)), 0);
    expect(pts('mother_pc', const Day(2027, 9, 30)), 3);
  });
  test('quarterly goals grow at each quarter end', () {
    expect(pts('communication', const Day(2027, 3, 30)), 0);
    expect(pts('communication', const Day(2027, 3, 31)), 0.75);
    expect(pts('thesis', const Day(2027, 6, 30)), 3);
  });
  test('races grow at each month end', () {
    expect(expectedFraction(d.goal('monthly_race'), const Day(2027, 2, 27)), closeTo(1 / 12, 1e-9));
    expect(expectedFraction(d.goal('monthly_race'), const Day(2027, 2, 28)), closeTo(2 / 12, 1e-9));
  });
  test('habits grow by day', () {
    expect(expectedFraction(d.goal('bible'), const Day(2027, 1, 1)), closeTo(1 / 365, 1e-9));
  });
  test('books only within their own quarter', () {
    expect(expectedFraction(d.goal('book2'), const Day(2027, 3, 31)), 0);
    expect(expectedFraction(d.goal('book2'), const Day(2027, 6, 30)), 1);
  });
  test('planned loss is 4 kg a month until October', () {
    expect(plannedLoss(const Day(2027, 1, 31)), 4);
    expect(plannedLoss(const Day(2027, 10, 31)), 40);
    expect(plannedLoss(const Day(2027, 12, 1)), 40);
    expect(plannedLoss(const Day(2026, 12, 31)), 0);
  });
}
