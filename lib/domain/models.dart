import 'day.dart';

enum Area { academic, health, skills, spiritual, work, courses, books, running, gift, events }

enum GoalKind {
  course, thesis, weight, english, quarterly, habit, job, percent, book, monthlyRace, photo,
}

enum DiaryType { dance, gym, english, clothing, saidNo, communication, other }

enum EnglishLevel { a0, a1, a2, b1, b2 }

enum InterviewStatus { pending, accepted, rejected }

enum ReminderKind { datedGoal, book, grade, report, quarter, weight, race, interview, backup, water, challenge }

/// The most water one day can hold, so a slip of the finger is caught.
const maxWaterMl = 20000;

typedef Json = Map<String, Object?>;

Day? _day(Object? v) => v == null ? null : Day.parse(v as String);
double? _double(Object? v) => (v as num?)?.toDouble();
List<T> _list<T>(Object? v, T Function(Json) f) =>
    [for (final e in v as List) f((e as Map).cast<String, Object?>())];
Map<String, T> _map<T>(Object? v, T Function(Object?) f) =>
    {for (final e in (v as Map).entries) e.key as String: f(e.value)};
Map<int, T> _intMap<T>(Object? v, T Function(Object?) f) =>
    {for (final e in (v as Map).entries) int.parse(e.key as String): f(e.value)};
Json _obj(Object? v) => (v as Map).cast<String, Object?>();

const _covers = {
  'angotic': 'assets/images/eventos/angotic.jpg',
  'dev_summit': 'assets/images/eventos/dev_summit.jpg',
  'devfest': 'assets/images/eventos/devfest.jpg',
  'spiderman': 'assets/images/filmes/spider_man_beyond.jpg',
  'avengers': 'assets/images/filmes/avengers_secret_wars.jpg',
};

class Goal {
  const Goal({
    required this.id,
    required this.area,
    required this.kind,
    required this.titlePt,
    required this.titleEn,
    required this.weight,
    this.customTitle,
    this.start,
    this.due,
    this.url,
    this.customImage,
  });

  factory Goal.fromJson(Json j) => Goal(
        id: j['id'] as String,
        area: Area.values.byName(j['area'] as String),
        kind: GoalKind.values.byName(j['kind'] as String),
        titlePt: j['titlePt'] as String,
        titleEn: j['titleEn'] as String,
        customTitle: j['customTitle'] as String?,
        weight: j['weight'] as int,
        start: _day(j['start']),
        due: _day(j['due']),
        url: j['url'] as String?,
        customImage: j['customImage'] as String?,
      );

  final String id;
  final Area area;
  final GoalKind kind;
  final String titlePt;
  final String titleEn;
  final String? customTitle;

  /// Hundredths of a percent; all goals together are 10000.
  final int weight;
  final Day? start;
  final Day? due;
  final String? url;

  /// Chosen by the user in place of [image].
  final String? customImage;

  /// The cover that comes with the app. Never saved, so data from before a
  /// goal had one shows it too.
  String? get image => _covers[id];

  /// Added by the user, so it can also be deleted.
  bool get added => id.startsWith('course-') || id.startsWith('book-');

  Goal copyWith({
    String? url,
    String? customTitle,
    int? weight,
    Day? start,
    Day? due,
    String? customImage,
  }) =>
      Goal(
        id: id,
        area: area,
        kind: kind,
        titlePt: titlePt,
        titleEn: titleEn,
        customTitle: customTitle ?? this.customTitle,
        weight: weight ?? this.weight,
        start: start ?? this.start,
        due: due ?? this.due,
        url: url ?? this.url,
        customImage: customImage ?? this.customImage,
      );

  Json toJson() => {
        'id': id,
        'area': area.name,
        'kind': kind.name,
        'titlePt': titlePt,
        'titleEn': titleEn,
        'customTitle': customTitle,
        'weight': weight,
        'start': start?.iso,
        'due': due?.iso,
        'url': url,
        'customImage': customImage,
      };
}

class ExamRecord {
  const ExamRecord({
    this.exam,
    this.resit,
    this.special,
    this.resitDate,
    this.askAgainOn,
    this.photos = const [],
  });

  factory ExamRecord.fromJson(Json j) => ExamRecord(
        exam: _double(j['exam']),
        resit: _double(j['resit']),
        special: _double(j['special']),
        resitDate: _day(j['resitDate']),
        askAgainOn: _day(j['askAgainOn']),
        photos: (j['photos'] as List).cast<String>().toList(),
      );

