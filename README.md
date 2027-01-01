# Meu 2027

Aplicação Android para acompanhar as metas de um ano inteiro. Cada meta tem um peso, todos os pesos somam 100% e, no fim de 2027, a app responde a uma pergunta: **que percentagem do que prometi é que cumpri?**

Funciona sem conta e sem internet. Tudo o que registas fica no telemóvel.

<p>
  <img src="docs/imagens/inicio.png" width="24%" alt="Início: percentagem do ano, perguntas por responder e hábitos de hoje">
  <img src="docs/imagens/ginasio.png" width="24%" alt="Registo de um treino, com exercícios e minutos de cardio">
  <img src="docs/imagens/graficos.png" width="24%" alt="Gráficos do ginásio, do cardio e dos exercícios mais feitos">
  <img src="docs/imagens/escuro.png" width="24%" alt="Início em modo escuro">
</p>

<sub>Imagens com dados de exemplo.</sub>

## O que faz

- **Mostra onde estás e onde devias estar.** A pista do Início junta a percentagem do ano e a marca do ritmo esperado para hoje.
- **Pergunta na altura certa.** As notas das cadeiras, o peso do mês e a avaliação de cada trimestre aparecem no Início quando chega o dia.
- **Avisa antes das datas.** Há notificações um mês antes, 15 dias antes e no próprio dia.
- **Guarda um diário livre.** Ginásio, dança, inglês, corridas e o que mais quiseres. Um dia vazio não tira pontos.
- **Conta a água.** Regista os litros de cada dia; se te esqueceres, a app avisa às 20h30.
- **Desenha a evolução.** Gráficos do peso, dos dias de ginásio, do tempo de cardio e dos exercícios mais feitos.
- **Lança desafios.** Escolhe algo para cumprir durante uns dias ou até uma data; a app pergunta às 21h e no fim diz-te se conseguiste.
- **Guarda conquistas.** Uma secção com foto, dia e história para o que conseguiste fora das metas.
- **Junta provas.** Podes guardar fotos de eventos, corridas, cadeiras feitas e certificados.
- **Adapta-se a ti.** Português ou inglês, cinco cores, modo claro e escuro, e pesos editáveis.

## Como se calcula a percentagem

```
pontos da meta = peso × progresso
total do ano   = soma dos pontos de todas as metas
```

Uma meta com peso 8 e progresso de 50% dá 4 pontos. A app só aceita novos pesos quando a soma é 100. As regras de cada meta estão no [documento de desenho](docs/superpowers/specs/2026-12-31-cronograma-2027-design.md).

## Instalar

Precisas de Android 7.0 ou mais recente e do [Flutter](https://docs.flutter.dev/get-started/install) com Dart 3.14.4 ou mais recente.

```bash
git clone https://github.com/XavierDelacth/Meta.git
cd Meta
flutter pub get
flutter build apk --release
```

Com o telemóvel ligado por USB e a depuração USB ativa, corre `flutter install`. Em alternativa, copia `build/app/outputs/flutter-apk/app-release.apk` para o telemóvel e abre-o.

Na primeira abertura, autoriza as notificações. Se não chegarem, vai a **Mais > Definições > Notificações** e envia um aviso de teste. A mesma página explica como tirar a app da poupança de bateria.

> [!NOTE]
> O APK é assinado com a chave de testes do computador onde é construído. Para instalar uma versão feita noutro computador tens de desinstalar a anterior, o que apaga os dados. Exporta uma cópia antes.

## Cópia de segurança

Se perderes o telemóvel ou desinstalares a app sem teres uma cópia, perdes tudo.

- **Guardar:** Mais > Definições > Exportar cópia. O ficheiro inclui as fotos.
- **Recuperar:** Mais > Definições > Importar cópia. Substitui tudo o que está na app.

## Desenvolver

```bash
flutter run          # abrir a app em modo de desenvolvimento
flutter test         # correr os testes
flutter analyze      # verificar o código
flutter gen-l10n     # gerar os textos depois de mudar os ficheiros .arb
```

| Pasta | Conteúdo |
|---|---|
| `lib/domain` | Metas, pontos, ritmo e datas dos avisos, sem código de ecrã |
| `lib/data` | Ficheiro de dados, fotos e cópia de segurança |
| `lib/state` | Estado da app e alterações aos dados |
| `lib/notifications` | Textos e marcação das notificações |
| `lib/ui` | Ecrãs e componentes |
| `lib/l10n` | Textos em português e inglês |
| `test` | Testes das regras, dos dados e dos ecrãs |

As metas iniciais estão em `lib/domain/seed.dart`. Muda-as aí para usares a app com as tuas.

## Créditos

O tipo de letra é o Barlow, com licença [SIL Open Font License](assets/fonts/OFL.txt). As imagens dos filmes pertencem aos respetivos estúdios. As capas dos eventos pertencem aos seus autores e vêm do Ver Angola (Angotic e parque tecnológico da Huawei) e da página do GDG Luanda (DevFest).
