# Cronograma 2027: desenho da app

Estado: aprovado pelo utilizador. Data: 31/12/2026.

Itens marcados com **[proposta]** foram decididos por mim e podem ser corrigidos.

## 1. Intenção

App pessoal, para uma só pessoa, com as metas de 2027. Cada meta tem um peso e todas somam 100%. No fim do ano, a app responde a uma pergunta: **que percentagem do que prometi foi realizada?**

**Objetivos**
- Ver a qualquer momento a percentagem já ganha.
- Registar em poucos toques, também em dias passados.
- Ser lembrado de tudo o que tem data.
- Funcionar sem internet.

**Fora do âmbito**
- Contas, login, servidor, Firebase, partilha com outras pessoas, iOS e web.

**O que seria um falhanço**
- Uma percentagem que não se consegue explicar.
- Um diário que pareça obrigação ou que tire pontos por dias vazios.
- Perder os registos do ano.

## 2. Pesos

| Área | Meta | Peso |
|---|---|---|
| Académicos (20) | Física 2 | 7 |
| | Física 1 | 7 |
| | TCC (avaliação trimestral; defesa com nota > 17) | 6 |
| Saúde (17) | Perder 40 kg | 17 |
| Competências (15) | Inglês B2 | 8 |
| | Comunicar Bem | 3 |
| | Dançar | 2 |
| | Dizer Não | 1 |
| | Vestir Bem | 1 |
| Espiritual (15) | Orar ao acordar | 5 |
| | Orar antes de dormir | 5 |
| | Ler 1 capítulo por dia | 5 |
| Profissional (12) | Trabalhar numa empresa grande | 12 |
| Cursos (9) | Excel + SQL + Power BI + IA (Udemy) | 5 |
| | Oracle Cloud Foundations | 4 |
| Livros (4) | 4 livros | 1 cada |
| Corrida (3) | 5 km por mês | 2 |
| | São Silvestre | 1 |
| Presente (3) | Computador para a mãe | 3 |
| Eventos e filmes (2) | Angotic, Angola Developer Summit, DevFest Luanda | 0,5 cada |
| | Spider-Man, Avengers: Secret Wars | 0,25 cada |
| **Total** | | **100** |

Os pesos são editáveis. A app só guarda alterações quando a soma é 100 e mostra quanto falta ou sobra.

## 3. Como cada meta ganha pontos

Pontos = peso × progresso (0 a 100%). O total do ano é a soma dos pontos.

### Cadeiras
- Fases: **exame → recurso → exame especial**. A fase seguinte só aparece se a nota anterior for inferior a 9,5.
- Nota de 9,5 ou mais em qualquer fase: cadeira eliminada.
- **Foto obrigatória para finalizar:** cada cadeira precisa de uma foto (por exemplo, da pauta). Os 7% só entram com a nota positiva e a foto. Pode juntar-se uma segunda foto, opcional. **[proposta: uma obrigatória por cadeira]**
- Com nota positiva e sem foto, a cadeira aparece como "Falta a foto" e fica nos pedidos pendentes do Início.
- A defesa do TCC desbloqueia com as duas notas positivas, mesmo que falte uma foto. **[proposta]**
- Menos de 9,5 no especial: 0%.
- Pedido da nota: Física 2 a 28/02 e Física 1 a 31/07.
- Recurso: a data é inserida quando a fase abre.
- Especial: exame em setembro; nota pedida de 30/09 a 15/10. Depois disso, pode ser inserida à mão.
- "Ainda não saiu" volta a perguntar 3 dias depois.

### TCC
- **Fases:** TCC1 até 28/02/2027 e TCC2 a partir de 01/03/2027. A app mostra a fase atual; as datas são editáveis.
- **Notas finais:** a app pergunta a nota de TCC1 a 28/02 e a de TCC2 a 31/07 (0 a 20); "Ainda não saiu" volta a perguntar 3 dias depois. A média das duas decide os pontos: acima de 17 dá os 6%; de 9,5 a 17, o maior valor entre 4,5% e o das avaliações. Se houver defesa em 2027, conta a melhor das duas notas. **[proposta]**
- **Avaliação trimestral:** a 31/03, 30/06, 30/09 e 31/12, a app avisa e pede três notas de 0 a 10: como acho que o TCC está, feedback do tutor e feedback do professor de TCC2. Há um comentário opcional.
- As notas do tutor e do professor podem ficar vazias se ainda não houve feedback. A nota do trimestre é a média das que foram dadas.
- Cada trimestre vale um quarto dos 6% (1,5%). Exemplo: média de 8 dá 1,2%. **[proposta]**
- **Defesa:** prevista para o fim de 2027 ou início de 2028. Só pode ser registada com as duas cadeiras eliminadas; as avaliações trimestrais nunca ficam bloqueadas.
- Opção **"Ainda não defendi o meu TCC"**: contam só as avaliações trimestrais. Uma defesa em 2028 não conta nem penaliza.
- Defendido em 2027 com nota acima de 17: 6% completos. Aprovado com 17 ou menos: o maior valor entre 4,5% e o das avaliações. **[proposta]**

