import 'package:minha_app/domain/day.dart';
import 'package:minha_app/domain/models.dart';
import 'package:minha_app/domain/seed.dart';

/// One record of every type, with every optional field set.
AppData fullData() {
  const d = Day(2027, 3, 4);
  final seed = seedData();
  return seed.copyWith(
    goals: [
      for (final g in seed.goals)
        g.id == 'spiderman'
            ? g.copyWith(customTitle: 'Aranha', customImage: 'x.jpg')
            : g,
    ],
    habits: {
      'bible': {d, d.addDays(1)},
    },
    exams: {
      'physics2': const ExamRecord(
        exam: 5,
        resit: 6,
        special: 12,
        resitDate: d,
        askAgainOn: d,
        photos: ['a.jpg', 'b.jpg'],
      ),
    },
    thesis: seed.thesis.copyWith(
      reviews: {
        1: const ThesisReview(own: 8, tutor: 9, professor: 7, comment: 'ok'),
      },
      phase2End: const Day(2027, 7, 30),
      grade1: 15,
      grade2: 16.5,
      askAgain1: d,
      askAgain2: d,
    ).withDefence(notDefended: true),
    startKg: 120.5,
    weighIns: [const WeighIn(id: 'w', day: d, kg: 118.2, reason: 'viagem')],
    diary: [
      const DiaryEntry(
        id: 'e',
        day: d,
        type: DiaryType.clothing,
        text: 'Camisa',
        cardio: true,
        minutes: 30,
        clothingType: 'shirt',
        rating: 8,
        photo: 'c.jpg',
      ),
    ],
    quarterScores: {
      'dance': {1: 50},
    },
    englishStart: EnglishLevel.a1,
    englishReviews: {
      1: const EnglishReview(level: EnglishLevel.a2, using: true, how: 'aulas'),
    },
    interviews: [
      const Interview(
        id: 'i',
        company: 'BAI',
        sector: 'Banca',
        day: d,
        rating: 7,
        comment: 'bem',
        status: InterviewStatus.accepted,
        startedOn: d,
      ),
    ],
    races: [
      const Race(id: 'r', name: 'BAI', day: d, place: 'Marginal', km: 5, photo: 'r.jpg'),
    ],
    achievements: [
      const Achievement(id: 'a', name: 'Carta', day: d, photo: 'q.jpg', place: 'Viana', description: 'À primeira'),
    ],
    percents: {'excel': 40},
    books: {'book1': const BookProgress(read: 10, total: 300)},
    completions: {'angotic': const Completion(day: d, photo: 'z.jpg')},
    tasks: [const WeekTask(id: 't', text: 'Estudar', day: d, done: true, goalId: 'physics2')],
    lastActivity: d,
    settings: seed.settings.copyWith(
      language: 'en',
      theme: 'green',
      disabledReminders: {ReminderKind.backup},
    ),
  );
}
