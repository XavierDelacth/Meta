// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class L10nPt extends L10n {
  L10nPt([String locale = 'pt']) : super(locale);

  @override
  String get home => 'Início';

  @override
  String get goals => 'Metas';

  @override
  String get diary => 'Diário';

  @override
  String get week => 'Semana';

  @override
  String get more => 'Mais';

  @override
  String get timeline => 'Cronograma';

  @override
  String get balance => 'Balanço';

  @override
  String get settings => 'Definições';

  @override
  String get save => 'Guardar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Apagar';

  @override
  String get edit => 'Editar';

  @override
  String get add => 'Adicionar';

  @override
  String get close => 'Fechar';

  @override
  String get yes => 'Sim';

  @override
  String get no => 'Não';

  @override
  String get saved => 'Guardado';

  @override
  String get deleted => 'Apagado';

  @override
  String optional(String label) {
    return '$label (opcional)';
  }

  @override
  String get deleteTitle => 'Apagar este registo?';

  @override
  String get deleteBody => 'Não é possível recuperá-lo depois.';

  @override
  String get yearClosed =>
      '2027 está fechado. Já não é possível alterar registos.';

  @override
  String get saveFailed =>
      'A última alteração não ficou guardada. Verifica o espaço livre no telemóvel.';

  @override
  String quarterName(int n) {
    return '$n.º trimestre';
  }

  @override
  String daysLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Faltam $n dias',
      one: 'Falta 1 dia',
      zero: 'Último dia do ano',
    );
    return '$_temp0';
  }

  @override
  String startsIn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Faltam $n dias para começar',
      one: '2027 começa amanhã',
    );
    return '$_temp0';
  }

  @override
  String get yearOver => '2027 terminou';

  @override
  String get trackEarned => 'do que prometeste';

  @override
  String trackSemantics(String earned, String expected) {
    return '$earned realizado. Ritmo para hoje: $expected.';
  }

  @override
  String paceAhead(String n) {
    return '$n pontos à frente do ritmo';
  }

  @override
  String paceBehind(String n) {
    return '$n pontos atrás do ritmo';
  }

  @override
  String get paceOn => 'No ritmo certo';

  @override
  String paceMarker(String n) {
    return 'Onde devias estar hoje: $n';
  }

  @override
  String get today => 'Hoje';

  @override
  String get tomorrow => 'Amanhã';

  @override
  String inDays(int n) {
    return 'daqui a $n dias';
  }

  @override
  String get habitsStart => 'Os hábitos começam a contar a 1 de janeiro.';

  @override
  String get habitsEnded =>
      'Os hábitos de 2027 terminaram. Ainda podes marcar dias em falta na Semana.';

  @override
  String streakDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dias seguidos',
      one: '1 dia seguido',
      zero: 'Começa hoje',
    );
    return '$_temp0';
  }

  @override
  String get toAnswer => 'Para responder';

  @override
  String get nextUp => 'A seguir';

  @override
  String get nothingNext => 'Não há mais datas marcadas.';

  @override
  String get reqStartWeight => 'Qual é o teu peso inicial?';

  @override
  String get reqStartEnglish => 'Qual é o teu nível de inglês hoje?';

  @override
  String reqGrade(String course) {
    return 'Que nota tiveste a $course?';
  }

  @override
  String reqResitDate(String course) {
    return 'Quando é o recurso de $course?';
  }

  @override
  String reqExamPhoto(String course) {
    return 'Falta a foto de $course';
  }

  @override
  String reqMonthWeight(String month) {
    return 'Com quantos quilos fechaste $month?';
  }

  @override
  String reqQuarter(String quarter) {
    return 'Avalia o $quarter';
  }

  @override
  String reqInterviewAnswer(String company) {
    return 'Já tiveste resposta de $company?';
  }

  @override
  String reqJobStart(String company) {
    return 'Já começaste a trabalhar em $company?';
  }

  @override
  String get areaAcademic => 'Académicos';

  @override
  String get areaHealth => 'Saúde';

  @override
  String get areaSkills => 'Competências';

  @override
  String get areaSpiritual => 'Espiritual';

  @override
  String get areaWork => 'Profissional';

  @override
  String get areaCourses => 'Cursos';

  @override
  String get areaBooks => 'Livros';

  @override
  String get areaRunning => 'Corrida';

  @override
  String get areaGift => 'Presente';

  @override
  String get areaEvents => 'Eventos e filmes';

  @override
  String ofWeight(String earned, String weight) {
    return '$earned de $weight';
  }

  @override
  String get howItCounts => 'Como conta';

  @override
  String get countCourse =>
      'Com 9,5 ou mais e uma foto, ganhas o peso completo em qualquer fase.';

  @override
  String get countThesis =>
      'Média de TCC1 e TCC2 acima de 17: peso completo. Até lá, contam as avaliações de cada trimestre.';

  @override
  String get countWeight =>
      'Conta os quilos perdidos na última pesagem, a dividir por 40. Ginásio e cardio não dão pontos.';

  @override
  String get countEnglish =>
      'Os níveis entre o inicial e o B2 dividem o peso em partes iguais.';

  @override
  String get countQuarterly =>
      'Cada trimestre vale um quarto do peso. És tu que dás a percentagem.';

  @override
  String get countHabit =>
      'Cada dia marcado vale 1 de 365. Podes marcar dias passados.';

  @override
  String get countJob =>
      'O peso completo entra quando começares a trabalhar em 2027.';

  @override
  String get countPercent => 'Conta a percentagem do curso que já fizeste.';

  @override
  String get countBook => 'Conta as páginas lidas sobre o total.';

  @override
  String get countRace =>
      'Cada mês com uma prova de 5 km ou mais, e foto, vale 1 de 12.';

  @override
  String get countPhoto => 'Só fica concluído com uma foto.';

  @override
  String get examTitle => 'Exame';

  @override
  String get resitTitle => 'Recurso';

  @override
  String get specialTitle => 'Exame especial';

  @override
  String get grade => 'Nota';

  @override
  String get gradeHint => '0 a 20';

  @override
  String get gradeError => 'Escreve uma nota entre 0 e 20.';

  @override
  String gradeValue(String n) {
    return '$n valores';
  }

  @override
  String get notOutYet => 'Ainda não saiu';

  @override
  String askAgain(String day) {
    return 'Volto a perguntar a $day';
  }

  @override
  String get enterGrade => 'Inserir nota';

  @override
  String get resitDate => 'Data do recurso';

  @override
  String get photoMissing => 'Falta a foto';

  @override
  String get coursePassed => 'Eliminada';

  @override
  String get courseFailed => 'Não eliminada';

  @override
  String get coursePhotoHelp =>
      'Tira uma foto à pauta, por exemplo, para finalizar o registo.';

  @override
  String get secondPhoto => 'Segunda foto';

  @override
  String currentPhase(String phase) {
    return 'Fase atual: $phase';
  }

  @override
  String until(String day) {
    return 'até $day';
  }

  @override
  String from(String day) {
    return 'a partir de $day';
  }

  @override
  String get reviewAction => 'Avaliar';

  @override
  String get reviewOwn => 'Como acho que está';

  @override
  String get reviewTutor => 'Feedback do tutor';

  @override
  String get reviewProfessor => 'Feedback do professor de TCC2';

  @override
  String get noFeedback => 'Ainda sem feedback';

  @override
  String get comment => 'Comentário';

  @override
  String averageOf(String n) {
    return 'Média $n';
  }

  @override
  String get defence => 'Defesa';

  @override
  String defenceLocked(String courses) {
    return 'Para registares a defesa, falta eliminar: $courses.';
  }

  @override
  String get notDefended => 'Ainda não defendi o meu TCC';

  @override
  String get defended => 'Já defendi';

  @override
  String get planDefence => 'Marcar a data';

  @override
  String get notDefendedBody => 'A data e a nota da defesa são apagadas.';

  @override
  String get tcc2Ends => 'Fim do TCC2';

  @override
  String get thesisGrades => 'Notas finais';

  @override
  String get averageTitle => 'Média';

  @override
  String get phasesError => 'O TCC2 tem de acabar depois de começar.';

  @override
  String reqThesisGrade(String part) {
    return 'Que nota final tiveste a $part?';
  }

  @override
  String get tcc1Ends => 'Fim do TCC1';

  @override
  String get tcc2Starts => 'Início do TCC2';

  @override
  String get defenceDay => 'Dia da defesa';

  @override
  String thesisReviewTitle(String quarter) {
    return 'TCC, $quarter';
  }

  @override
  String get startWeight => 'Peso inicial';

  @override
  String get weightKg => 'Peso em kg';

  @override
  String get kgError => 'Escreve um peso válido, por exemplo 98,5.';

  @override
  String get addWeighIn => 'Registar peso';

  @override
  String get weightReason => 'Motivo';

  @override
  String get day => 'Dia';

  @override
  String get evolution => 'Evolução';

  @override
  String get planLine => 'Plano';

  @override
  String get realLine => 'Peso real';

  @override
  String get gymLegend => 'Ginásio';

  @override
  String get cardioLegend => 'Cardio';

  @override
  String gainedKg(String n) {
    return 'Ganhaste $n kg este mês';
  }

  @override
  String lostKg(String n) {
    return 'Perdeste $n kg este mês';
  }

  @override
  String get sameKg => 'O peso manteve-se este mês';

  @override
  String get totalLost => 'Total perdido';

  @override
  String get totalPlanned => 'Plano até agora';

  @override
  String toPlan(String n) {
    return 'Faltam $n kg para voltares ao plano';
  }

  @override
  String get aheadPlan => 'Estás dentro do plano';

  @override
  String kg(String n) {
    return '$n kg';
  }

  @override
  String get noWeights => 'Regista o teu peso para veres a evolução.';

  @override
  String get gymToday => 'Hoje fui ao ginásio';

  @override
  String get charts => 'Gráficos';

  @override
  String get openCharts => 'Ver gráficos';

  @override
  String get exercises => 'O que treinaste?';

  @override
  String get exLegs => 'Perna';

  @override
  String get exChest => 'Peito';

  @override
  String get exTriceps => 'Tríceps';

  @override
  String get exBiceps => 'Bíceps';

  @override
  String get exShoulders => 'Ombro';

  @override
  String get exBack => 'Costas';

  @override
  String get exAbs => 'Abdómen';

  @override
  String get cardioTime => 'Quanto tempo?';

  @override
  String get customTime => 'Outro tempo';

  @override
  String get cardioError => 'Escreve os minutos de cardio.';

  @override
  String get chartWeight => 'Peso';

  @override
  String get chartGym => 'Dias de ginásio';

  @override
  String get chartCardio => 'Tempo de cardio';

  @override
  String get chartExercises => 'Exercícios mais feitos';

  @override
  String get noCardio => 'Ainda não há cardio com minutos registados.';

  @override
  String get noExercises =>
      'Escolhe os exercícios quando registares o ginásio.';

  @override
  String cardioFor(String n) {
    return 'cardio $n';
  }

  @override
  String inYear(String n) {
    return '$n em 2027';
  }

  @override
  String daysCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String get didCardio => 'Fizeste cardio?';

  @override
  String gymDaysMonth(String cardio, String gym) {
    return 'Dias de ginásio: $gym. Com cardio: $cardio.';
  }

  @override
  String get gymWithCardio => 'Ginásio com cardio';

  @override
  String get gymNoCardio => 'Ginásio sem cardio';

  @override
  String get noGym => 'Sem ginásio';

  @override
  String get weighIns => 'Pesagens';

  @override
  String get englishStart => 'Nível inicial';

  @override
  String get englishLevel => 'Nível atual';

  @override
  String get levelA0 => 'A começar';

  @override
  String get studiedToday => 'Hoje estudei inglês';

  @override
  String get usingEnglish => 'Tens usado o inglês?';

  @override
  String get usingHow => 'Em quê?';

  @override
  String get minutes => 'Minutos';

  @override
  String minutesValue(String n) {
    return '$n min';
  }

  @override
  String englishReviewTitle(String quarter) {
    return 'Inglês, $quarter';
  }

  @override
  String get notReviewed => 'Por avaliar';

  @override
  String get calledForInterview => 'Fui chamado para uma entrevista';

  @override
  String get interview => 'Entrevista';

  @override
  String get company => 'Empresa';

  @override
  String get companyError => 'Escreve o nome da empresa.';

  @override
  String get sectorBanking => 'Bancários';

  @override
  String get sectorAudit => 'Auditoria';

  @override
  String get sectorTelecom => 'Telecomunicações';

  @override
  String get sectorOil => 'Petrolífera';

  @override
  String get sectorMining => 'Minérios';

  @override
  String get sectorOther => 'Outro setor';

  @override
  String get sectorOwn => 'Qual é o setor?';

  @override
  String get sectorError => 'Escreve o setor.';

  @override
  String get sector => 'Setor';

  @override
  String get interviewDay => 'Dia da entrevista';

  @override
  String get howItWent => 'Como correu';

  @override
  String get notRated => 'Ainda sem nota';

  @override
  String get pendingList => 'Pendentes';

  @override
  String get acceptedList => 'Aceites';

  @override
  String get memoryList => 'Lembranças';

  @override
  String get accepted => 'Fui aceite';

  @override
  String get rejected => 'Não fui aceite';

  @override
  String get startedOn => 'Comecei no dia';

  @override
  String startedDay(String day) {
    return 'Começaste a $day';
  }

  @override
  String get setStart => 'Indicar o dia em que comecei';

  @override
  String get noInterviews =>
      'Quando fores chamado, regista aqui a empresa e como correu.';

  @override
  String get newBook => 'Comecei outro livro';

  @override
  String get bookName => 'Nome do livro';

  @override
  String get bookNameError => 'Escreve o nome do livro.';

  @override
  String get bookPhoto => 'Foto do livro';

  @override
  String get deleteBook => 'Apagar livro';

  @override
  String get deleteBookWeight =>
      'Primeiro passa o peso deste livro para 0% em Pesos das metas.';

  @override
  String get newCourse => 'Comecei outro curso';

  @override
  String get courseName => 'Nome do curso';

  @override
  String get courseLink => 'Link do curso';

  @override
  String get courseNameError => 'Escreve o nome do curso.';

  @override
  String get linkError => 'O link não parece certo. Copia-o do navegador.';

  @override
  String get newCourseHelp =>
      'Entra como extra e não mexe nos teus 100%. Se quiseres que conte, dá-lhe um peso em Definições, Pesos das metas.';

  @override
  String get extraGoal => 'Extra, não conta para os 100%';

  @override
  String get certificate => 'Foto do certificado';

  @override
  String get deleteCourse => 'Apagar curso';

  @override
  String get deleteCourseWeight =>
      'Primeiro passa o peso deste curso para 0% em Pesos das metas.';

  @override
  String get openCourse => 'Abrir o curso';

  @override
  String get percentDone => 'Percentagem concluída';

  @override
  String get linkFailed =>
      'Não foi possível abrir a página. Verifica a internet.';

  @override
  String pagesRead(String read, String total) {
    return '$read de $total páginas';
  }

  @override
  String get pages => 'Páginas lidas';

  @override
  String get totalPages => 'Total de páginas';

  @override
  String get setPages => 'Indicar páginas';

  @override
  String get pagesError =>
      'Indica o total de páginas. As lidas não podem passar dele.';

  @override
  String get lessPage => 'Menos uma página';

  @override
  String get morePage => 'Mais uma página';

  @override
  String get takePhoto => 'Tirar foto';

  @override
  String get fromGallery => 'Escolher da galeria';

  @override
  String get removePhoto => 'Remover foto';

  @override
  String get photo => 'Foto';

  @override
  String get photoFailed =>
      'Não foi possível obter a foto. Confirma as permissões e tenta de novo.';

  @override
  String get photoRecovered => 'Recuperámos a foto que tinhas tirado.';

  @override
  String get finish => 'Concluir';

  @override
  String get finishNeedsPhoto => 'Adiciona uma foto para concluir.';

  @override
  String doneOn(String day) {
    return 'Concluído a $day';
  }

  @override
  String get reopen => 'Reabrir';

  @override
  String get reopenTitle => 'Reabrir esta meta?';

  @override
  String get reopenBody => 'A foto é apagada e os pontos saem do total.';

  @override
  String get changeImage => 'Trocar a imagem';

  @override
  String eventDay(String day) {
    return 'Data: $day';
  }

  @override
  String get addRace => 'Adicionar prova';

  @override
  String get raceName => 'Nome da prova';

  @override
  String get achievements => 'Conquistas';

  @override
  String get achievementsIntro =>
      'Guarda aqui o que conseguiste e não estava nas metas. Não muda a percentagem do ano.';

  @override
  String get addAchievement => 'Adicionar conquista';

  @override
  String get noAchievements =>
      'Ainda não tens conquistas. Adiciona a primeira, mesmo que pareça pequena.';

  @override
  String get achievementName => 'Nome da conquista';

  @override
  String get achievementDescription => 'Descrição';

  @override
  String get achievementNameError => 'Escreve o nome da conquista.';

  @override
  String get achievementPhotoError => 'Adiciona uma foto da conquista.';

  @override
  String get raceNameError => 'Escreve o nome da prova.';

  @override
  String get place => 'Local';

  @override
  String get distanceKm => 'Distância em km';

  @override
  String get kmError => 'Escreve uma distância válida.';

  @override
  String get tchacoCalendar => 'Ver calendário da Tchaco';

  @override
  String get noRaces =>
      'Adiciona a primeira prova. A Tchaco publica as datas no site.';

  @override
  String get raceNoPhoto => 'Sem foto, ainda não conta';

  @override
  String get raceShort => 'Menos de 5 km, não conta';

  @override
  String raceCounts(String month) {
    return 'Conta para $month';
  }

  @override
  String kmValue(String n) {
    return '$n km';
  }

  @override
  String get dDance => 'Dancei';

  @override
  String get dGym => 'Fui ao ginásio';

  @override
  String get dEnglish => 'Estudei inglês';

  @override
  String get dClothing => 'Comprei roupa';

  @override
  String get dSaidNo => 'Disse não';

  @override
  String get dCommunication => 'Comuniquei bem';

  @override
  String get dRun => 'Corri';

  @override
  String get dOther => 'Outro';

  @override
  String get diaryQuestion => 'O que fizeste?';

  @override
  String get hintDance => 'Que dança? Por exemplo, kizomba';

  @override
  String get hintSaidNo => 'A que disseste não?';

  @override
  String get hintCommunication => 'O que aprendeste ou usaste?';

  @override
  String get hintClothing => 'O que compraste?';

  @override
  String get hintEnglish => 'O que estudaste?';

  @override
  String get hintText => 'Escreve o que aconteceu';

  @override
  String get diaryEmpty =>
      'Ainda não há registos. Toca num botão acima quando fizeres algo. Dias vazios não tiram pontos.';

  @override
  String get clothingType => 'Tipo de peça';

  @override
  String get cShirt => 'Camisa';

  @override
  String get cTrousers => 'Calças';

  @override
  String get cShoes => 'Sapatos';

  @override
  String get cJacket => 'Casaco';

  @override
  String get cOther => 'Outro';

  @override
  String get quality => 'Nota da peça';

  @override
  String outOfTen(String n) {
    return '$n/10';
  }

  @override
  String quarterReviewTitle(String quarter) {
    return 'Avaliação do $quarter';
  }

  @override
  String get quarterIntro => 'Lê o que registaste e dá a tua percentagem.';

  @override
  String recordsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n registos',
      one: '1 registo',
      zero: 'Sem registos',
    );
    return '$_temp0';
  }

  @override
  String clothingSummary(int n, String avg) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n peças',
      one: '1 peça',
    );
    return '$_temp0, nota média $avg';
  }

  @override
  String quarterNotYet(String day) {
    return 'Podes avaliar a partir de $day.';
  }

  @override
  String get alsoReview => 'Avalia também';

  @override
  String get tasks => 'Tarefas';

  @override
  String get newTask => 'Nova tarefa';

  @override
  String get taskText => 'O que vais fazer?';

  @override
  String get taskError => 'Escreve a tarefa.';

  @override
  String get taskGoal => 'Meta ligada';

  @override
  String get noGoal => 'Nenhuma';

  @override
  String get habits => 'Hábitos';

  @override
  String get previousWeek => 'Semana anterior';

  @override
  String get nextWeek => 'Semana seguinte';

  @override
  String get noTasks => 'Sem tarefas';

  @override
  String addTaskOn(String day) {
    return 'Adicionar tarefa a $day';
  }

  @override
  String markHabit(String habit, String day) {
    return '$habit, $day';
  }

  @override
  String get timelineEmpty => 'Nada marcado';

  @override
  String finalSentence(String n) {
    return 'Realizaste $n do que prometeste para 2027.';
  }

  @override
  String get soFar => 'Até hoje';

  @override
  String get quarters => 'Trimestres';

  @override
  String get weights => 'Pesos das metas';

  @override
  String get weightsHelp => 'A soma tem de dar 100%.';

  @override
  String weightsMissing(String n) {
    return 'Falta $n';
  }

  @override
  String weightsOver(String n) {
    return 'Sobra $n';
  }

  @override
  String get weightsOk => 'Soma 100%';

  @override
  String get weightError => 'Escreve um número entre 0 e 100.';

  @override
  String get dates => 'Datas e nomes';

  @override
  String get goalName => 'Nome da meta';

  @override
  String get startDate => 'Início';

  @override
  String get dueDate => 'Data';

  @override
  String get language => 'Idioma';

  @override
  String get appearance => 'Cor';

  @override
  String get themeBlue => 'Azul';

  @override
  String get themeGreen => 'Verde';

  @override
  String get themeSand => 'Areia';

  @override
  String get themeEmber => 'Brasa';

  @override
  String get themeGraphite => 'Grafite';

  @override
  String get notifications => 'Notificações';

  @override
  String get notifOn => 'Autorizadas';

  @override
  String get notifOff => 'Bloqueadas. Toca para autorizar.';

  @override
  String get notifTest => 'Enviar notificação de teste';

  @override
  String get notifTestTitle => 'As notificações funcionam';

  @override
  String get notifTestBody => 'É assim que o Meu 2027 te vai lembrar.';

  @override
  String get notifHelpTitle => 'Os avisos chegam atrasados?';

  @override
  String get notifHelpBody =>
      'Alguns telemóveis param as apps para poupar bateria. Nas definições do telemóvel, abre Aplicações, Meu 2027, Bateria e escolhe Sem restrições. Se estiverem bloqueadas, abre Aplicações, Meu 2027, Notificações e autoriza.';

  @override
  String get morningTime => 'Eventos e prazos';

  @override
  String get eveningTime => 'Relatórios e avaliações';

  @override
  String get kDated => 'Eventos, filmes e prazos';

  @override
  String get kBook => 'Livros';

  @override
  String get kGrade => 'Notas das cadeiras';

  @override
  String get kReport => 'Relatório de 3 em 3 dias';

  @override
  String get kQuarter => 'Avaliação trimestral';

  @override
  String get kWeight => 'Fecho do peso do mês';

  @override
  String get kRace => 'Corridas';

  @override
  String get kInterview => 'Entrevistas';

  @override
  String get kBackup => 'Cópia de segurança';

  @override
  String get backup => 'Cópia de segurança';

  @override
  String get backupExport => 'Exportar cópia';

  @override
  String get backupExportHelp =>
      'Guarda tudo num ficheiro, com as fotos. Envia-o para o teu email ou Drive.';

  @override
  String get backupImport => 'Importar cópia';

  @override
  String get backupImportHelp => 'Substitui tudo o que está na app.';

  @override
  String get importTitle => 'Substituir os dados atuais?';

  @override
  String get importBody =>
      'Os registos e as fotos que estão agora na app são trocados pelos da cópia.';

  @override
  String get importDo => 'Substituir';

  @override
  String get importDone => 'Cópia restaurada';

  @override
  String get importBad =>
      'Este ficheiro não é uma cópia válida do Meu 2027. Os teus dados não mudaram.';

  @override
  String get exportFailed =>
      'Não foi possível criar a cópia. Verifica o espaço livre no telemóvel.';

  @override
  String get dataBroken => 'Não foi possível ler os teus dados';

  @override
  String get dataBrokenBody =>
      'Os ficheiros continuam no telemóvel e não foram alterados. Importa a tua última cópia de segurança para continuar.';

  @override
  String nMonthTitle(String name) {
    return 'Falta 1 mês: $name';
  }

  @override
  String nMonthBody(String day) {
    return 'É a $day.';
  }

  @override
  String nHalfTitle(String name) {
    return 'Faltam 15 dias: $name';
  }

  @override
  String nHalfBody(String day) {
    return 'É a $day. Está tudo preparado?';
  }

  @override
  String nTodayTitle(String name) {
    return 'Hoje: $name';
  }

  @override
  String get nTodayBody => 'Quando terminares, regista na app.';

  @override
  String nBookSoonTitle(String name) {
    return 'Daqui a 15 dias: $name';
  }

  @override
  String get nBookSoonBody => 'Já tens o livro?';

  @override
  String nBookStartsTitle(String name) {
    return 'Começa hoje: $name';
  }

  @override
  String get nBookStartsBody => 'Abre a primeira página.';

  @override
  String nBookEndingTitle(String name) {
    return '15 dias para acabar: $name';
  }

  @override
  String get nBookEndingBody => 'Atualiza as páginas que já leste.';

  @override
  String nGradeTitle(String name) {
    return 'Já saiu a nota de $name?';
  }

  @override
  String get nGradeBody => 'Regista-a na app.';

  @override
  String get nReportTitle => 'O que fizeste nestes dias?';

  @override
  String get nReportBody => 'Regista os teus hábitos e o diário.';

  @override
  String get nQuarterTitle => 'Fim do trimestre';

  @override
  String get nQuarterBody => 'Avalia o TCC, o inglês e as tuas competências.';

  @override
  String get nWeightTitle => 'Com quantos quilos fechas o mês?';

  @override
  String get nWeightBody => 'Regista o peso de hoje.';

  @override
  String get nRaceTitle => 'Ainda sem corrida este mês';

  @override
  String get nRaceBody => 'Vê o calendário da Tchaco.';

  @override
  String nIvTomorrowTitle(String name) {
    return 'Entrevista amanhã: $name';
  }

  @override
  String get nIvTomorrowBody => 'Prepara-te e descansa bem.';

  @override
  String nIvTodayTitle(String name) {
    return 'Entrevista hoje: $name';
  }

  @override
  String get nIvTodayBody => 'Depois regista como correu.';

  @override
  String nIvAnswerTitle(String name) {
    return 'Já tiveste resposta de $name?';
  }

  @override
  String get nIvAnswerBody => 'Atualiza o estado da entrevista.';

  @override
  String get nBackupTitle => 'Guarda uma cópia do teu ano';

  @override
  String get nBackupBody => 'Exporta-a nas Definições.';

  @override
  String get water => 'Água';

  @override
  String get waterNone => 'Ainda não registaste água hoje.';

  @override
  String get waterType => 'Escrever os litros';

  @override
  String get waterLitres => 'Litros de água';

  @override
  String get waterError => 'Escreve os litros, por exemplo 1,5. O máximo é 20.';

  @override
  String get kWater => 'Água, às 20:30';

  @override
  String get nWaterTitle => 'Quanta água bebeste hoje?';

  @override
  String get nWaterBody => 'Regista os litros do dia.';

  @override
  String litres(String n) {
    return '$n L';
  }

  @override
  String get challenges => 'Desafios';

  @override
  String get challengesIntro =>
      'Escolhe algo para cumprires todos os dias durante um tempo. Às 21h a app pergunta se cumpriste. Não dá pontos.';

  @override
  String get newChallenge => 'Novo desafio';

  @override
  String get noChallenges =>
      'Ainda não tens desafios. Por exemplo: 30 dias sem açúcar.';

  @override
  String get challengesOver => 'Terminados';

  @override
  String get challengeName => 'O que queres cumprir?';

  @override
  String get challengeNameHelp => 'Por exemplo: não comer açúcar';

  @override
  String get challengeNameError => 'Escreve o nome do desafio.';

  @override
  String get challengeLength => 'Duração';

  @override
  String get challengeByDays => 'Número de dias';

  @override
  String get challengeByDate => 'Até uma data';

  @override
  String get challengeHowMany => 'Quantos dias?';

  @override
  String get challengeDaysError => 'Escreve quantos dias, a partir de 1.';

  @override
  String get challengeEnd => 'Fim';

  @override
  String get challengeEndError =>
      'O desafio tem de acabar até 31 de dezembro de 2027.';

  @override
  String challengeEnds(String day) {
    return 'Acaba a $day';
  }

  @override
  String challengeStarts(String day) {
    return 'Começa a $day';
  }

  @override
  String challengePeriod(String from, String to) {
    return 'De $from a $to';
  }

  @override
  String challengeDay(int n, int total) {
    return 'Dia $n de $total';
  }

  @override
  String challengeKeptOf(int n, int total) {
    return 'Cumpriste $n de $total dias';
  }

  @override
  String challengeToAnswer(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Falta responder a $n dias',
      one: 'Falta responder a 1 dia',
    );
    return '$_temp0';
  }

  @override
  String challengeBest(String days) {
    return 'Melhor sequência: $days';
  }

  @override
  String get challengeToday => 'Hoje cumpriste?';

  @override
  String get challengeYesterday => 'Ontem cumpriste?';

  @override
  String get challengeThatDay => 'Cumpriste neste dia?';

  @override
  String get challengeAnswerError => 'Escolhe Sim ou Não.';

  @override
  String get challengeDays => 'Dia a dia';

  @override
  String get challengeOutside => 'Fora do desafio';

  @override
  String get challengeNoAnswer => 'Sem resposta';

  @override
  String get challengeCalendarHelp =>
      'Toca num dia para responder ou corrigir.';

  @override
  String get challengeKept => 'Cumpriste o desafio!';

  @override
  String get challengeMissed => 'Não cumpriste todos os dias';

  @override
  String get challengeContinue => 'Queres continuar?';

  @override
  String challengeMoreDays(int n) {
    return '+$n dias';
  }

  @override
  String get challengeMoreMonth => '+1 mês';

  @override
  String get challengePickDate => 'Escolher data';

  @override
  String get kChallenge => 'Desafios, às 21:00';

  @override
  String nChallengeAskTitle(String name) {
    return 'Cumpriste hoje? $name';
  }

  @override
  String get nChallengeAskBody =>
      'Responde Sim ou Não para registar a sequência.';

  @override
  String nChallengeKeptTitle(String name) {
    return 'Conseguiste: $name';
  }

  @override
  String nChallengeKeptBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Cumpriste os $n dias.',
      one: 'Cumpriste o dia.',
    );
    return '$_temp0 Queres continuar por mais tempo?';
  }

  @override
  String nChallengeMissedTitle(String name) {
    return 'Terminou, mas não cumpriste tudo: $name';
  }

  @override
  String nChallengeMissedBody(int n, int total) {
    return 'Cumpriste $n de $total dias. Queres continuar por mais tempo?';
  }

  @override
  String nChallengeOpenTitle(String name) {
    return 'Terminou: $name';
  }

  @override
  String nChallengeOpenBody(String days) {
    return 'Falta responder a $days para saberes o resultado.';
  }

  @override
  String get channelName => 'Lembretes';
}