### Peso corporal e ginásio
- No início de janeiro, insere-se o peso inicial. No último dia de cada mês, a app pergunta com quantos quilos o mês fechou. Pesagens extra são possíveis a qualquer momento.
- Se o peso subir, regista-se na mesma, com um motivo opcional. A app mostra os quilos ganhos e quanto falta para voltar ao plano.
- **Hoje fui ao ginásio:** regista o dia e pergunta logo **"Fizeste cardio?"** (sim ou não). Podem escolher-se um ou mais grupos treinados (perna, peito, tríceps, bíceps, ombro, costas, abdómen) e os minutos de cardio (10, 20, 30, 40, 45, 1 h ou outro tempo). Dias passados podem ser marcados.
- Calendário do mês com três estados: ginásio com cardio, ginásio sem cardio, sem ginásio. Mostra os totais de dias de ginásio e de cardio.
- **Gráficos (ecrã próprio):** minutos de cardio por mês, exercícios mais feitos no ano, gráfico do peso real contra o plano de 4 kg por mês, e gráfico mensal dos dias de ginásio e de cardio. Um resumo curto indica quilos perdidos ou ganhos no mês, total perdido e diferença para o plano.
- **Água:** litros bebidos por dia, com botões de +250 ml, +500 ml e +1 L ou o valor escrito. Mostra os últimos 7 dias; tocar num dia abre-o para preencher ou corrigir. Não dá pontos e não adia o lembrete do relatório.
- Ginásio e cardio não dão pontos: os 17% medem os quilos perdidos. **[proposta]**
- Progresso = kg perdidos na última pesagem ÷ 40, entre 0 e 100%. **[proposta]**
- Marcos: 4 kg por mês, de janeiro a outubro. Os marcos orientam, não dão pontos à parte.

### Hábitos espirituais
- Três marcações por dia. Progresso = dias marcados ÷ 365.
- Dias passados podem ser marcados.
- Vista semanal: uma linha por hábito e uma bolinha por dia; um toque marca ou desmarca. Setas mudam de semana. Dias futuros não podem ser marcados.
- **Dias seguidos** por hábito, só como motivação, sem efeito nos pontos. O dia de hoje por marcar não quebra a sequência; marcar um dia passado recalcula-a.

### Diário e nota trimestral
- Botões: Dancei, Fui ao ginásio, Estudei inglês, Comprei roupa, Disse não, Comuniquei bem, Corri, Outro. Cada registo tem data e texto.
- Roupa tem também tipo de peça e nota de 0 a 10.
- O diário é livre. Dias sem registo não têm efeito.
- No fim de cada trimestre, a app mostra os registos por tema e pede uma percentagem para Comunicar Bem, Dançar, Dizer Não e Vestir Bem. Cada trimestre vale um quarto do peso.
- O relatório de Vestir Bem mostra número de peças, tipos e nota média.

### Inglês
- **Hoje estudei inglês:** registo livre com data, texto e, se quiser, duração.
- De 3 em 3 meses, a app mostra os registos do período e pergunta como está o inglês: nível atual, se o tem usado e em quê.
- Indica-se o nível inicial; os níveis até B2 dividem os 8% em partes iguais. Os pontos mudam com o nível indicado em cada avaliação. **[proposta]**

### Emprego
- **Fui chamado para uma entrevista:** regista a empresa, o setor (Bancários, Auditoria, Telecomunicações, Petrolífera, Minérios ou outro escrito por ti), a data e, depois da entrevista, uma nota de 0 a 10 sobre como correu, com comentário opcional.
- Cada entrevista tem um estado: **Pendente** (inicial), **Aceite** ou **Não aceite**.
- Aceite: pede a data em **"Comecei no dia..."**, que pode ser preenchida mais tarde.
- Não aceite: fica guardada no histórico como lembrança, com nota e comentário. Não gera avisos nem tira pontos.
- Entrevista com data futura: avisa 1 dia antes e no próprio dia. **[proposta]**
- Pendente há 15 dias: a app pergunta uma vez se já houve resposta. **[proposta]**
- Os 12% entram na data de início, se for em 2027. Ser chamado, por si só, não dá pontos. **[proposta]**

