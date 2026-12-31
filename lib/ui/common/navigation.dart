import 'package:material_ui/material_ui.dart';

import '../../domain/models.dart';
import '../../domain/requests.dart';
import '../achievements/achievements_page.dart';
import '../diary/diary_forms.dart';
import '../english/english_page.dart';
import '../events/event_page.dart';
import '../goals/course_page.dart';
import '../goals/habit_page.dart';
import '../goals/quarterly_page.dart';
import '../goals/study_pages.dart';
import '../goals/thesis_page.dart';
import '../health/health_page.dart';
import '../health/weight_forms.dart';
import '../job/job_page.dart';
import '../quarter/quarter_review_page.dart';
import '../races/races_page.dart';
import 'forms.dart';
import 'scope.dart';

Future<void> push(BuildContext context, Widget page) =>
    Navigator.push<void>(context, MaterialPageRoute(builder: (_) => page));

Future<void> openGoal(BuildContext context, String id, {String? photo}) {
  final g = context.data.goal(id);
  return push(
    context,
    switch (g.kind) {
      GoalKind.course => CoursePage(id),
      GoalKind.thesis => const ThesisPage(),
      GoalKind.weight => const HealthPage(),
      GoalKind.english => const EnglishPage(),
      GoalKind.quarterly => QuarterlyPage(id),
      GoalKind.habit => HabitPage(id),
      GoalKind.job => const JobPage(),
      GoalKind.percent => PercentPage(id),
      GoalKind.book => BookPage(id),
      GoalKind.monthlyRace => const RacesPage(),
      GoalKind.photo => EventPage(id, photo: photo),
    },
  );
}

Future<void> openRequest(BuildContext context, PendingRequest r) => switch (r.kind) {
      RequestKind.startWeight => openForm(context, const StartWeightForm()),
      RequestKind.startEnglish => openForm(context, const EnglishStartForm()),
      RequestKind.grade || RequestKind.resitDate || RequestKind.examPhoto => openGoal(context, r.goalId!),
      RequestKind.thesisGrade => openForm(context, ThesisGradeForm(r.number!)),
      RequestKind.monthWeight => openForm(context, WeighInForm(month: r.number)),
      RequestKind.quarter => push(context, QuarterReviewPage(r.number!)),
      RequestKind.interviewAnswer => push(context, const JobPage()),
      RequestKind.jobStart => openForm(context, JobStartForm(r.interview!)),
    };

Future<void> openDated(BuildContext context, DatedItem x) {
  if (x.goalId != null) return openGoal(context, x.goalId!);
  final isRace = context.data.races.any((r) => r.day == x.day && r.name == x.name);
  return push(context, isRace ? const RacesPage() : const JobPage());
}

/// Returns a recovered photo to the form that asked for it.
Future<bool> openPhotoTarget(BuildContext context, String target, String photo) async {
  final parts = target.split(':');
  final id = parts.length > 1 ? parts[1] : '';
  final d = context.data;
  switch (parts.first) {
    case 'goal' when d.goals.any((g) => g.id == id):
      await openGoal(context, id, photo: photo);
    case 'exam' when (d.exams[id]?.photos.length ?? 2) < 2:
      context.store.addExamPhoto(id, photo);
      await openGoal(context, id);
    case 'certificate' when d.goals.any((g) => g.id == id):
      context.store.complete(id, context.today, photo);
      await openGoal(context, id);
    case 'diary' when DiaryType.values.any((t) => t.name == id):
      await openForm(context, DiaryForm(DiaryType.values.byName(id), photo: photo));
    case 'race':
      await openForm(context, RaceForm(race: d.races.where((r) => r.id == id).firstOrNull, photo: photo));
    case 'achievement':
      await openForm(
        context,
        AchievementForm(achievement: d.achievements.where((a) => a.id == id).firstOrNull, photo: photo),
      );
    default:
      return false;
  }
  return true;
}