  final double? exam;
  final double? resit;
  final double? special;
  final Day? resitDate;
  final Day? askAgainOn;

  /// Up to two file names; one is required before the course gives points.
  final List<String> photos;

  Json toJson() => {
        'exam': exam,
        'resit': resit,
        'special': special,
        'resitDate': resitDate?.iso,
        'askAgainOn': askAgainOn?.iso,
        'photos': photos,
      };
}

class ThesisReview {
  const ThesisReview({required this.own, this.tutor, this.professor, this.comment = ''});

  factory ThesisReview.fromJson(Json j) => ThesisReview(
        own: j['own'] as int,
        tutor: j['tutor'] as int?,
        professor: j['professor'] as int?,
        comment: j['comment'] as String,
      );

  final int own;
  final int? tutor;
  final int? professor;
  final String comment;

  double get average {
    final given = [own, ?tutor, ?professor];
    return given.reduce((a, b) => a + b) / given.length;
  }

  Json toJson() => {'own': own, 'tutor': tutor, 'professor': professor, 'comment': comment};
}

class ThesisRecord {
  const ThesisRecord({
    required this.phase1End,
    required this.phase2Start,
    this.phase2End = defaultPhase2End,
    this.grade1,
    this.grade2,
    this.askAgain1,
    this.askAgain2,
    this.reviews = const {},
    this.notDefended = false,
    this.defence,
    this.grade,
  });

  /// The phase grades came later, so older data does not have them.
  factory ThesisRecord.fromJson(Json j) => ThesisRecord(
        phase1End: _day(j['phase1End'])!,
        phase2Start: _day(j['phase2Start'])!,
        phase2End: _day(j['phase2End']) ?? defaultPhase2End,
        grade1: _double(j['grade1']),
        grade2: _double(j['grade2']),
        askAgain1: _day(j['askAgain1']),
        askAgain2: _day(j['askAgain2']),
        reviews: _intMap(j['reviews'], (v) => ThesisReview.fromJson(_obj(v))),
        notDefended: j['notDefended'] as bool,
        defence: _day(j['defence']),
        grade: _double(j['grade']),
      );

  static const defaultPhase2End = Day(2027, 7, 31);

  final Day phase1End;
  final Day phase2Start;
  final Day phase2End;

  /// Final grades of TCC1 and TCC2, 0 to 20.
  final double? grade1;
  final double? grade2;
  final Day? askAgain1;
  final Day? askAgain2;
  final Map<int, ThesisReview> reviews;
  final bool notDefended;
  final Day? defence;

  /// Grade of the defence.
  final double? grade;

  double? gradeOf(int part) => part == 1 ? grade1 : grade2;
  Day? askAgainOn(int part) => part == 1 ? askAgain1 : askAgain2;

  /// The day the grade of TCC1 or TCC2 is first asked.
  Day endOf(int part) => part == 1 ? phase1End : phase2End;

  /// Of TCC1 and TCC2, once both are known.
  double? get average => grade1 == null || grade2 == null ? null : (grade1! + grade2!) / 2;

  ThesisRecord copyWith({
    Day? phase1End,
    Day? phase2Start,
    Day? phase2End,
    double? grade1,
    double? grade2,
    Day? askAgain1,
    Day? askAgain2,
    Map<int, ThesisReview>? reviews,
  }) =>
      ThesisRecord(
        phase1End: phase1End ?? this.phase1End,
        phase2Start: phase2Start ?? this.phase2Start,
        phase2End: phase2End ?? this.phase2End,
        grade1: grade1 ?? this.grade1,
        grade2: grade2 ?? this.grade2,
        askAgain1: askAgain1 ?? this.askAgain1,
        askAgain2: askAgain2 ?? this.askAgain2,
        reviews: reviews ?? this.reviews,
        notDefended: notDefended,
        defence: defence,
        grade: grade,
      );

  /// Replaces everything about the defence; what is left out is erased.
  ThesisRecord withDefence({required bool notDefended, Day? defence, double? grade}) => ThesisRecord(
        phase1End: phase1End,
        phase2Start: phase2Start,
        phase2End: phase2End,
        grade1: grade1,
        grade2: grade2,
        askAgain1: askAgain1,
        askAgain2: askAgain2,
        reviews: reviews,
        notDefended: notDefended,
        defence: defence,
        grade: grade,
      );

