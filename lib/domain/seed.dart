import 'day.dart';
import 'models.dart';

const _start = Day(2027, 1, 1);
const _end = Day(2027, 12, 31);

AppData seedData() => const AppData(
      goals: _goals,
      thesis: ThesisRecord(phase1End: Day(2027, 2, 28), phase2Start: Day(2027, 3, 1)),
    );

const _goals = [
  Goal(id: 'physics2', area: Area.academic, kind: GoalKind.course, titlePt: 'Física 2', titleEn: 'Physics 2', weight: 700, due: Day(2027, 2, 28)),
  Goal(id: 'physics1', area: Area.academic, kind: GoalKind.course, titlePt: 'Física 1', titleEn: 'Physics 1', weight: 700, due: Day(2027, 7, 31)),
  Goal(id: 'thesis', area: Area.academic, kind: GoalKind.thesis, titlePt: 'TCC com nota acima de 17', titleEn: 'Final thesis above 17', weight: 600, start: _start, due: _end),
  Goal(id: 'weight', area: Area.health, kind: GoalKind.weight, titlePt: 'Perder 40 kg', titleEn: 'Lose 40 kg', weight: 1700, start: _start, due: Day(2027, 10, 31)),
  Goal(id: 'english', area: Area.skills, kind: GoalKind.english, titlePt: 'Inglês até B2', titleEn: 'English to B2', weight: 800, start: _start, due: _end),
  Goal(id: 'communication', area: Area.skills, kind: GoalKind.quarterly, titlePt: 'Comunicar bem', titleEn: 'Communicate well', weight: 300, start: _start, due: _end),
  Goal(id: 'dance', area: Area.skills, kind: GoalKind.quarterly, titlePt: 'Aprender a dançar', titleEn: 'Learn to dance', weight: 200, start: _start, due: _end),
  Goal(id: 'say_no', area: Area.skills, kind: GoalKind.quarterly, titlePt: 'Dizer não', titleEn: 'Say no', weight: 100, start: _start, due: _end),
  Goal(id: 'dress', area: Area.skills, kind: GoalKind.quarterly, titlePt: 'Vestir bem', titleEn: 'Dress well', weight: 100, start: _start, due: _end),
  Goal(id: 'pray_morning', area: Area.spiritual, kind: GoalKind.habit, titlePt: 'Orar ao acordar', titleEn: 'Pray on waking', weight: 500, start: _start, due: _end),
  Goal(id: 'pray_night', area: Area.spiritual, kind: GoalKind.habit, titlePt: 'Orar antes de dormir', titleEn: 'Pray before sleep', weight: 500, start: _start, due: _end),
  Goal(id: 'bible', area: Area.spiritual, kind: GoalKind.habit, titlePt: 'Ler 1 capítulo', titleEn: 'Read 1 chapter', weight: 500, start: _start, due: _end),
  Goal(id: 'job', area: Area.work, kind: GoalKind.job, titlePt: 'Trabalhar numa empresa grande', titleEn: 'Work at a large company', weight: 1200, due: _end),
  Goal(id: 'excel', area: Area.courses, kind: GoalKind.percent, titlePt: 'Excel, SQL, Power BI e IA', titleEn: 'Excel, SQL, Power BI and AI', weight: 500, start: _start, due: _end, url: 'https://www.udemy.com/course/excel-sql-power-bi-ia-inteligencia-artificial/'),
  Goal(id: 'oracle', area: Area.courses, kind: GoalKind.percent, titlePt: 'Oracle Cloud Foundations', titleEn: 'Oracle Cloud Foundations', weight: 400, start: _start, due: _end, url: 'https://mylearn.oracle.com/ou/learning-path/become-an-oci-foundations-associate-2026/163541'),
  Goal(id: 'book1', area: Area.books, kind: GoalKind.book, titlePt: 'Hábitos Atómicos', titleEn: 'Atomic Habits', weight: 100, start: _start, due: Day(2027, 3, 31)),
  Goal(id: 'book2', area: Area.books, kind: GoalKind.book, titlePt: 'O Príncipe', titleEn: 'The Prince', weight: 100, start: Day(2027, 4, 1), due: Day(2027, 6, 30)),
  Goal(id: 'book3', area: Area.books, kind: GoalKind.book, titlePt: 'A Psicologia do Dinheiro', titleEn: 'The Psychology of Money', weight: 100, start: Day(2027, 7, 1), due: Day(2027, 9, 30)),
  Goal(id: 'book4', area: Area.books, kind: GoalKind.book, titlePt: 'Como Fazer Amigos e Influenciar Pessoas', titleEn: 'How to Win Friends and Influence People', weight: 100, start: Day(2027, 10, 1), due: _end),
  Goal(id: 'monthly_race', area: Area.running, kind: GoalKind.monthlyRace, titlePt: 'Correr 5 km por mês', titleEn: 'Run 5 km every month', weight: 200, start: _start, due: _end),
  Goal(id: 'sao_silvestre', area: Area.running, kind: GoalKind.photo, titlePt: 'São Silvestre', titleEn: 'São Silvestre race', weight: 100, due: _end),
  Goal(id: 'mother_pc', area: Area.gift, kind: GoalKind.photo, titlePt: 'Computador para a minha mãe', titleEn: 'Computer for my mother', weight: 300, due: Day(2027, 9, 30)),
  Goal(id: 'angotic', area: Area.events, kind: GoalKind.photo, titlePt: 'Angotic', titleEn: 'Angotic', weight: 50, due: Day(2027, 6, 11)),
  Goal(id: 'dev_summit', area: Area.events, kind: GoalKind.photo, titlePt: 'Angola Developer Summit', titleEn: 'Angola Developer Summit', weight: 50, due: Day(2027, 12, 11)),
  Goal(id: 'devfest', area: Area.events, kind: GoalKind.photo, titlePt: 'DevFest Luanda', titleEn: 'DevFest Luanda', weight: 50, due: Day(2027, 12, 12)),
  Goal(id: 'spiderman', area: Area.events, kind: GoalKind.photo, titlePt: 'Spider-Man: Beyond the Spider-Verse', titleEn: 'Spider-Man: Beyond the Spider-Verse', weight: 25, due: Day(2027, 6, 18), image: 'assets/images/filmes/spider_man_beyond.jpg'),
  Goal(id: 'avengers', area: Area.events, kind: GoalKind.photo, titlePt: 'Avengers: Secret Wars', titleEn: 'Avengers: Secret Wars', weight: 25, due: Day(2027, 12, 17), image: 'assets/images/filmes/avengers_secret_wars.jpg'),
];
