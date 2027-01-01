import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L10n
/// returned by `L10n.of(context)`.
///
/// Applications need to include `L10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L10n.localizationsDelegates,
///   supportedLocales: L10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L10n.supportedLocales
/// property.
abstract class L10n {
  L10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L10n of(BuildContext context) {
    return Localizations.of<L10n>(context, L10n)!;
  }

  static const LocalizationsDelegate<L10n> delegate = _L10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt'),
  ];

  /// No description provided for @home.
  ///
  /// In pt, this message translates to:
  /// **'Início'**
  String get home;

  /// No description provided for @goals.
  ///
  /// In pt, this message translates to:
  /// **'Metas'**
  String get goals;

  /// No description provided for @diary.
  ///
  /// In pt, this message translates to:
  /// **'Diário'**
  String get diary;

  /// No description provided for @week.
  ///
  /// In pt, this message translates to:
  /// **'Semana'**
  String get week;

  /// No description provided for @more.
  ///
  /// In pt, this message translates to:
  /// **'Mais'**
  String get more;

  /// No description provided for @timeline.
  ///
  /// In pt, this message translates to:
  /// **'Cronograma'**
  String get timeline;

  /// No description provided for @balance.
  ///
  /// In pt, this message translates to:
  /// **'Balanço'**
  String get balance;

  /// No description provided for @settings.
  ///
  /// In pt, this message translates to:
  /// **'Definições'**
  String get settings;

  /// No description provided for @save.
  ///
  /// In pt, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In pt, this message translates to:
  /// **'Apagar'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In pt, this message translates to:
  /// **'Editar'**
  String get edit;

  /// No description provided for @add.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar'**
  String get add;

  /// No description provided for @close.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get close;

  /// No description provided for @yes.
  ///
  /// In pt, this message translates to:
  /// **'Sim'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In pt, this message translates to:
  /// **'Não'**
  String get no;

  /// No description provided for @saved.
  ///
  /// In pt, this message translates to:
  /// **'Guardado'**
  String get saved;

  /// No description provided for @deleted.
  ///
  /// In pt, this message translates to:
  /// **'Apagado'**
  String get deleted;

  /// No description provided for @optional.
  ///
  /// In pt, this message translates to:
  /// **'{label} (opcional)'**
  String optional(String label);

  /// No description provided for @deleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Apagar este registo?'**
  String get deleteTitle;

  /// No description provided for @deleteBody.
  ///
  /// In pt, this message translates to:
  /// **'Não é possível recuperá-lo depois.'**
  String get deleteBody;

  /// No description provided for @yearClosed.
  ///
  /// In pt, this message translates to:
  /// **'2027 está fechado. Já não é possível alterar registos.'**
  String get yearClosed;

  /// No description provided for @saveFailed.
  ///
  /// In pt, this message translates to:
  /// **'A última alteração não ficou guardada. Verifica o espaço livre no telemóvel.'**
  String get saveFailed;

  /// No description provided for @quarterName.
  ///
  /// In pt, this message translates to:
  /// **'{n}.º trimestre'**
  String quarterName(int n);

  /// No description provided for @daysLeft.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =0{Último dia do ano} =1{Falta 1 dia} other{Faltam {n} dias}}'**
  String daysLeft(int n);

  /// No description provided for @startsIn.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =1{2027 começa amanhã} other{Faltam {n} dias para começar}}'**
  String startsIn(int n);

  /// No description provided for @yearOver.
  ///
  /// In pt, this message translates to:
  /// **'2027 terminou'**
  String get yearOver;

  /// No description provided for @trackEarned.
  ///
  /// In pt, this message translates to:
  /// **'do que prometeste'**
  String get trackEarned;

  /// No description provided for @trackSemantics.
  ///
  /// In pt, this message translates to:
  /// **'{earned} realizado. Ritmo para hoje: {expected}.'**
  String trackSemantics(String earned, String expected);

  /// No description provided for @paceAhead.
  ///
  /// In pt, this message translates to:
  /// **'{n} pontos à frente do ritmo'**
  String paceAhead(String n);

  /// No description provided for @paceBehind.
  ///
  /// In pt, this message translates to:
  /// **'{n} pontos atrás do ritmo'**
  String paceBehind(String n);

  /// No description provided for @paceOn.
  ///
  /// In pt, this message translates to:
  /// **'No ritmo certo'**
  String get paceOn;

  /// No description provided for @paceMarker.
  ///
  /// In pt, this message translates to:
  /// **'Onde devias estar hoje: {n}'**
  String paceMarker(String n);

  /// No description provided for @today.
  ///
  /// In pt, this message translates to:
  /// **'Hoje'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In pt, this message translates to:
  /// **'Amanhã'**
  String get tomorrow;

  /// No description provided for @inDays.
  ///
  /// In pt, this message translates to:
  /// **'daqui a {n} dias'**
  String inDays(int n);

  /// No description provided for @habitsStart.
  ///
  /// In pt, this message translates to:
  /// **'Os hábitos começam a contar a 1 de janeiro.'**
  String get habitsStart;

  /// No description provided for @habitsEnded.
  ///
  /// In pt, this message translates to:
  /// **'Os hábitos de 2027 terminaram. Ainda podes marcar dias em falta na Semana.'**
  String get habitsEnded;

  /// No description provided for @streakDays.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =0{Começa hoje} =1{1 dia seguido} other{{n} dias seguidos}}'**
  String streakDays(int n);

  /// No description provided for @toAnswer.
  ///
  /// In pt, this message translates to:
  /// **'Para responder'**
  String get toAnswer;

  /// No description provided for @nextUp.
  ///
  /// In pt, this message translates to:
  /// **'A seguir'**
  String get nextUp;

  /// No description provided for @nothingNext.
  ///
  /// In pt, this message translates to:
  /// **'Não há mais datas marcadas.'**
  String get nothingNext;

  /// No description provided for @reqStartWeight.
  ///
  /// In pt, this message translates to:
  /// **'Qual é o teu peso inicial?'**
  String get reqStartWeight;

  /// No description provided for @reqStartEnglish.
  ///
  /// In pt, this message translates to:
  /// **'Qual é o teu nível de inglês hoje?'**
  String get reqStartEnglish;

  /// No description provided for @reqGrade.
  ///
  /// In pt, this message translates to:
  /// **'Que nota tiveste a {course}?'**
  String reqGrade(String course);

  /// No description provided for @reqResitDate.
  ///
  /// In pt, this message translates to:
  /// **'Quando é o recurso de {course}?'**
  String reqResitDate(String course);

  /// No description provided for @reqExamPhoto.
  ///
  /// In pt, this message translates to:
  /// **'Falta a foto de {course}'**
  String reqExamPhoto(String course);

  /// No description provided for @reqMonthWeight.
  ///
  /// In pt, this message translates to:
  /// **'Com quantos quilos fechaste {month}?'**
  String reqMonthWeight(String month);

  /// No description provided for @reqQuarter.
  ///
  /// In pt, this message translates to:
  /// **'Avalia o {quarter}'**
  String reqQuarter(String quarter);

  /// No description provided for @reqInterviewAnswer.
  ///
  /// In pt, this message translates to:
  /// **'Já tiveste resposta de {company}?'**
  String reqInterviewAnswer(String company);

  /// No description provided for @reqJobStart.
  ///
  /// In pt, this message translates to:
  /// **'Já começaste a trabalhar em {company}?'**
  String reqJobStart(String company);

  /// No description provided for @areaAcademic.
  ///
  /// In pt, this message translates to:
  /// **'Académicos'**
  String get areaAcademic;

  /// No description provided for @areaHealth.
  ///
  /// In pt, this message translates to:
  /// **'Saúde'**
  String get areaHealth;

  /// No description provided for @areaSkills.
  ///
  /// In pt, this message translates to:
  /// **'Competências'**
  String get areaSkills;

  /// No description provided for @areaSpiritual.
  ///
  /// In pt, this message translates to:
  /// **'Espiritual'**
  String get areaSpiritual;

  /// No description provided for @areaWork.
  ///
  /// In pt, this message translates to:
  /// **'Profissional'**
  String get areaWork;

  /// No description provided for @areaCourses.
  ///
  /// In pt, this message translates to:
  /// **'Cursos'**
  String get areaCourses;

  /// No description provided for @areaBooks.
  ///
  /// In pt, this message translates to:
  /// **'Livros'**
  String get areaBooks;

  /// No description provided for @areaRunning.
  ///
  /// In pt, this message translates to:
  /// **'Corrida'**
  String get areaRunning;

  /// No description provided for @areaGift.
  ///
  /// In pt, this message translates to:
  /// **'Presente'**
  String get areaGift;

  /// No description provided for @areaEvents.
  ///
  /// In pt, this message translates to:
  /// **'Eventos e filmes'**
  String get areaEvents;

  /// No description provided for @ofWeight.
  ///
  /// In pt, this message translates to:
  /// **'{earned} de {weight}'**
  String ofWeight(String earned, String weight);

  /// No description provided for @howItCounts.
  ///
  /// In pt, this message translates to:
  /// **'Como conta'**
  String get howItCounts;

  /// No description provided for @countCourse.
  ///
  /// In pt, this message translates to:
  /// **'Com 9,5 ou mais e uma foto, ganhas o peso completo em qualquer fase.'**
  String get countCourse;

  /// No description provided for @countThesis.
  ///
  /// In pt, this message translates to:
  /// **'Média de TCC1 e TCC2 acima de 17: peso completo. Até lá, contam as avaliações de cada trimestre.'**
  String get countThesis;

  /// No description provided for @countWeight.
  ///
  /// In pt, this message translates to:
  /// **'Conta os quilos perdidos na última pesagem, a dividir por 40. Ginásio e cardio não dão pontos.'**
  String get countWeight;

  /// No description provided for @countEnglish.
  ///
  /// In pt, this message translates to:
  /// **'Os níveis entre o inicial e o B2 dividem o peso em partes iguais.'**
  String get countEnglish;

  /// No description provided for @countQuarterly.
  ///
  /// In pt, this message translates to:
  /// **'Cada trimestre vale um quarto do peso. És tu que dás a percentagem.'**
  String get countQuarterly;

  /// No description provided for @countHabit.
  ///
  /// In pt, this message translates to:
  /// **'Cada dia marcado vale 1 de 365. Podes marcar dias passados.'**
  String get countHabit;

  /// No description provided for @countJob.
  ///
  /// In pt, this message translates to:
  /// **'O peso completo entra quando começares a trabalhar em 2027.'**
  String get countJob;

  /// No description provided for @countPercent.
  ///
  /// In pt, this message translates to:
  /// **'Conta a percentagem do curso que já fizeste.'**
  String get countPercent;

  /// No description provided for @countBook.
  ///
  /// In pt, this message translates to:
  /// **'Conta as páginas lidas sobre o total.'**
  String get countBook;

  /// No description provided for @countRace.
  ///
  /// In pt, this message translates to:
  /// **'Cada mês com uma prova de 5 km ou mais, e foto, vale 1 de 12.'**
  String get countRace;

  /// No description provided for @countPhoto.
  ///
  /// In pt, this message translates to:
  /// **'Só fica concluído com uma foto.'**
  String get countPhoto;

  /// No description provided for @examTitle.
  ///
  /// In pt, this message translates to:
  /// **'Exame'**
  String get examTitle;

  /// No description provided for @resitTitle.
  ///
  /// In pt, this message translates to:
  /// **'Recurso'**
  String get resitTitle;

  /// No description provided for @specialTitle.
  ///
  /// In pt, this message translates to:
  /// **'Exame especial'**
  String get specialTitle;

  /// No description provided for @grade.
  ///
  /// In pt, this message translates to:
  /// **'Nota'**
  String get grade;

  /// No description provided for @gradeHint.
  ///
  /// In pt, this message translates to:
  /// **'0 a 20'**
  String get gradeHint;

  /// No description provided for @gradeError.
  ///
  /// In pt, this message translates to:
  /// **'Escreve uma nota entre 0 e 20.'**
  String get gradeError;

  /// No description provided for @gradeValue.
  ///
  /// In pt, this message translates to:
  /// **'{n} valores'**
  String gradeValue(String n);

  /// No description provided for @notOutYet.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não saiu'**
  String get notOutYet;

  /// No description provided for @askAgain.
  ///
  /// In pt, this message translates to:
  /// **'Volto a perguntar a {day}'**
  String askAgain(String day);

  /// No description provided for @enterGrade.
  ///
  /// In pt, this message translates to:
  /// **'Inserir nota'**
  String get enterGrade;

  /// No description provided for @resitDate.
  ///
  /// In pt, this message translates to:
  /// **'Data do recurso'**
  String get resitDate;

  /// No description provided for @photoMissing.
  ///
  /// In pt, this message translates to:
  /// **'Falta a foto'**
  String get photoMissing;

  /// No description provided for @coursePassed.
  ///
  /// In pt, this message translates to:
  /// **'Eliminada'**
  String get coursePassed;

  /// No description provided for @courseFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não eliminada'**
  String get courseFailed;

  /// No description provided for @coursePhotoHelp.
  ///
  /// In pt, this message translates to:
  /// **'Tira uma foto à pauta, por exemplo, para finalizar o registo.'**
  String get coursePhotoHelp;

  /// No description provided for @secondPhoto.
  ///
  /// In pt, this message translates to:
  /// **'Segunda foto'**
  String get secondPhoto;

  /// No description provided for @currentPhase.
  ///
  /// In pt, this message translates to:
  /// **'Fase atual: {phase}'**
  String currentPhase(String phase);

  /// No description provided for @until.
  ///
  /// In pt, this message translates to:
  /// **'até {day}'**
  String until(String day);

  /// No description provided for @from.
  ///
  /// In pt, this message translates to:
  /// **'a partir de {day}'**
  String from(String day);

  /// No description provided for @reviewAction.
  ///
  /// In pt, this message translates to:
  /// **'Avaliar'**
  String get reviewAction;

  /// No description provided for @reviewOwn.
  ///
  /// In pt, this message translates to:
  /// **'Como acho que está'**
  String get reviewOwn;

  /// No description provided for @reviewTutor.
  ///
  /// In pt, this message translates to:
  /// **'Feedback do tutor'**
  String get reviewTutor;

  /// No description provided for @reviewProfessor.
  ///
  /// In pt, this message translates to:
  /// **'Feedback do professor de TCC2'**
  String get reviewProfessor;

  /// No description provided for @noFeedback.
  ///
  /// In pt, this message translates to:
  /// **'Ainda sem feedback'**
  String get noFeedback;

  /// No description provided for @comment.
  ///
  /// In pt, this message translates to:
  /// **'Comentário'**
  String get comment;

  /// No description provided for @averageOf.
  ///
  /// In pt, this message translates to:
  /// **'Média {n}'**
  String averageOf(String n);

  /// No description provided for @defence.
  ///
  /// In pt, this message translates to:
  /// **'Defesa'**
  String get defence;

  /// No description provided for @defenceLocked.
  ///
  /// In pt, this message translates to:
  /// **'Para registares a defesa, falta eliminar: {courses}.'**
  String defenceLocked(String courses);

  /// No description provided for @notDefended.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não defendi o meu TCC'**
  String get notDefended;

  /// No description provided for @defended.
  ///
  /// In pt, this message translates to:
  /// **'Já defendi'**
  String get defended;

  /// No description provided for @planDefence.
  ///
  /// In pt, this message translates to:
  /// **'Marcar a data'**
  String get planDefence;

  /// No description provided for @notDefendedBody.
  ///
  /// In pt, this message translates to:
  /// **'A data e a nota da defesa são apagadas.'**
  String get notDefendedBody;

  /// No description provided for @tcc2Ends.
  ///
  /// In pt, this message translates to:
  /// **'Fim do TCC2'**
  String get tcc2Ends;

  /// No description provided for @thesisGrades.
  ///
  /// In pt, this message translates to:
  /// **'Notas finais'**
  String get thesisGrades;

  /// No description provided for @averageTitle.
  ///
  /// In pt, this message translates to:
  /// **'Média'**
  String get averageTitle;

  /// No description provided for @phasesError.
  ///
  /// In pt, this message translates to:
  /// **'O TCC2 tem de acabar depois de começar.'**
  String get phasesError;

  /// No description provided for @reqThesisGrade.
  ///
  /// In pt, this message translates to:
  /// **'Que nota final tiveste a {part}?'**
  String reqThesisGrade(String part);

  /// No description provided for @tcc1Ends.
  ///
  /// In pt, this message translates to:
  /// **'Fim do TCC1'**
  String get tcc1Ends;

  /// No description provided for @tcc2Starts.
  ///
  /// In pt, this message translates to:
  /// **'Início do TCC2'**
  String get tcc2Starts;

  /// No description provided for @defenceDay.
  ///
  /// In pt, this message translates to:
  /// **'Dia da defesa'**
  String get defenceDay;

  /// No description provided for @thesisReviewTitle.
  ///
  /// In pt, this message translates to:
  /// **'TCC, {quarter}'**
  String thesisReviewTitle(String quarter);

  /// No description provided for @startWeight.
  ///
  /// In pt, this message translates to:
  /// **'Peso inicial'**
  String get startWeight;

  /// No description provided for @weightKg.
  ///
  /// In pt, this message translates to:
  /// **'Peso em kg'**
  String get weightKg;

  /// No description provided for @kgError.
  ///
  /// In pt, this message translates to:
  /// **'Escreve um peso válido, por exemplo 98,5.'**
  String get kgError;

  /// No description provided for @addWeighIn.
  ///
  /// In pt, this message translates to:
  /// **'Registar peso'**
  String get addWeighIn;

  /// No description provided for @weightReason.
  ///
  /// In pt, this message translates to:
  /// **'Motivo'**
  String get weightReason;

  /// No description provided for @day.
  ///
  /// In pt, this message translates to:
  /// **'Dia'**
  String get day;

  /// No description provided for @evolution.
  ///
  /// In pt, this message translates to:
  /// **'Evolução'**
  String get evolution;

  /// No description provided for @planLine.
  ///
  /// In pt, this message translates to:
  /// **'Plano'**
  String get planLine;

  /// No description provided for @realLine.
  ///
  /// In pt, this message translates to:
  /// **'Peso real'**
  String get realLine;

  /// No description provided for @gymLegend.
  ///
  /// In pt, this message translates to:
  /// **'Ginásio'**
  String get gymLegend;

  /// No description provided for @cardioLegend.
  ///
  /// In pt, this message translates to:
  /// **'Cardio'**
  String get cardioLegend;

  /// No description provided for @gainedKg.
  ///
  /// In pt, this message translates to:
  /// **'Ganhaste {n} kg este mês'**
  String gainedKg(String n);

  /// No description provided for @lostKg.
  ///
  /// In pt, this message translates to:
  /// **'Perdeste {n} kg este mês'**
  String lostKg(String n);

  /// No description provided for @sameKg.
  ///
  /// In pt, this message translates to:
  /// **'O peso manteve-se este mês'**
  String get sameKg;

  /// No description provided for @totalLost.
  ///
  /// In pt, this message translates to:
  /// **'Total perdido'**
  String get totalLost;

  /// No description provided for @totalPlanned.
  ///
  /// In pt, this message translates to:
  /// **'Plano até agora'**
  String get totalPlanned;

  /// No description provided for @toPlan.
  ///
  /// In pt, this message translates to:
  /// **'Faltam {n} kg para voltares ao plano'**
  String toPlan(String n);

  /// No description provided for @aheadPlan.
  ///
  /// In pt, this message translates to:
  /// **'Estás dentro do plano'**
  String get aheadPlan;

  /// No description provided for @kg.
  ///
  /// In pt, this message translates to:
  /// **'{n} kg'**
  String kg(String n);

  /// No description provided for @noWeights.
  ///
  /// In pt, this message translates to:
  /// **'Regista o teu peso para veres a evolução.'**
  String get noWeights;

  /// No description provided for @gymToday.
  ///
  /// In pt, this message translates to:
  /// **'Hoje fui ao ginásio'**
  String get gymToday;

  /// No description provided for @charts.
  ///
  /// In pt, this message translates to:
  /// **'Gráficos'**
  String get charts;

  /// No description provided for @openCharts.
  ///
  /// In pt, this message translates to:
  /// **'Ver gráficos'**
  String get openCharts;

  /// No description provided for @exercises.
  ///
  /// In pt, this message translates to:
  /// **'O que treinaste?'**
  String get exercises;

  /// No description provided for @exLegs.
  ///
  /// In pt, this message translates to:
  /// **'Perna'**
  String get exLegs;

  /// No description provided for @exChest.
  ///
  /// In pt, this message translates to:
  /// **'Peito'**
  String get exChest;

  /// No description provided for @exTriceps.
  ///
  /// In pt, this message translates to:
  /// **'Tríceps'**
  String get exTriceps;

  /// No description provided for @exBiceps.
  ///
  /// In pt, this message translates to:
  /// **'Bíceps'**
  String get exBiceps;

  /// No description provided for @exShoulders.
  ///
  /// In pt, this message translates to:
  /// **'Ombro'**
  String get exShoulders;

  /// No description provided for @exBack.
  ///
  /// In pt, this message translates to:
  /// **'Costas'**
  String get exBack;

  /// No description provided for @exAbs.
  ///
  /// In pt, this message translates to:
  /// **'Abdómen'**
  String get exAbs;

  /// No description provided for @cardioTime.
  ///
  /// In pt, this message translates to:
  /// **'Quanto tempo?'**
  String get cardioTime;

  /// No description provided for @customTime.
  ///
  /// In pt, this message translates to:
  /// **'Outro tempo'**
  String get customTime;

  /// No description provided for @cardioError.
  ///
  /// In pt, this message translates to:
  /// **'Escreve os minutos de cardio.'**
  String get cardioError;

  /// No description provided for @chartWeight.
  ///
  /// In pt, this message translates to:
  /// **'Peso'**
  String get chartWeight;

  /// No description provided for @chartGym.
  ///
  /// In pt, this message translates to:
  /// **'Dias de ginásio'**
  String get chartGym;

  /// No description provided for @chartCardio.
  ///
  /// In pt, this message translates to:
  /// **'Tempo de cardio'**
  String get chartCardio;

  /// No description provided for @chartExercises.
  ///
  /// In pt, this message translates to:
  /// **'Exercícios mais feitos'**
  String get chartExercises;

  /// No description provided for @noCardio.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não há cardio com minutos registados.'**
  String get noCardio;

  /// No description provided for @noExercises.
  ///
  /// In pt, this message translates to:
  /// **'Escolhe os exercícios quando registares o ginásio.'**
  String get noExercises;

  /// No description provided for @cardioFor.
  ///
  /// In pt, this message translates to:
  /// **'cardio {n}'**
  String cardioFor(String n);

  /// No description provided for @inYear.
  ///
  /// In pt, this message translates to:
  /// **'{n} em 2027'**
  String inYear(String n);

  /// No description provided for @daysCount.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =1{1 dia} other{{n} dias}}'**
  String daysCount(int n);

  /// No description provided for @didCardio.
  ///
  /// In pt, this message translates to:
  /// **'Fizeste cardio?'**
  String get didCardio;

  /// No description provided for @gymDaysMonth.
  ///
  /// In pt, this message translates to:
  /// **'Dias de ginásio: {gym}. Com cardio: {cardio}.'**
  String gymDaysMonth(String cardio, String gym);

  /// No description provided for @gymWithCardio.
  ///
  /// In pt, this message translates to:
  /// **'Ginásio com cardio'**
  String get gymWithCardio;

  /// No description provided for @gymNoCardio.
  ///
  /// In pt, this message translates to:
  /// **'Ginásio sem cardio'**
  String get gymNoCardio;

  /// No description provided for @noGym.
  ///
  /// In pt, this message translates to:
  /// **'Sem ginásio'**
  String get noGym;

  /// No description provided for @weighIns.
  ///
  /// In pt, this message translates to:
  /// **'Pesagens'**
  String get weighIns;

  /// No description provided for @englishStart.
  ///
  /// In pt, this message translates to:
  /// **'Nível inicial'**
  String get englishStart;

  /// No description provided for @englishLevel.
  ///
  /// In pt, this message translates to:
  /// **'Nível atual'**
  String get englishLevel;

  /// No description provided for @levelA0.
  ///
  /// In pt, this message translates to:
  /// **'A começar'**
  String get levelA0;

  /// No description provided for @studiedToday.
  ///
  /// In pt, this message translates to:
  /// **'Hoje estudei inglês'**
  String get studiedToday;

  /// No description provided for @usingEnglish.
  ///
  /// In pt, this message translates to:
  /// **'Tens usado o inglês?'**
  String get usingEnglish;

  /// No description provided for @usingHow.
  ///
  /// In pt, this message translates to:
  /// **'Em quê?'**
  String get usingHow;

  /// No description provided for @minutes.
  ///
  /// In pt, this message translates to:
  /// **'Minutos'**
  String get minutes;

  /// No description provided for @minutesValue.
  ///
  /// In pt, this message translates to:
  /// **'{n} min'**
  String minutesValue(String n);

  /// No description provided for @englishReviewTitle.
  ///
  /// In pt, this message translates to:
  /// **'Inglês, {quarter}'**
  String englishReviewTitle(String quarter);

  /// No description provided for @notReviewed.
  ///
  /// In pt, this message translates to:
  /// **'Por avaliar'**
  String get notReviewed;

  /// No description provided for @calledForInterview.
  ///
  /// In pt, this message translates to:
  /// **'Fui chamado para uma entrevista'**
  String get calledForInterview;

  /// No description provided for @interview.
  ///
  /// In pt, this message translates to:
  /// **'Entrevista'**
  String get interview;

  /// No description provided for @company.
  ///
  /// In pt, this message translates to:
  /// **'Empresa'**
  String get company;

  /// No description provided for @companyError.
  ///
  /// In pt, this message translates to:
  /// **'Escreve o nome da empresa.'**
  String get companyError;

  /// No description provided for @sectorBanking.
  ///
  /// In pt, this message translates to:
  /// **'Bancários'**
  String get sectorBanking;

  /// No description provided for @sectorAudit.
  ///
  /// In pt, this message translates to:
  /// **'Auditoria'**
  String get sectorAudit;

  /// No description provided for @sectorTelecom.
  ///
  /// In pt, this message translates to:
  /// **'Telecomunicações'**
  String get sectorTelecom;

  /// No description provided for @sectorOil.
  ///
  /// In pt, this message translates to:
  /// **'Petrolífera'**
  String get sectorOil;

  /// No description provided for @sectorMining.
  ///
  /// In pt, this message translates to:
  /// **'Minérios'**
  String get sectorMining;

  /// No description provided for @sectorOther.
  ///
  /// In pt, this message translates to:
  /// **'Outro setor'**
  String get sectorOther;

  /// No description provided for @sectorOwn.
  ///
  /// In pt, this message translates to:
  /// **'Qual é o setor?'**
  String get sectorOwn;

  /// No description provided for @sectorError.
  ///
  /// In pt, this message translates to:
  /// **'Escreve o setor.'**
  String get sectorError;

  /// No description provided for @sector.
  ///
  /// In pt, this message translates to:
  /// **'Setor'**
  String get sector;

  /// No description provided for @interviewDay.
  ///
  /// In pt, this message translates to:
  /// **'Dia da entrevista'**
  String get interviewDay;

  /// No description provided for @howItWent.
  ///
  /// In pt, this message translates to:
  /// **'Como correu'**
  String get howItWent;

  /// No description provided for @notRated.
  ///
  /// In pt, this message translates to:
  /// **'Ainda sem nota'**
  String get notRated;

  /// No description provided for @pendingList.
  ///
  /// In pt, this message translates to:
  /// **'Pendentes'**
  String get pendingList;

  /// No description provided for @acceptedList.
  ///
  /// In pt, this message translates to:
  /// **'Aceites'**
  String get acceptedList;

  /// No description provided for @memoryList.
  ///
  /// In pt, this message translates to:
  /// **'Lembranças'**
  String get memoryList;

  /// No description provided for @accepted.
  ///
  /// In pt, this message translates to:
  /// **'Fui aceite'**
  String get accepted;

  /// No description provided for @rejected.
  ///
  /// In pt, this message translates to:
  /// **'Não fui aceite'**
  String get rejected;

  /// No description provided for @startedOn.
  ///
  /// In pt, this message translates to:
  /// **'Comecei no dia'**
  String get startedOn;

  /// No description provided for @startedDay.
  ///
  /// In pt, this message translates to:
  /// **'Começaste a {day}'**
  String startedDay(String day);

  /// No description provided for @setStart.
  ///
  /// In pt, this message translates to:
  /// **'Indicar o dia em que comecei'**
  String get setStart;

  /// No description provided for @noInterviews.
  ///
  /// In pt, this message translates to:
  /// **'Quando fores chamado, regista aqui a empresa e como correu.'**
  String get noInterviews;

  /// No description provided for @newBook.
  ///
  /// In pt, this message translates to:
  /// **'Comecei outro livro'**
  String get newBook;

  /// No description provided for @bookName.
  ///
  /// In pt, this message translates to:
  /// **'Nome do livro'**
  String get bookName;

  /// No description provided for @bookNameError.
  ///
  /// In pt, this message translates to:
  /// **'Escreve o nome do livro.'**
  String get bookNameError;

  /// No description provided for @bookPhoto.
  ///
  /// In pt, this message translates to:
  /// **'Foto do livro'**
  String get bookPhoto;

  /// No description provided for @deleteBook.
  ///
  /// In pt, this message translates to:
  /// **'Apagar livro'**
  String get deleteBook;

  /// No description provided for @deleteBookWeight.
  ///
  /// In pt, this message translates to:
  /// **'Primeiro passa o peso deste livro para 0% em Pesos das metas.'**
  String get deleteBookWeight;

  /// No description provided for @newCourse.
  ///
  /// In pt, this message translates to:
  /// **'Comecei outro curso'**
  String get newCourse;

  /// No description provided for @courseName.
  ///
  /// In pt, this message translates to:
  /// **'Nome do curso'**
  String get courseName;

  /// No description provided for @courseLink.
  ///
  /// In pt, this message translates to:
  /// **'Link do curso'**
  String get courseLink;

  /// No description provided for @courseNameError.
  ///
  /// In pt, this message translates to:
  /// **'Escreve o nome do curso.'**
  String get courseNameError;

  /// No description provided for @linkError.
  ///
  /// In pt, this message translates to:
  /// **'O link não parece certo. Copia-o do navegador.'**
  String get linkError;

  /// No description provided for @newCourseHelp.
  ///
  /// In pt, this message translates to:
  /// **'Entra como extra e não mexe nos teus 100%. Se quiseres que conte, dá-lhe um peso em Definições, Pesos das metas.'**
  String get newCourseHelp;

  /// No description provided for @extraGoal.
  ///
  /// In pt, this message translates to:
  /// **'Extra, não conta para os 100%'**
  String get extraGoal;

  /// No description provided for @certificate.
  ///
  /// In pt, this message translates to:
  /// **'Foto do certificado'**
  String get certificate;

  /// No description provided for @deleteCourse.
  ///
  /// In pt, this message translates to:
  /// **'Apagar curso'**
  String get deleteCourse;

  /// No description provided for @deleteCourseWeight.
  ///
  /// In pt, this message translates to:
  /// **'Primeiro passa o peso deste curso para 0% em Pesos das metas.'**
  String get deleteCourseWeight;

  /// No description provided for @openCourse.
  ///
  /// In pt, this message translates to:
  /// **'Abrir o curso'**
  String get openCourse;

  /// No description provided for @percentDone.
  ///
  /// In pt, this message translates to:
  /// **'Percentagem concluída'**
  String get percentDone;

  /// No description provided for @linkFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir a página. Verifica a internet.'**
  String get linkFailed;

  /// No description provided for @pagesRead.
  ///
  /// In pt, this message translates to:
  /// **'{read} de {total} páginas'**
  String pagesRead(String read, String total);

  /// No description provided for @pages.
  ///
  /// In pt, this message translates to:
  /// **'Páginas lidas'**
  String get pages;

  /// No description provided for @totalPages.
  ///
  /// In pt, this message translates to:
  /// **'Total de páginas'**
  String get totalPages;

  /// No description provided for @setPages.
  ///
  /// In pt, this message translates to:
  /// **'Indicar páginas'**
  String get setPages;

  /// No description provided for @pagesError.
  ///
  /// In pt, this message translates to:
  /// **'Indica o total de páginas. As lidas não podem passar dele.'**
  String get pagesError;

  /// No description provided for @lessPage.
  ///
  /// In pt, this message translates to:
  /// **'Menos uma página'**
  String get lessPage;

  /// No description provided for @morePage.
  ///
  /// In pt, this message translates to:
  /// **'Mais uma página'**
  String get morePage;

  /// No description provided for @takePhoto.
  ///
  /// In pt, this message translates to:
  /// **'Tirar foto'**
  String get takePhoto;

  /// No description provided for @fromGallery.
  ///
  /// In pt, this message translates to:
  /// **'Escolher da galeria'**
  String get fromGallery;

  /// No description provided for @removePhoto.
  ///
  /// In pt, this message translates to:
  /// **'Remover foto'**
  String get removePhoto;

  /// No description provided for @photo.
  ///
  /// In pt, this message translates to:
  /// **'Foto'**
  String get photo;

  /// No description provided for @photoFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível obter a foto. Confirma as permissões e tenta de novo.'**
  String get photoFailed;

  /// No description provided for @photoRecovered.
  ///
  /// In pt, this message translates to:
  /// **'Recuperámos a foto que tinhas tirado.'**
  String get photoRecovered;

  /// No description provided for @finish.
  ///
  /// In pt, this message translates to:
  /// **'Concluir'**
  String get finish;

  /// No description provided for @finishNeedsPhoto.
  ///
  /// In pt, this message translates to:
  /// **'Adiciona uma foto para concluir.'**
  String get finishNeedsPhoto;

  /// No description provided for @doneOn.
  ///
  /// In pt, this message translates to:
  /// **'Concluído a {day}'**
  String doneOn(String day);

  /// No description provided for @reopen.
  ///
  /// In pt, this message translates to:
  /// **'Reabrir'**
  String get reopen;

  /// No description provided for @reopenTitle.
  ///
  /// In pt, this message translates to:
  /// **'Reabrir esta meta?'**
  String get reopenTitle;

  /// No description provided for @reopenBody.
  ///
  /// In pt, this message translates to:
  /// **'A foto é apagada e os pontos saem do total.'**
  String get reopenBody;

  /// No description provided for @changeImage.
  ///
  /// In pt, this message translates to:
  /// **'Trocar a imagem'**
  String get changeImage;

  /// No description provided for @eventDay.
  ///
  /// In pt, this message translates to:
  /// **'Data: {day}'**
  String eventDay(String day);

  /// No description provided for @addRace.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar prova'**
  String get addRace;

  /// No description provided for @raceName.
  ///
  /// In pt, this message translates to:
  /// **'Nome da prova'**
  String get raceName;

  /// No description provided for @achievements.
  ///
  /// In pt, this message translates to:
  /// **'Conquistas'**
  String get achievements;

  /// No description provided for @achievementsIntro.
  ///
  /// In pt, this message translates to:
  /// **'Guarda aqui o que conseguiste e não estava nas metas. Não muda a percentagem do ano.'**
  String get achievementsIntro;

  /// No description provided for @addAchievement.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar conquista'**
  String get addAchievement;

  /// No description provided for @noAchievements.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não tens conquistas. Adiciona a primeira, mesmo que pareça pequena.'**
  String get noAchievements;

  /// No description provided for @achievementName.
  ///
  /// In pt, this message translates to:
  /// **'Nome da conquista'**
  String get achievementName;

  /// No description provided for @achievementDescription.
  ///
  /// In pt, this message translates to:
  /// **'Descrição'**
  String get achievementDescription;

  /// No description provided for @achievementNameError.
  ///
  /// In pt, this message translates to:
  /// **'Escreve o nome da conquista.'**
  String get achievementNameError;

  /// No description provided for @achievementPhotoError.
  ///
  /// In pt, this message translates to:
  /// **'Adiciona uma foto da conquista.'**
  String get achievementPhotoError;

  /// No description provided for @raceNameError.
  ///
  /// In pt, this message translates to:
  /// **'Escreve o nome da prova.'**
  String get raceNameError;

  /// No description provided for @place.
  ///
  /// In pt, this message translates to:
  /// **'Local'**
  String get place;

  /// No description provided for @distanceKm.
  ///
  /// In pt, this message translates to:
  /// **'Distância em km'**
  String get distanceKm;

  /// No description provided for @kmError.
  ///
  /// In pt, this message translates to:
  /// **'Escreve uma distância válida.'**
  String get kmError;

  /// No description provided for @tchacoCalendar.
  ///
  /// In pt, this message translates to:
  /// **'Ver calendário da Tchaco'**
  String get tchacoCalendar;

  /// No description provided for @noRaces.
  ///
  /// In pt, this message translates to:
  /// **'Adiciona a primeira prova. A Tchaco publica as datas no site.'**
  String get noRaces;

  /// No description provided for @raceNoPhoto.
  ///
  /// In pt, this message translates to:
  /// **'Sem foto, ainda não conta'**
  String get raceNoPhoto;

  /// No description provided for @raceShort.
  ///
  /// In pt, this message translates to:
  /// **'Menos de 5 km, não conta'**
  String get raceShort;

  /// No description provided for @raceCounts.
  ///
  /// In pt, this message translates to:
  /// **'Conta para {month}'**
  String raceCounts(String month);

  /// No description provided for @kmValue.
  ///
  /// In pt, this message translates to:
  /// **'{n} km'**
  String kmValue(String n);

  /// No description provided for @dDance.
  ///
  /// In pt, this message translates to:
  /// **'Dancei'**
  String get dDance;

  /// No description provided for @dGym.
  ///
  /// In pt, this message translates to:
  /// **'Fui ao ginásio'**
  String get dGym;

  /// No description provided for @dEnglish.
  ///
  /// In pt, this message translates to:
  /// **'Estudei inglês'**
  String get dEnglish;

  /// No description provided for @dClothing.
  ///
  /// In pt, this message translates to:
  /// **'Comprei roupa'**
  String get dClothing;

  /// No description provided for @dSaidNo.
  ///
  /// In pt, this message translates to:
  /// **'Disse não'**
  String get dSaidNo;

  /// No description provided for @dCommunication.
  ///
  /// In pt, this message translates to:
  /// **'Comuniquei bem'**
  String get dCommunication;

  /// No description provided for @dRun.
  ///
  /// In pt, this message translates to:
  /// **'Corri'**
  String get dRun;

  /// No description provided for @dOther.
  ///
  /// In pt, this message translates to:
  /// **'Outro'**
  String get dOther;

  /// No description provided for @diaryQuestion.
  ///
  /// In pt, this message translates to:
  /// **'O que fizeste?'**
  String get diaryQuestion;

  /// No description provided for @hintDance.
  ///
  /// In pt, this message translates to:
  /// **'Que dança? Por exemplo, kizomba'**
  String get hintDance;

  /// No description provided for @hintSaidNo.
  ///
  /// In pt, this message translates to:
  /// **'A que disseste não?'**
  String get hintSaidNo;

  /// No description provided for @hintCommunication.
  ///
  /// In pt, this message translates to:
  /// **'O que aprendeste ou usaste?'**
  String get hintCommunication;

  /// No description provided for @hintClothing.
  ///
  /// In pt, this message translates to:
  /// **'O que compraste?'**
  String get hintClothing;

  /// No description provided for @hintEnglish.
  ///
  /// In pt, this message translates to:
  /// **'O que estudaste?'**
  String get hintEnglish;

  /// No description provided for @hintText.
  ///
  /// In pt, this message translates to:
  /// **'Escreve o que aconteceu'**
  String get hintText;

  /// No description provided for @diaryEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não há registos. Toca num botão acima quando fizeres algo. Dias vazios não tiram pontos.'**
  String get diaryEmpty;

  /// No description provided for @clothingType.
  ///
  /// In pt, this message translates to:
  /// **'Tipo de peça'**
  String get clothingType;

  /// No description provided for @cShirt.
  ///
  /// In pt, this message translates to:
  /// **'Camisa'**
  String get cShirt;

  /// No description provided for @cTrousers.
  ///
  /// In pt, this message translates to:
  /// **'Calças'**
  String get cTrousers;

  /// No description provided for @cShoes.
  ///
  /// In pt, this message translates to:
  /// **'Sapatos'**
  String get cShoes;

  /// No description provided for @cJacket.
  ///
  /// In pt, this message translates to:
  /// **'Casaco'**
  String get cJacket;

  /// No description provided for @cOther.
  ///
  /// In pt, this message translates to:
  /// **'Outro'**
  String get cOther;

  /// No description provided for @quality.
  ///
  /// In pt, this message translates to:
  /// **'Nota da peça'**
  String get quality;

  /// No description provided for @outOfTen.
  ///
  /// In pt, this message translates to:
  /// **'{n}/10'**
  String outOfTen(String n);

  /// No description provided for @quarterReviewTitle.
  ///
  /// In pt, this message translates to:
  /// **'Avaliação do {quarter}'**
  String quarterReviewTitle(String quarter);

  /// No description provided for @quarterIntro.
  ///
  /// In pt, this message translates to:
  /// **'Lê o que registaste e dá a tua percentagem.'**
  String get quarterIntro;

  /// No description provided for @recordsCount.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =0{Sem registos} =1{1 registo} other{{n} registos}}'**
  String recordsCount(int n);

  /// No description provided for @clothingSummary.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =1{1 peça} other{{n} peças}}, nota média {avg}'**
  String clothingSummary(int n, String avg);

  /// No description provided for @quarterNotYet.
  ///
  /// In pt, this message translates to:
  /// **'Podes avaliar a partir de {day}.'**
  String quarterNotYet(String day);

  /// No description provided for @alsoReview.
  ///
  /// In pt, this message translates to:
  /// **'Avalia também'**
  String get alsoReview;

  /// No description provided for @tasks.
  ///
  /// In pt, this message translates to:
  /// **'Tarefas'**
  String get tasks;

  /// No description provided for @newTask.
  ///
  /// In pt, this message translates to:
  /// **'Nova tarefa'**
  String get newTask;

  /// No description provided for @taskText.
  ///
  /// In pt, this message translates to:
  /// **'O que vais fazer?'**
  String get taskText;

  /// No description provided for @taskError.
  ///
  /// In pt, this message translates to:
  /// **'Escreve a tarefa.'**
  String get taskError;

  /// No description provided for @taskGoal.
  ///
  /// In pt, this message translates to:
  /// **'Meta ligada'**
  String get taskGoal;

  /// No description provided for @noGoal.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma'**
  String get noGoal;

  /// No description provided for @habits.
  ///
  /// In pt, this message translates to:
  /// **'Hábitos'**
  String get habits;

  /// No description provided for @previousWeek.
  ///
  /// In pt, this message translates to:
  /// **'Semana anterior'**
  String get previousWeek;

  /// No description provided for @nextWeek.
  ///
  /// In pt, this message translates to:
  /// **'Semana seguinte'**
  String get nextWeek;

  /// No description provided for @noTasks.
  ///
  /// In pt, this message translates to:
  /// **'Sem tarefas'**
  String get noTasks;

  /// No description provided for @addTaskOn.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar tarefa a {day}'**
  String addTaskOn(String day);

  /// No description provided for @markHabit.
  ///
  /// In pt, this message translates to:
  /// **'{habit}, {day}'**
  String markHabit(String habit, String day);

  /// No description provided for @timelineEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nada marcado'**
  String get timelineEmpty;

  /// No description provided for @finalSentence.
  ///
  /// In pt, this message translates to:
  /// **'Realizaste {n} do que prometeste para 2027.'**
  String finalSentence(String n);

  /// No description provided for @soFar.
  ///
  /// In pt, this message translates to:
  /// **'Até hoje'**
  String get soFar;

  /// No description provided for @quarters.
  ///
  /// In pt, this message translates to:
  /// **'Trimestres'**
  String get quarters;

  /// No description provided for @weights.
  ///
  /// In pt, this message translates to:
  /// **'Pesos das metas'**
  String get weights;

  /// No description provided for @weightsHelp.
  ///
  /// In pt, this message translates to:
  /// **'A soma tem de dar 100%.'**
  String get weightsHelp;

  /// No description provided for @weightsMissing.
  ///
  /// In pt, this message translates to:
  /// **'Falta {n}'**
  String weightsMissing(String n);

  /// No description provided for @weightsOver.
  ///
  /// In pt, this message translates to:
  /// **'Sobra {n}'**
  String weightsOver(String n);

  /// No description provided for @weightsOk.
  ///
  /// In pt, this message translates to:
  /// **'Soma 100%'**
  String get weightsOk;

  /// No description provided for @weightError.
  ///
  /// In pt, this message translates to:
  /// **'Escreve um número entre 0 e 100.'**
  String get weightError;

  /// No description provided for @dates.
  ///
  /// In pt, this message translates to:
  /// **'Datas e nomes'**
  String get dates;

  /// No description provided for @goalName.
  ///
  /// In pt, this message translates to:
  /// **'Nome da meta'**
  String get goalName;

  /// No description provided for @startDate.
  ///
  /// In pt, this message translates to:
  /// **'Início'**
  String get startDate;

  /// No description provided for @dueDate.
  ///
  /// In pt, this message translates to:
  /// **'Data'**
  String get dueDate;

  /// No description provided for @language.
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get language;

  /// No description provided for @appearance.
  ///
  /// In pt, this message translates to:
  /// **'Cor'**
  String get appearance;

  /// No description provided for @themeBlue.
  ///
  /// In pt, this message translates to:
  /// **'Azul'**
  String get themeBlue;

  /// No description provided for @themeGreen.
  ///
  /// In pt, this message translates to:
  /// **'Verde'**
  String get themeGreen;

  /// No description provided for @themeSand.
  ///
  /// In pt, this message translates to:
  /// **'Areia'**
  String get themeSand;

  /// No description provided for @themeEmber.
  ///
  /// In pt, this message translates to:
  /// **'Brasa'**
  String get themeEmber;

  /// No description provided for @themeGraphite.
  ///
  /// In pt, this message translates to:
  /// **'Grafite'**
  String get themeGraphite;

  /// No description provided for @notifications.
  ///
  /// In pt, this message translates to:
  /// **'Notificações'**
  String get notifications;

  /// No description provided for @notifOn.
  ///
  /// In pt, this message translates to:
  /// **'Autorizadas'**
  String get notifOn;

  /// No description provided for @notifOff.
  ///
  /// In pt, this message translates to:
  /// **'Bloqueadas. Toca para autorizar.'**
  String get notifOff;

  /// No description provided for @notifTest.
  ///
  /// In pt, this message translates to:
  /// **'Enviar notificação de teste'**
  String get notifTest;

  /// No description provided for @notifTestTitle.
  ///
  /// In pt, this message translates to:
  /// **'As notificações funcionam'**
  String get notifTestTitle;

  /// No description provided for @notifTestBody.
  ///
  /// In pt, this message translates to:
  /// **'É assim que o Meu 2027 te vai lembrar.'**
  String get notifTestBody;

  /// No description provided for @notifHelpTitle.
  ///
  /// In pt, this message translates to:
  /// **'Os avisos chegam atrasados?'**
  String get notifHelpTitle;

  /// No description provided for @notifHelpBody.
  ///
  /// In pt, this message translates to:
  /// **'Alguns telemóveis param as apps para poupar bateria. Nas definições do telemóvel, abre Aplicações, Meu 2027, Bateria e escolhe Sem restrições. Se estiverem bloqueadas, abre Aplicações, Meu 2027, Notificações e autoriza.'**
  String get notifHelpBody;

  /// No description provided for @morningTime.
  ///
  /// In pt, this message translates to:
  /// **'Eventos e prazos'**
  String get morningTime;

  /// No description provided for @eveningTime.
  ///
  /// In pt, this message translates to:
  /// **'Relatórios e avaliações'**
  String get eveningTime;

  /// No description provided for @kDated.
  ///
  /// In pt, this message translates to:
  /// **'Eventos, filmes e prazos'**
  String get kDated;

  /// No description provided for @kBook.
  ///
  /// In pt, this message translates to:
  /// **'Livros'**
  String get kBook;

  /// No description provided for @kGrade.
  ///
  /// In pt, this message translates to:
  /// **'Notas das cadeiras'**
  String get kGrade;

  /// No description provided for @kReport.
  ///
  /// In pt, this message translates to:
  /// **'Relatório de 3 em 3 dias'**
  String get kReport;

  /// No description provided for @kQuarter.
  ///
  /// In pt, this message translates to:
  /// **'Avaliação trimestral'**
  String get kQuarter;

  /// No description provided for @kWeight.
  ///
  /// In pt, this message translates to:
  /// **'Fecho do peso do mês'**
  String get kWeight;

  /// No description provided for @kRace.
  ///
  /// In pt, this message translates to:
  /// **'Corridas'**
  String get kRace;

  /// No description provided for @kInterview.
  ///
  /// In pt, this message translates to:
  /// **'Entrevistas'**
  String get kInterview;

  /// No description provided for @kBackup.
  ///
  /// In pt, this message translates to:
  /// **'Cópia de segurança'**
  String get kBackup;

  /// No description provided for @backup.
  ///
  /// In pt, this message translates to:
  /// **'Cópia de segurança'**
  String get backup;

  /// No description provided for @backupExport.
  ///
  /// In pt, this message translates to:
  /// **'Exportar cópia'**
  String get backupExport;

  /// No description provided for @backupExportHelp.
  ///
  /// In pt, this message translates to:
  /// **'Guarda tudo num ficheiro, com as fotos. Envia-o para o teu email ou Drive.'**
  String get backupExportHelp;

  /// No description provided for @backupImport.
  ///
  /// In pt, this message translates to:
  /// **'Importar cópia'**
  String get backupImport;

  /// No description provided for @backupImportHelp.
  ///
  /// In pt, this message translates to:
  /// **'Substitui tudo o que está na app.'**
  String get backupImportHelp;

  /// No description provided for @importTitle.
  ///
  /// In pt, this message translates to:
  /// **'Substituir os dados atuais?'**
  String get importTitle;

  /// No description provided for @importBody.
  ///
  /// In pt, this message translates to:
  /// **'Os registos e as fotos que estão agora na app são trocados pelos da cópia.'**
  String get importBody;

  /// No description provided for @importDo.
  ///
  /// In pt, this message translates to:
  /// **'Substituir'**
  String get importDo;

  /// No description provided for @importDone.
  ///
  /// In pt, this message translates to:
  /// **'Cópia restaurada'**
  String get importDone;

  /// No description provided for @importBad.
  ///
  /// In pt, this message translates to:
  /// **'Este ficheiro não é uma cópia válida do Meu 2027. Os teus dados não mudaram.'**
  String get importBad;

  /// No description provided for @exportFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível criar a cópia. Verifica o espaço livre no telemóvel.'**
  String get exportFailed;

  /// No description provided for @dataBroken.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível ler os teus dados'**
  String get dataBroken;

  /// No description provided for @dataBrokenBody.
  ///
  /// In pt, this message translates to:
  /// **'Os ficheiros continuam no telemóvel e não foram alterados. Importa a tua última cópia de segurança para continuar.'**
  String get dataBrokenBody;

  /// No description provided for @nMonthTitle.
  ///
  /// In pt, this message translates to:
  /// **'Falta 1 mês: {name}'**
  String nMonthTitle(String name);

  /// No description provided for @nMonthBody.
  ///
  /// In pt, this message translates to:
  /// **'É a {day}.'**
  String nMonthBody(String day);

  /// No description provided for @nHalfTitle.
  ///
  /// In pt, this message translates to:
  /// **'Faltam 15 dias: {name}'**
  String nHalfTitle(String name);

  /// No description provided for @nHalfBody.
  ///
  /// In pt, this message translates to:
  /// **'É a {day}. Está tudo preparado?'**
  String nHalfBody(String day);

  /// No description provided for @nTodayTitle.
  ///
  /// In pt, this message translates to:
  /// **'Hoje: {name}'**
  String nTodayTitle(String name);

  /// No description provided for @nTodayBody.
  ///
  /// In pt, this message translates to:
  /// **'Quando terminares, regista na app.'**
  String get nTodayBody;

  /// No description provided for @nBookSoonTitle.
  ///
  /// In pt, this message translates to:
  /// **'Daqui a 15 dias: {name}'**
  String nBookSoonTitle(String name);

  /// No description provided for @nBookSoonBody.
  ///
  /// In pt, this message translates to:
  /// **'Já tens o livro?'**
  String get nBookSoonBody;

  /// No description provided for @nBookStartsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Começa hoje: {name}'**
  String nBookStartsTitle(String name);

  /// No description provided for @nBookStartsBody.
  ///
  /// In pt, this message translates to:
  /// **'Abre a primeira página.'**
  String get nBookStartsBody;

  /// No description provided for @nBookEndingTitle.
  ///
  /// In pt, this message translates to:
  /// **'15 dias para acabar: {name}'**
  String nBookEndingTitle(String name);

  /// No description provided for @nBookEndingBody.
  ///
  /// In pt, this message translates to:
  /// **'Atualiza as páginas que já leste.'**
  String get nBookEndingBody;

  /// No description provided for @nGradeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Já saiu a nota de {name}?'**
  String nGradeTitle(String name);

  /// No description provided for @nGradeBody.
  ///
  /// In pt, this message translates to:
  /// **'Regista-a na app.'**
  String get nGradeBody;

  /// No description provided for @nReportTitle.
  ///
  /// In pt, this message translates to:
  /// **'O que fizeste nestes dias?'**
  String get nReportTitle;

  /// No description provided for @nReportBody.
  ///
  /// In pt, this message translates to:
  /// **'Regista os teus hábitos e o diário.'**
  String get nReportBody;

  /// No description provided for @nQuarterTitle.
  ///
  /// In pt, this message translates to:
  /// **'Fim do trimestre'**
  String get nQuarterTitle;

  /// No description provided for @nQuarterBody.
  ///
  /// In pt, this message translates to:
  /// **'Avalia o TCC, o inglês e as tuas competências.'**
  String get nQuarterBody;

  /// No description provided for @nWeightTitle.
  ///
  /// In pt, this message translates to:
  /// **'Com quantos quilos fechas o mês?'**
  String get nWeightTitle;

  /// No description provided for @nWeightBody.
  ///
  /// In pt, this message translates to:
  /// **'Regista o peso de hoje.'**
  String get nWeightBody;

  /// No description provided for @nRaceTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ainda sem corrida este mês'**
  String get nRaceTitle;

  /// No description provided for @nRaceBody.
  ///
  /// In pt, this message translates to:
  /// **'Vê o calendário da Tchaco.'**
  String get nRaceBody;

  /// No description provided for @nIvTomorrowTitle.
  ///
  /// In pt, this message translates to:
  /// **'Entrevista amanhã: {name}'**
  String nIvTomorrowTitle(String name);

  /// No description provided for @nIvTomorrowBody.
  ///
  /// In pt, this message translates to:
  /// **'Prepara-te e descansa bem.'**
  String get nIvTomorrowBody;

  /// No description provided for @nIvTodayTitle.
  ///
  /// In pt, this message translates to:
  /// **'Entrevista hoje: {name}'**
  String nIvTodayTitle(String name);

  /// No description provided for @nIvTodayBody.
  ///
  /// In pt, this message translates to:
  /// **'Depois regista como correu.'**
  String get nIvTodayBody;

  /// No description provided for @nIvAnswerTitle.
  ///
  /// In pt, this message translates to:
  /// **'Já tiveste resposta de {name}?'**
  String nIvAnswerTitle(String name);

  /// No description provided for @nIvAnswerBody.
  ///
  /// In pt, this message translates to:
  /// **'Atualiza o estado da entrevista.'**
  String get nIvAnswerBody;

  /// No description provided for @nBackupTitle.
  ///
  /// In pt, this message translates to:
  /// **'Guarda uma cópia do teu ano'**
  String get nBackupTitle;

  /// No description provided for @nBackupBody.
  ///
  /// In pt, this message translates to:
  /// **'Exporta-a nas Definições.'**
  String get nBackupBody;

  /// No description provided for @water.
  ///
  /// In pt, this message translates to:
  /// **'Água'**
  String get water;

  /// No description provided for @waterNone.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não registaste água hoje.'**
  String get waterNone;

  /// No description provided for @waterType.
  ///
  /// In pt, this message translates to:
  /// **'Escrever os litros'**
  String get waterType;

  /// No description provided for @waterLitres.
  ///
  /// In pt, this message translates to:
  /// **'Litros de água'**
  String get waterLitres;

  /// No description provided for @waterError.
  ///
  /// In pt, this message translates to:
  /// **'Escreve os litros, por exemplo 1,5. O máximo é 20.'**
  String get waterError;

  /// No description provided for @kWater.
  ///
  /// In pt, this message translates to:
  /// **'Água, às 20:30'**
  String get kWater;

  /// No description provided for @nWaterTitle.
  ///
  /// In pt, this message translates to:
  /// **'Quanta água bebeste hoje?'**
  String get nWaterTitle;

  /// No description provided for @nWaterBody.
  ///
  /// In pt, this message translates to:
  /// **'Regista os litros do dia.'**
  String get nWaterBody;

  /// No description provided for @litres.
  ///
  /// In pt, this message translates to:
  /// **'{n} L'**
  String litres(String n);

  /// No description provided for @challenges.
  ///
  /// In pt, this message translates to:
  /// **'Desafios'**
  String get challenges;

  /// No description provided for @challengesIntro.
  ///
  /// In pt, this message translates to:
  /// **'Escolhe algo para cumprires todos os dias durante um tempo. Às 21h a app pergunta se cumpriste. Não dá pontos.'**
  String get challengesIntro;

  /// No description provided for @newChallenge.
  ///
  /// In pt, this message translates to:
  /// **'Novo desafio'**
  String get newChallenge;

  /// No description provided for @noChallenges.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não tens desafios. Por exemplo: 30 dias sem açúcar.'**
  String get noChallenges;

  /// No description provided for @challengesOver.
  ///
  /// In pt, this message translates to:
  /// **'Terminados'**
  String get challengesOver;

  /// No description provided for @challengeName.
  ///
  /// In pt, this message translates to:
  /// **'O que queres cumprir?'**
  String get challengeName;

  /// No description provided for @challengeNameHelp.
  ///
  /// In pt, this message translates to:
  /// **'Por exemplo: não comer açúcar'**
  String get challengeNameHelp;

  /// No description provided for @challengeNameError.
  ///
  /// In pt, this message translates to:
  /// **'Escreve o nome do desafio.'**
  String get challengeNameError;

  /// No description provided for @challengeLength.
  ///
  /// In pt, this message translates to:
  /// **'Duração'**
  String get challengeLength;

  /// No description provided for @challengeByDays.
  ///
  /// In pt, this message translates to:
  /// **'Número de dias'**
  String get challengeByDays;

  /// No description provided for @challengeByDate.
  ///
  /// In pt, this message translates to:
  /// **'Até uma data'**
  String get challengeByDate;

  /// No description provided for @challengeHowMany.
  ///
  /// In pt, this message translates to:
  /// **'Quantos dias?'**
  String get challengeHowMany;

  /// No description provided for @challengeDaysError.
  ///
  /// In pt, this message translates to:
  /// **'Escreve quantos dias, a partir de 1.'**
  String get challengeDaysError;

  /// No description provided for @challengeEnd.
  ///
  /// In pt, this message translates to:
  /// **'Fim'**
  String get challengeEnd;

  /// No description provided for @challengeEndError.
  ///
  /// In pt, this message translates to:
  /// **'O desafio tem de acabar até 31 de dezembro de 2027.'**
  String get challengeEndError;

  /// No description provided for @challengeEnds.
  ///
  /// In pt, this message translates to:
  /// **'Acaba a {day}'**
  String challengeEnds(String day);

  /// No description provided for @challengeStarts.
  ///
  /// In pt, this message translates to:
  /// **'Começa a {day}'**
  String challengeStarts(String day);

  /// No description provided for @challengePeriod.
  ///
  /// In pt, this message translates to:
  /// **'De {from} a {to}'**
  String challengePeriod(String from, String to);

  /// No description provided for @challengeDay.
  ///
  /// In pt, this message translates to:
  /// **'Dia {n} de {total}'**
  String challengeDay(int n, int total);

  /// No description provided for @challengeKeptOf.
  ///
  /// In pt, this message translates to:
  /// **'Cumpriste {n} de {total} dias'**
  String challengeKeptOf(int n, int total);

  /// No description provided for @challengeToAnswer.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =1{Falta responder a 1 dia} other{Falta responder a {n} dias}}'**
  String challengeToAnswer(int n);

  /// No description provided for @challengeBest.
  ///
  /// In pt, this message translates to:
  /// **'Melhor sequência: {days}'**
  String challengeBest(String days);

  /// No description provided for @challengeToday.
  ///
  /// In pt, this message translates to:
  /// **'Hoje cumpriste?'**
  String get challengeToday;

  /// No description provided for @challengeYesterday.
  ///
  /// In pt, this message translates to:
  /// **'Ontem cumpriste?'**
  String get challengeYesterday;

  /// No description provided for @challengeThatDay.
  ///
  /// In pt, this message translates to:
  /// **'Cumpriste neste dia?'**
  String get challengeThatDay;

  /// No description provided for @challengeAnswerError.
  ///
  /// In pt, this message translates to:
  /// **'Escolhe Sim ou Não.'**
  String get challengeAnswerError;

  /// No description provided for @challengeDays.
  ///
  /// In pt, this message translates to:
  /// **'Dia a dia'**
  String get challengeDays;

  /// No description provided for @challengeOutside.
  ///
  /// In pt, this message translates to:
  /// **'Fora do desafio'**
  String get challengeOutside;

  /// No description provided for @challengeNoAnswer.
  ///
  /// In pt, this message translates to:
  /// **'Sem resposta'**
  String get challengeNoAnswer;

  /// No description provided for @challengeCalendarHelp.
  ///
  /// In pt, this message translates to:
  /// **'Toca num dia para responder ou corrigir.'**
  String get challengeCalendarHelp;

  /// No description provided for @challengeKept.
  ///
  /// In pt, this message translates to:
  /// **'Cumpriste o desafio!'**
  String get challengeKept;

  /// No description provided for @challengeMissed.
  ///
  /// In pt, this message translates to:
  /// **'Não cumpriste todos os dias'**
  String get challengeMissed;

  /// No description provided for @challengeContinue.
  ///
  /// In pt, this message translates to:
  /// **'Queres continuar?'**
  String get challengeContinue;

  /// No description provided for @challengeMoreDays.
  ///
  /// In pt, this message translates to:
  /// **'+{n} dias'**
  String challengeMoreDays(int n);

  /// No description provided for @challengeMoreMonth.
  ///
  /// In pt, this message translates to:
  /// **'+1 mês'**
  String get challengeMoreMonth;

  /// No description provided for @challengePickDate.
  ///
  /// In pt, this message translates to:
  /// **'Escolher data'**
  String get challengePickDate;

  /// No description provided for @kChallenge.
  ///
  /// In pt, this message translates to:
  /// **'Desafios, às 21:00'**
  String get kChallenge;

  /// No description provided for @nChallengeAskTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cumpriste hoje? {name}'**
  String nChallengeAskTitle(String name);

  /// No description provided for @nChallengeAskBody.
  ///
  /// In pt, this message translates to:
  /// **'Responde Sim ou Não para registar a sequência.'**
  String get nChallengeAskBody;

  /// No description provided for @nChallengeKeptTitle.
  ///
  /// In pt, this message translates to:
  /// **'Conseguiste: {name}'**
  String nChallengeKeptTitle(String name);

  /// No description provided for @nChallengeKeptBody.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =1{Cumpriste o dia.} other{Cumpriste os {n} dias.}} Queres continuar por mais tempo?'**
  String nChallengeKeptBody(int n);

  /// No description provided for @nChallengeMissedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Terminou, mas não cumpriste tudo: {name}'**
  String nChallengeMissedTitle(String name);

  /// No description provided for @nChallengeMissedBody.
  ///
  /// In pt, this message translates to:
  /// **'Cumpriste {n} de {total} dias. Queres continuar por mais tempo?'**
  String nChallengeMissedBody(int n, int total);

  /// No description provided for @nChallengeOpenTitle.
  ///
  /// In pt, this message translates to:
  /// **'Terminou: {name}'**
  String nChallengeOpenTitle(String name);

  /// No description provided for @nChallengeOpenBody.
  ///
  /// In pt, this message translates to:
  /// **'Falta responder a {days} para saberes o resultado.'**
  String nChallengeOpenBody(String days);

  /// No description provided for @channelName.
  ///
  /// In pt, this message translates to:
  /// **'Lembretes'**
  String get channelName;
}

class _L10nDelegate extends LocalizationsDelegate<L10n> {
  const _L10nDelegate();

  @override
  Future<L10n> load(Locale locale) {
    return SynchronousFuture<L10n>(lookupL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_L10nDelegate old) => false;
}

L10n lookupL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return L10nEn();
    case 'pt':
      return L10nPt();
  }

  throw FlutterError(
    'L10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