  Json toJson() => {
        'phase1End': phase1End.iso,
        'phase2Start': phase2Start.iso,
        'phase2End': phase2End.iso,
        'grade1': grade1,
        'grade2': grade2,
        'askAgain1': askAgain1?.iso,
        'askAgain2': askAgain2?.iso,
        'reviews': {for (final e in reviews.entries) '${e.key}': e.value.toJson()},
        'notDefended': notDefended,
        'defence': defence?.iso,
        'grade': grade,
      };
}

class WeighIn {
  const WeighIn({required this.id, required this.day, required this.kg, this.reason});

  factory WeighIn.fromJson(Json j) => WeighIn(
        id: j['id'] as String,
        day: _day(j['day'])!,
        kg: _double(j['kg'])!,
        reason: j['reason'] as String?,
      );

  final String id;
  final Day day;
  final double kg;
  final String? reason;

  Json toJson() => {'id': id, 'day': day.iso, 'kg': kg, 'reason': reason};
}

const exerciseKeys = ['legs', 'chest', 'triceps', 'biceps', 'shoulders', 'back', 'abs'];

class DiaryEntry {
  const DiaryEntry({
    required this.id,
    required this.day,
    required this.type,
    this.text = '',
    this.cardio,
    this.minutes,
    this.exercises = const [],
    this.clothingType,
    this.rating,
    this.photo,
  });

  factory DiaryEntry.fromJson(Json j) => DiaryEntry(
        id: j['id'] as String,
        day: _day(j['day'])!,
        type: DiaryType.values.byName(j['type'] as String),
        text: j['text'] as String,
        cardio: j['cardio'] as bool?,
        minutes: j['minutes'] as int?,
        // Absent in records made before exercises could be chosen.
        exercises: (j['exercises'] as List? ?? const []).cast<String>().toList(),
        clothingType: j['clothingType'] as String?,
        rating: j['rating'] as int?,
        photo: j['photo'] as String?,
      );

  final String id;
  final Day day;
  final DiaryType type;
  final String text;
  final bool? cardio;

  /// Studied, or spent on cardio.
  final int? minutes;

  /// Keys of [exerciseKeys].
  final List<String> exercises;
  final String? clothingType;
  final int? rating;
  final String? photo;

  Json toJson() => {
        'id': id,
        'day': day.iso,
        'type': type.name,
        'text': text,
        'cardio': cardio,
        'minutes': minutes,
        'exercises': exercises,
        'clothingType': clothingType,
        'rating': rating,
        'photo': photo,
      };
}

class EnglishReview {
  const EnglishReview({required this.level, required this.using, this.how = ''});

  factory EnglishReview.fromJson(Json j) => EnglishReview(
        level: EnglishLevel.values.byName(j['level'] as String),
        using: j['using'] as bool,
        how: j['how'] as String,
      );

  final EnglishLevel level;
  final bool using;
  final String how;

  Json toJson() => {'level': level.name, 'using': using, 'how': how};
}

const sectorKeys = ['banking', 'audit', 'telecom', 'oil', 'mining'];

class Interview {
  const Interview({
    required this.id,
    required this.company,
    required this.day,
    this.sector = '',
    this.rating,
    this.comment = '',
    this.status = InterviewStatus.pending,
    this.startedOn,
  });

  factory Interview.fromJson(Json j) => Interview(
        id: j['id'] as String,
        company: j['company'] as String,
        sector: j['sector'] as String,
        day: _day(j['day'])!,
        rating: j['rating'] as int?,
        comment: j['comment'] as String,
        status: InterviewStatus.values.byName(j['status'] as String),
        startedOn: _day(j['startedOn']),
      );

  final String id;
  final String company;
  /// One of [sectorKeys], or the user's own text.
  final String sector;
  final Day day;
  final int? rating;
  final String comment;
  final InterviewStatus status;
  final Day? startedOn;

  Json toJson() => {
        'id': id,
        'company': company,
        'sector': sector,
        'day': day.iso,
        'rating': rating,
        'comment': comment,
        'status': status.name,
        'startedOn': startedOn?.iso,
      };
}

class Race {
  const Race({
    required this.id,
    required this.name,
    required this.day,
    this.place = '',
    required this.km,
    this.photo,
  });