### Fotos, eventos e filmes
- **Foto obrigatória:** Angotic, Angola Developer Summit, DevFest Luanda, os dois filmes, a São Silvestre, cada corrida mensal de 5 km e o computador da mãe só ficam concluídos, e só dão pontos, com uma foto guardada na app. Sem foto, o botão de concluir não está disponível.
- A foto pode ser tirada na hora ou escolhida da galeria.
- **Foto opcional:** nos registos de dança e nos outros registos do diário.
- Pode ser trocada. Apagá-la sem pôr outra reabre a meta e retira os pontos. **[proposta]**
- A app guarda a sua própria cópia da foto: apagá-la da galeria não a remove da app.
- Cada filme mostra a sua imagem, incluída na app e visível offline: `assets/images/filmes/spider_man_beyond.jpg` (teaser poster oficial, 250×370) e `assets/images/filmes/avengers_secret_wars.jpg` (logótipo oficial, 1420×600; não foi encontrado poster oficial a 31/12/2026).
- A imagem de um filme pode ser trocada na app por outra da galeria. **[proposta]**
- As imagens dos filmes pertencem aos estúdios: servem para uso pessoal e devem ser retiradas se a app for publicada.

### Corridas da Tchaco
- A Tchaco Sports organiza provas em Luanda e noutras províncias, muitas com 5 km. Em 31/12/2026 o site ainda não tinha provas de 2027.
- O utilizador adiciona cada prova: nome, data, local e distância. Recebe os avisos dos eventos.
- Botão para abrir o calendário oficial: https://www.tchacosport.ao/eventos. A app não importa provas automaticamente.
- O mês conta com uma prova de 5 km ou mais e uma foto. **[proposta]**
- Se a meio do mês ainda não houver prova registada ou agendada, a app avisa uma vez. **[proposta]**

### Conquistas
- Secção em Mais para o que foi conseguido fora das metas. Não dá pontos nem gera avisos.
- Nome, dia (até hoje) e foto são obrigatórios; local e descrição são opcionais. Ficam das mais recentes para as mais antigas e podem ser editadas ou apagadas.

### Desafios
- Secção em Mais para algo a cumprir todos os dias durante um tempo (por exemplo, não comer açúcar). Não dá pontos e não adia o lembrete do relatório.
- Nome, dia de início e duração: número de dias ou data final, até 31/12/2027.
- Cada dia tem resposta Sim ou Não. Um Não quebra a sequência, mas o desafio continua. Dias passados podem ser respondidos ou corrigidos no calendário.
- No fim: cumprido se todos os dias foram Sim; caso contrário mostra quantos foram. Com dias por responder, o resultado espera.
- Depois de terminar, pode continuar por mais 7 dias, 15 dias, 1 mês ou até uma data. As respostas mantêm-se e o resultado conta todo o período.
- Os desafios a decorrer, e os terminados há menos de uma semana, aparecem no Início.

### Restantes

| Meta | Progresso |
|---|---|
| Cursos | Percentagem concluída, inserida pelo utilizador. O link do curso abre no navegador. "Comecei outro curso" junta um curso extra com peso 0, que pode receber peso depois. Aos 100% aceita a foto do certificado, opcional. Nos livros, "Comecei outro livro" funciona da mesma forma, com foto opcional do livro |
| Livros | Páginas lidas ÷ total de páginas, com botões + e − ou número escrito |
| Corrida de 5 km | Meses com pelo menos uma corrida com foto ÷ 12 |
| Eventos, filmes, São Silvestre, presente | Feito com foto ou não feito |

## 4. Datas

| Item | Data |
|---|---|
| Hábitos Atómicos | Jan–Mar |
| O Príncipe | Abr–Jun |
| A Psicologia do Dinheiro | Jul–Set |
| Como Fazer Amigos e Influenciar Pessoas | Out–Dez |
| Angotic | 11–13/06 |
| Spider-Man: Beyond the Spider-Verse | 18/06 |
| Computador para a mãe | até 30/09 |
| TCC1 | até 28/02 |
| TCC2 | de 01/03 a 31/07 |
| Perda de peso | até 31/10 |
| Angola Developer Summit | 11/12 |
| DevFest Luanda | 12/12 |
| Avengers: Secret Wars | 17/12 |
| São Silvestre | 31/12, às 18h em 2026; realiza-se tradicionalmente a 31 (o utilizador tinha indicado 30/12) |

Todas são editáveis.

## 5. Notificações

Locais: agendadas no telemóvel, sem internet.

