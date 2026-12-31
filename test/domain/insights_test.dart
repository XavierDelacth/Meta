import 'package:flutter_test/flutter_test.dart';
import 'package:minha_app/domain/day.dart';
import 'package:minha_app/domain/insights.dart';
import 'package:minha_app/domain/models.dart';
import 'package:minha_app/domain/seed.dart';

void main() {
  const today = Day(2027, 3, 10);
  test('today unmarked does not break a streak', () {
    expect(streak({today.addDays(-1), today.addDays(-2)}, today), 2);
  });
  test('a gap yesterday leaves only today', () {
    expect(streak({today, today.addDays(-2)}, today), 1);
    expect(streak({}, today), 0);
  });
  test('month weight', () {
    final d = seedData().copyWith(startKg: 120, weighIns: [
      const WeighIn(id: '1', day: Day(2027, 1, 31), kg: 116),
      const WeighIn(id: '2', day: Day(2027, 3, 15), kg: 114),
      const WeighIn(id: '3', day: Day(2027, 3, 31), kg: 117),
    ]);
    final jan = monthWeight(d, 1);
    expect((jan.closingKg, jan.changeKg, jan.totalLost, jan.plannedTotal), (116, -4, 4, 4));
    final feb = monthWeight(d, 2);
    expect((feb.closingKg, feb.changeKg, feb.totalLost, feb.plannedTotal), (null, null, null, 8));
    final mar = monthWeight(d, 3);
    expect((mar.closingKg, mar.changeKg, mar.totalLost), (117, 1, 3));
  });
  test('gym counts days, not entries', () {
    final d = seedData().copyWith(diary: [
      const DiaryEntry(id: '1', day: today, type: DiaryType.gym, cardio: false),
      const DiaryEntry(id: '2', day: today, type: DiaryType.gym, cardio: true),
      const DiaryEntry(id: '3', day: today, type: DiaryType.dance),
    ]);
    expect(gymTotals(d, 3), (gym: 1, cardio: 1));
    expect(gymTotals(d, 4), (gym: 0, cardio: 0));
  });
  test('clothing report', () {
    DiaryEntry c(String id, String type, int r, [Day day = today]) =>
        DiaryEntry(id: id, day: day, type: DiaryType.clothing, clothingType: type, rating: r);
    final d = seedData().copyWith(diary: [
      c('1', 'shirt', 8), c('2', 'shoes', 9), c('3', 'shirt', 7),
      c('4', 'shirt', 1, const Day(2027, 4, 1)),
    ]);
    final r = clothingReport(d, 1);
    expect(r.pieces, 3);
    expect(r.average, 8);
    expect(r.byType, {'shirt': 2, 'shoes': 1});
    expect(clothingReport(d, 3).average, isNull);
  });
}
