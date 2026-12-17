# project_orange – Regras de negócio (v2)

App de Pomodoro flexível para estudos. Offline, PC primeiro, mobile depois. Cores predominantes: laranja e branco.

## O que mudou em relação à v1

- Saiu o encaixe de vídeos nos focos. A videoaula agora é uma **fase própria**, livre, e o pomodoro vem depois, com o tempo que sobrar das 2h.
- Saiu a edição foco a foco do bloco. O que o usuário muda é só o **modo do dia**.
- Cada dia da atividade tem seu **horário de lembrete** e seu **modo padrão**.

## Conceitos

- **Atividade**: nome e uma agenda semanal. Cada dia da agenda tem horário do lembrete e modo padrão.
- **Modo**: *com aula* (fase de videoaula e depois pomodoros) ou *só prática* (direto para os pomodoros).
- **Bloco**: a sessão de 2h de uma atividade, iniciada pelo usuário, com um modo.
- **Fase de aula**: cronômetro livre, sem foco nem pausa fixos, encerrado pelo usuário.
- **Segmento**: um período de foco seguido de uma pausa.

## Regras

**RN01 – Bloco fixo de 2h.** Todo bloco dura 120 min. A fase de aula, quando existe, conta dentro das 120 min, junto com focos e pausas.

**RN02 – Pomodoro padrão e pausa longa.** O pomodoro usa 25 min de foco e 5 min de pausa, com no máximo 4 focos por bloco. No bloco inteiro de só prática isso soma 115 min e deixa 5 min de margem. Ao final do bloco, o usuário escolhe uma pausa longa de 15 a 30 min (padrão 15) antes de iniciar outro.

**RN03 – Fase de aula.** No modo *com aula*, o bloco começa pela fase de aula: um cronômetro livre que só conta o tempo. O usuário toca em "Terminei a aula" quando acabar de assistir, e os pomodoros começam em seguida. Durante a aula o usuário pode pausar (RN06). Se a aula chegar a 120 min, o bloco termina ali. Um aviso chega quando restarem 15 min do bloco.

**RN04 – Pomodoros com o tempo restante.** O tempo restante é 120 menos os minutos de aula (0 no modo só prática). Os focos são montados em ordem:
- Cada foco tem 25 min, com 5 min de pausa entre um foco e o seguinte.
- Se o que sobra para o próximo foco tem entre 15 e 24 min, o foco é encurtado para esse valor e é o último.
- Se sobram menos de 15 min, não se cria outro foco, e a sobra fica como margem.
- Se o tempo restante é menor que 15 min, não há pomodoros e o bloco termina logo depois da aula.
- O último foco nunca tem pausa depois dele.

| Aula | Restante | Focos | Margem |
|---|---|---|---|
| sem aula | 120 | 25, 25, 25, 25 | 5 |
| 40 min | 80 | 25, 25, 20 | 0 |
| 60 min | 60 | 25, 25 | 5 |
| 90 min | 30 | 25 | 5 |
| 100 min | 20 | 20 | 0 |
| 110 min | 10 | nenhum, o bloco termina após a aula | 10 |

**RN05 – Fim do foco e extensão.** Quando o tempo de um foco acaba, o timer para e o usuário escolhe entre concluir o foco ou estender +5 min, até 2 vezes por foco. O tempo extra sai primeiro da margem e depois dos focos seguintes (nunca abaixo de 5 min). O que não puder ser compensado fica registrado como excesso, e o bloco passa das 2h.

**RN06 – Pausas e interrupções.** O usuário pode pausar o cronômetro durante a aula e durante o foco. O tempo parado não conta como estudo e fica registrado como interrupção. A pausa de descanso pode ser pulada, e isso também fica registrado.

**RN07 – Notificações no bloco.** Avisos: início do bloco, 15 min antes do fim do bloco durante a aula, 2 min antes do fim de cada foco, início e fim de cada pausa, e fim do bloco.

**RN08 – Agenda e lembretes por dia.** Cada dia da atividade tem o seu horário. No horário de cada dia o app avisa "Hora de estudar <atividade>" e informa o modo do dia. Dias sem entrada na agenda são descanso e não geram lembrete. Atividades inativas não geram lembrete.

**RN09 – Histórico e frequência.** Cada aula concluída e cada foco concluído é salvo com atividade, data, tipo (aula ou foco), minutos reais e, no caso do foco, a duração planejada. A frequência vem daí: dias estudados e minutos de aula e de prática por atividade, por semana e por mês.

**RN10 – Offline.** Todos os dados ficam salvos no aparelho, sem conta e sem internet.

**RN11 – Modo do dia.** Ao iniciar um bloco, o modo vem da agenda do dia da semana. O usuário pode trocá-lo só para aquele bloco (por exemplo, "hoje não vou ver aula"), e a troca não altera a agenda da atividade. Se a atividade for iniciada num dia que não está na agenda, o modo começa como *só prática* (suposição inicial, o usuário pode trocar).

## Exemplo

Blender: segunda e quinta às 20h no modo *com aula*, sábado às 14h no modo *só prática*. Na segunda, o app avisa às 20h. O usuário assiste a uma aula de 40 min, toca em "Terminei a aula" e o app monta 25, 25 e 20 min de foco. No sábado, o app avisa às 14h e o bloco começa direto pelos 4 focos de 25 min. Se na quinta ele não quiser aula, troca o modo só naquele dia.

## Fora desta versão

Corações e sequência estilo Duolingo, cronograma em fases (os 8 meses do PDF), sincronização entre dispositivos, versão mobile e ajuste do tempo disponível no dia.