  factory Race.fromJson(Json j) => Race(
        id: j['id'] as String,
        name: j['name'] as String,
        day: _day(j['day'])!,
        place: j['place'] as String,
        km: _double(j['km'])!,
        photo: j['photo'] as String?,
      );

  final String id;
  final String name;
  final Day day;
  final String place;
  final double km;
  final String? photo;

  Json toJson() =>
      {'id': id, 'name': name, 'day': day.iso, 'place': place, 'km': km, 'photo': photo};
}

/// Something worth keeping that was not one of the year's goals. Gives no points.
class Achievement {
  const Achievement({
    required this.id,
    required this.name,
    required this.day,
    required this.photo,
    this.place = '',
    this.description = '',
  });

  factory Achievement.fromJson(Json j) => Achievement(
        id: j['id'] as String,
        name: j['name'] as String,
        day: _day(j['day'])!,
        photo: j['photo'] as String,
        place: j['place'] as String,
        description: j['description'] as String,
      );

  final String id;
  final String name;
  final Day day;
  final String photo;
  final String place;
  final String description;

  Json toJson() => {
        'id': id,
        'name': name,
        'day': day.iso,
        'photo': photo,
        'place': place,
        'description': description,
      };
}

/// Something to keep doing, or not doing, every day from [start] to [end].
class Challenge {
  const Challenge({
    required this.id,
    required this.name,
    required this.start,
    required this.end,
    this.answers = const {},
  });

  factory Challenge.fromJson(Json j) => Challenge(
        id: j['id'] as String,
        name: j['name'] as String,
        start: _day(j['start'])!,
        end: _day(j['end'])!,
        answers: {for (final e in _map(j['answers'], (v) => v as bool).entries) _day(e.key)!: e.value},
      );

  final String id;
  final String name;
  final Day start;
  final Day end;

  /// Whether each day was kept. A day without an answer is absent; answers
  /// outside the period stay, in case the dates are changed back.
  final Map<Day, bool> answers;

  int get days => end.differenceInDays(start) + 1;
  bool includes(Day d) => !d.isBefore(start) && !d.isAfter(end);

  Challenge copyWith({Day? end, Map<Day, bool>? answers}) =>
      Challenge(id: id, name: name, start: start, end: end ?? this.end, answers: answers ?? this.answers);

  Json toJson() => {
        'id': id,
        'name': name,
        'start': start.iso,
        'end': end.iso,
        'answers': {for (final e in answers.entries) e.key.iso: e.value},
      };
}

class BookProgress {
  const BookProgress({required this.read, required this.total});

  factory BookProgress.fromJson(Json j) =>
      BookProgress(read: j['read'] as int, total: j['total'] as int);

  final int read;
  final int total;

  Json toJson() => {'read': read, 'total': total};
}

class Completion {
  const Completion({required this.day, required this.photo});

  factory Completion.fromJson(Json j) =>
      Completion(day: _day(j['day'])!, photo: j['photo'] as String);

  final Day day;
  final String photo;

  Json toJson() => {'day': day.iso, 'photo': photo};
}

class WeekTask {
  const WeekTask({
    required this.id,
    required this.text,
    required this.day,
    this.done = false,
    this.goalId,
  });

  factory WeekTask.fromJson(Json j) => WeekTask(
        id: j['id'] as String,
        text: j['text'] as String,
        day: _day(j['day'])!,
        done: j['done'] as bool,
        goalId: j['goalId'] as String?,
      );

  final String id;
  final String text;
  final Day day;
  final bool done;
  final String? goalId;

  Json toJson() => {'id': id, 'text': text, 'day': day.iso, 'done': done, 'goalId': goalId};
}

class Settings {
  const Settings({
    this.language = 'pt',
    this.theme = 'blue',
    this.morningHour = 8,
    this.morningMinute = 0,
    this.eveningHour = 20,
    this.eveningMinute = 0,
    this.disabledReminders = const {},
  });

  factory Settings.fromJson(Json j) => Settings(
        language: j['language'] as String,
        theme: j['theme'] as String,
        morningHour: j['morningHour'] as int,
        morningMinute: j['morningMinute'] as int,
        eveningHour: j['eveningHour'] as int,
        eveningMinute: j['eveningMinute'] as int,
        disabledReminders: {
          for (final n in j['disabledReminders'] as List) ReminderKind.values.byName(n as String),
        },
      );