| Aviso | Quando |
|---|---|
| Eventos, filmes, São Silvestre | 1 mês antes, 15 dias antes, no dia |
| Metas com prazo | 1 mês antes, 15 dias antes, no dia do prazo |
| Livros | 15 dias antes de começar, no dia em que começam, 15 dias antes de acabar |
| Notas das cadeiras | Datas da secção 3 |
| Relatório na app | De 3 em 3 dias, às 20h |
| Nota trimestral, avaliação do TCC e do inglês | 31/03, 30/06, 30/09, 31/12 |
| Fecho do peso | Último dia de cada mês |
| Corrida do mês | Dia 15, se não houver prova registada ou agendada |
| Entrevistas | 1 dia antes, no dia, e 15 dias depois se continuar pendente |
| Cópia de segurança | Todos os domingos |
| Água | Todos os dias às 20h30 (hora fixa), se não houver registo nesse dia. Marcado para os 60 dias seguintes e renovado sempre que se abre a app |
| Desafio, pergunta do dia | Todos os dias do período às 21h (hora fixa), se ainda não houver resposta. Marcado como o da água |
| Desafio, resultado | Na manhã seguinte ao último dia |

- Registar algo adia o lembrete do relatório para 3 dias depois.
- Mudar ou apagar uma data atualiza os avisos. Datas já passadas não geram avisos.
- A hora é ajustável e cada tipo pode ser desligado.
- Os avisos mantêm-se depois de reiniciar o telemóvel.
- Se a autorização for recusada, a app funciona e mostra como a ativar. Há também ajuda para a poupança de bateria.

## 6. Ecrãs

1. **Início:** percentagem ganha, percentagem esperada para hoje, hábitos do dia, próximas datas, pedidos pendentes.
2. **Metas:** por área, com peso, progresso e detalhe. Saúde, Inglês e Emprego têm página própria.
3. **Diário:** botões rápidos e lista de registos.
4. **Minha semana:** tarefas de segunda a domingo, com setas para mudar de semana. Uma tarefa tem texto, dia, estado e, se quiser, a meta a que pertence. Não dá pontos. Tarefas por fazer ficam no seu dia e podem ser movidas.
5. **Cronograma:** janeiro a dezembro, com prazos e eventos.
6. **Balanço:** total, detalhe por área e meta, relatórios trimestrais.
7. **Definições:** pesos, datas, notificações, cor, idioma, cópia de segurança.

**Cor:** alguns temas prontos à escolha.

**Idioma:** português (inicial) e inglês, a trocar nas Definições sem reiniciar. Muda os textos da app, as datas e as notificações, incluindo as já agendadas. O que o utilizador escreveu fica como foi escrito. Os nomes das metas iniciais existem nas duas línguas até serem editados. **[proposta]**

**Percentagem esperada [proposta]:** metas contínuas crescem por igual entre início e prazo; metas de feito ou não feito só contam a partir do prazo.

**Fecho do ano:** notas e fotos em falta podem ser inseridas até 15/01/2028. Depois, o balanço fica fechado.

**Fora por decisão:** pontos e níveis por hábito ou tarefa, porque seriam uma segunda contagem ao lado dos 100%.

## 7. Dados

- Guardados apenas no telemóvel.
- A cópia de segurança inclui as fotos.
- Exportação para um ficheiro, que se pode enviar para onde se quiser, e importação do mesmo ficheiro.
- Importar substitui os dados atuais e pede confirmação.
- Um ficheiro inválido é recusado sem tocar nos dados existentes.

## 8. Abordagens consideradas

| Abordagem | Vantagem | Custo |
|---|---|---|
| **Tudo no telemóvel, avisos locais (escolhida)** | Offline, gratuita, privada, mais rápida de fazer | Cópia de segurança manual |
| Conta e dados na internet | Cópia automática, vários aparelhos | Login, serviço externo, mais trabalho |
| Dados no telemóvel, avisos por Firebase | Permite avisos vindos de fora | Exige internet e um servidor que conheça as datas |

O utilizador sugeriu Firebase para as notificações. Recomendei avisos locais porque cumprem o mesmo pedido e funcionam sem internet.

## 9. Construção

- Flutter para Android, sobre o projeto existente. Interface em português e inglês.
- O cálculo da percentagem fica separado dos ecrãs e é coberto por testes: soma dos pesos, fases das cadeiras, avaliações e defesa do TCC, notas trimestrais, anos e meses incompletos.
- O cálculo das datas dos avisos também é testado.
- Ao construtor cabem: biblioteca de base de dados, de notificações, organização do código e estilo visual.
