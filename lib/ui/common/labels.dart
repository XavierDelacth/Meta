import 'package:material_ui/material_ui.dart';

import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';

String areaName(L10n l, Area a) => switch (a) {
      Area.academic => l.areaAcademic,
      Area.health => l.areaHealth,
      Area.skills => l.areaSkills,
      Area.spiritual => l.areaSpiritual,
      Area.work => l.areaWork,
      Area.courses => l.areaCourses,
      Area.books => l.areaBooks,
      Area.running => l.areaRunning,
      Area.gift => l.areaGift,
      Area.events => l.areaEvents,
    };

IconData areaIcon(Area a) => switch (a) {
      Area.academic => Icons.school_outlined,
      Area.health => Icons.fitness_center,
      Area.skills => Icons.record_voice_over_outlined,
      Area.spiritual => Icons.auto_stories_outlined,
      Area.work => Icons.work_outline,
      Area.courses => Icons.laptop_mac_outlined,
      Area.books => Icons.menu_book_outlined,
      Area.running => Icons.directions_run,
      Area.gift => Icons.card_giftcard,
      Area.events => Icons.confirmation_number_outlined,
    };

String howItCounts(L10n l, GoalKind k) => switch (k) {
      GoalKind.course => l.countCourse,
      GoalKind.thesis => l.countThesis,
      GoalKind.weight => l.countWeight,
      GoalKind.english => l.countEnglish,
      GoalKind.quarterly => l.countQuarterly,
      GoalKind.habit => l.countHabit,
      GoalKind.job => l.countJob,
      GoalKind.percent => l.countPercent,
      GoalKind.book => l.countBook,
      GoalKind.monthlyRace => l.countRace,
      GoalKind.photo => l.countPhoto,
    };

String diaryName(L10n l, DiaryType t) => switch (t) {
      DiaryType.dance => l.dDance,
      DiaryType.gym => l.dGym,
      DiaryType.english => l.dEnglish,
      DiaryType.clothing => l.dClothing,
      DiaryType.saidNo => l.dSaidNo,
      DiaryType.communication => l.dCommunication,
      DiaryType.other => l.dOther,
    };

IconData diaryIcon(DiaryType t) => switch (t) {
      DiaryType.dance => Icons.music_note_outlined,
      DiaryType.gym => Icons.fitness_center,
      DiaryType.english => Icons.translate,
      DiaryType.clothing => Icons.checkroom,
      DiaryType.saidNo => Icons.front_hand_outlined,
      DiaryType.communication => Icons.forum_outlined,
      DiaryType.other => Icons.edit_outlined,
    };

String diaryHint(L10n l, DiaryType t) => switch (t) {
      DiaryType.dance => l.hintDance,
      DiaryType.english => l.hintEnglish,
      DiaryType.clothing => l.hintClothing,
      DiaryType.saidNo => l.hintSaidNo,
      DiaryType.communication => l.hintCommunication,
      DiaryType.gym || DiaryType.other => l.hintText,
    };

/// The quarterly goal each kind of record belongs to.
const goalDiary = {
  'communication': DiaryType.communication,
  'dance': DiaryType.dance,
  'say_no': DiaryType.saidNo,
  'dress': DiaryType.clothing,
};

Map<String, String> clothingNames(L10n l) => {
      'shirt': l.cShirt,
      'trousers': l.cTrousers,
      'shoes': l.cShoes,
      'jacket': l.cJacket,
      'other': l.cOther,
    };

Map<EnglishLevel, String> levelNames(L10n l) => {
      EnglishLevel.a0: l.levelA0,
      EnglishLevel.a1: 'A1',
      EnglishLevel.a2: 'A2',
      EnglishLevel.b1: 'B1',
      EnglishLevel.b2: 'B2',
    };

Map<String, String> exerciseNames(L10n l) => {
      'legs': l.exLegs,
      'chest': l.exChest,
      'triceps': l.exTriceps,
      'biceps': l.exBiceps,
      'shoulders': l.exShoulders,
      'back': l.exBack,
      'abs': l.exAbs,
    };

/// For example "45 min", "1 h" or "1 h 45 min".
String duration(L10n l, int minutes) => [
      if (minutes >= 60) '${minutes ~/ 60} h',
      if (minutes < 60 || minutes % 60 > 0) l.minutesValue('${minutes % 60}'),
    ].join(' ');

/// The user's own text is shown as it was written.
String sectorName(L10n l, String sector) => switch (sector) {
      'banking' => l.sectorBanking,
      'audit' => l.sectorAudit,
      'telecom' => l.sectorTelecom,
      'oil' => l.sectorOil,
      'mining' => l.sectorMining,
      _ => sector,
    };