  final String language;
  final String theme;
  final int morningHour;
  final int morningMinute;
  final int eveningHour;
  final int eveningMinute;
  final Set<ReminderKind> disabledReminders;

  Settings copyWith({
    String? language,
    String? theme,
    int? morningHour,
    int? morningMinute,
    int? eveningHour,
    int? eveningMinute,
    Set<ReminderKind>? disabledReminders,
  }) =>
      Settings(
        language: language ?? this.language,
        theme: theme ?? this.theme,
        morningHour: morningHour ?? this.morningHour,
        morningMinute: morningMinute ?? this.morningMinute,
        eveningHour: eveningHour ?? this.eveningHour,
        eveningMinute: eveningMinute ?? this.eveningMinute,
        disabledReminders: disabledReminders ?? this.disabledReminders,
      );

  Json toJson() => {
        'language': language,
        'theme': theme,
        'morningHour': morningHour,
        'morningMinute': morningMinute,
        'eveningHour': eveningHour,
        'eveningMinute': eveningMinute,
        'disabledReminders': [for (final k in disabledReminders) k.name],
      };
}

class AppData {
  const AppData({
    required this.goals,
    required this.thesis,
    this.habits = const {},
    this.exams = const {},
    this.startKg,
    this.weighIns = const [],
    this.diary = const [],
    this.quarterScores = const {},
    this.englishStart,
    this.englishReviews = const {},
    this.interviews = const [],
    this.races = const [],
    this.achievements = const [],
    this.water = const {},
    this.challenges = const [],
    this.percents = const {},
    this.books = const {},
    this.completions = const {},
    this.tasks = const [],
    this.lastActivity,
    this.settings = const Settings(),
  });

  /// Throws [FormatException] for anything this version cannot read in full.
  factory AppData.fromJson(Json j) {
    if (j['schemaVersion'] != schemaVersion) {
      throw FormatException('Unsupported version', j['schemaVersion']);
    }
    try {
      final goals = _list(j['goals'], Goal.fromJson);
      if (goals.fold(0, (s, g) => s + g.weight) != totalWeight) {
        throw const FormatException('Weights do not total 100%');
      }
      return AppData(
        goals: goals,
        habits: _map(j['habits'], (v) => {for (final d in v as List) _day(d)!}),
        exams: _map(j['exams'], (v) => ExamRecord.fromJson(_obj(v))),
        thesis: ThesisRecord.fromJson(_obj(j['thesis'])),
        startKg: _double(j['startKg']),
        weighIns: _list(j['weighIns'], WeighIn.fromJson),
        diary: _list(j['diary'], DiaryEntry.fromJson),
        quarterScores: _map(j['quarterScores'], (v) => _intMap(v, (x) => x as int)),
        englishStart: j['englishStart'] == null
            ? null
            : EnglishLevel.values.byName(j['englishStart'] as String),
        englishReviews: _intMap(j['englishReviews'], (v) => EnglishReview.fromJson(_obj(v))),
        interviews: _list(j['interviews'], Interview.fromJson),
        races: _list(j['races'], Race.fromJson),
        // Came later, so older data does not have it.
        achievements: _list(j['achievements'] ?? const [], Achievement.fromJson),
        water: {for (final e in _map(j['water'] ?? const {}, (v) => v as int).entries) _day(e.key)!: e.value},
        challenges: _list(j['challenges'] ?? const [], Challenge.fromJson),
        percents: _map(j['percents'], (v) => v as int),
        books: _map(j['books'], (v) => BookProgress.fromJson(_obj(v))),
        completions: _map(j['completions'], (v) => Completion.fromJson(_obj(v))),
        tasks: _list(j['tasks'], WeekTask.fromJson),
        lastActivity: _day(j['lastActivity']),
        settings: Settings.fromJson(_obj(j['settings'])),
      );
    } on FormatException {
      rethrow;
    } catch (e) {
      // Casts and enum lookups throw Errors; callers only need "unreadable".
      throw FormatException('Unreadable data: $e');
    }
  }

  static const schemaVersion = 1;
  static const totalWeight = 10000;

  final List<Goal> goals;
  final Map<String, Set<Day>> habits;
  final Map<String, ExamRecord> exams;
  final ThesisRecord thesis;
  final double? startKg;
  final List<WeighIn> weighIns;
  final List<DiaryEntry> diary;

  /// Goal id, then quarter 1..4, then 0..100.
  final Map<String, Map<int, int>> quarterScores;
  final EnglishLevel? englishStart;
  final Map<int, EnglishReview> englishReviews;
  final List<Interview> interviews;
  final List<Race> races;
  final List<Achievement> achievements;

  /// Millilitres drunk on each day. A day without a record is absent.
  final Map<Day, int> water;
  final List<Challenge> challenges;
  final Map<String, int> percents;
  final Map<String, BookProgress> books;
  final Map<String, Completion> completions;
  final List<WeekTask> tasks;
  final Day? lastActivity;
  final Settings settings;

  Goal goal(String id) => goals.firstWhere((g) => g.id == id);

  /// Every photo file the data refers to.
  Set<String> get photoNames => {
        for (final e in exams.values) ...e.photos,
        for (final e in diary) ?e.photo,
        for (final r in races) ?r.photo,
        for (final a in achievements) a.photo,
        for (final c in completions.values) c.photo,
        for (final g in goals) ?g.customImage,
      };

  AppData copyWith({
    List<Goal>? goals,
    Map<String, Set<Day>>? habits,
    Map<String, ExamRecord>? exams,
    ThesisRecord? thesis,
    double? startKg,
    List<WeighIn>? weighIns,
    List<DiaryEntry>? diary,
    Map<String, Map<int, int>>? quarterScores,
    EnglishLevel? englishStart,
    Map<int, EnglishReview>? englishReviews,
    List<Interview>? interviews,
    List<Race>? races,
    List<Achievement>? achievements,
    Map<Day, int>? water,
    List<Challenge>? challenges,
    Map<String, int>? percents,
    Map<String, BookProgress>? books,
    Map<String, Completion>? completions,
    List<WeekTask>? tasks,
    Day? lastActivity,
    Settings? settings,
  }) =>
      AppData(
        goals: goals ?? this.goals,
        habits: habits ?? this.habits,
        exams: exams ?? this.exams,
        thesis: thesis ?? this.thesis,
        startKg: startKg ?? this.startKg,
        weighIns: weighIns ?? this.weighIns,
        diary: diary ?? this.diary,
        quarterScores: quarterScores ?? this.quarterScores,
        englishStart: englishStart ?? this.englishStart,
        englishReviews: englishReviews ?? this.englishReviews,
        interviews: interviews ?? this.interviews,
        races: races ?? this.races,
        achievements: achievements ?? this.achievements,
        water: water ?? this.water,
        challenges: challenges ?? this.challenges,
        percents: percents ?? this.percents,
        books: books ?? this.books,
        completions: completions ?? this.completions,
        tasks: tasks ?? this.tasks,
        lastActivity: lastActivity ?? this.lastActivity,
        settings: settings ?? this.settings,
      );

  Json toJson() => {
        'schemaVersion': schemaVersion,
        'goals': [for (final g in goals) g.toJson()],
        'habits': {
          for (final e in habits.entries) e.key: [for (final d in e.value) d.iso]..sort(),
        },
        'exams': {for (final e in exams.entries) e.key: e.value.toJson()},
        'thesis': thesis.toJson(),
        'startKg': startKg,
        'weighIns': [for (final w in weighIns) w.toJson()],
        'diary': [for (final e in diary) e.toJson()],
        'quarterScores': {
          for (final e in quarterScores.entries)
            e.key: {for (final q in e.value.entries) '${q.key}': q.value},
        },
        'englishStart': englishStart?.name,
        'englishReviews': {
          for (final e in englishReviews.entries) '${e.key}': e.value.toJson(),
        },
        'interviews': [for (final i in interviews) i.toJson()],
        'races': [for (final r in races) r.toJson()],
        'achievements': [for (final a in achievements) a.toJson()],
        'challenges': [for (final c in challenges) c.toJson()],
        'water': {for (final e in water.entries) e.key.iso: e.value},
        'percents': percents,
        'books': {for (final e in books.entries) e.key: e.value.toJson()},
        'completions': {for (final e in completions.entries) e.key: e.value.toJson()},
        'tasks': [for (final t in tasks) t.toJson()],
        'lastActivity': lastActivity?.iso,
        'settings': settings.toJson(),
      };
}
