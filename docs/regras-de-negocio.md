# project_orange – Regras de negócio (v1, aprovadas)

App de Pomodoro flexível para estudos. Offline, PC primeiro, mobile depois. Cores predominantes: laranja e branco.

## Conceitos

- **Atividade**: nome, dias da semana (todos ou alguns) e horário do lembrete. Exemplo: Blender, seg e qui, 20h.
- **Bloco**: sessão de 2h de uma atividade, iniciada pelo usuário.
- **Segmento**: um período de foco seguido de uma pausa.
- **Item de estudo** (opcional): vídeo ou aula com duração conhecida.

## Regras

**RN01 – Bloco fixo de 2h.** Todo bloco dura 120 min, contando focos e pausas.

**RN02 – Divisão padrão.** 4 focos de 25 min e 3 pausas de 5 min, somando 115 min. Os 5 min restantes são margem para fechar anotações e absorver extensões. Ao final do bloco, o usuário escolhe uma pausa longa de 15 a 30 min (padrão 15) antes de iniciar outro.

**RN03 – Divisão personalizada.** O usuário pode redividir as 2h (ex.: 2 focos de 50 min, 3 de 35). A pausa após cada foco é proporcional, cerca de 1/5 do foco, com mínimo de 5 min. A soma nunca passa de 120 min.

**RN04 – Foco elástico para vídeos.** O usuário pode montar uma fila de itens com durações e o app sugere a divisão:
- Item de até 60 min nunca é cortado. O foco assume a duração do item e a pausa seguinte é 1/5 dele.
- Itens com menos de 25 min são agrupados em sequência até cerca de 25 a 35 min de foco.
- Itens com mais de 60 min são divididos em partes de até 60 min, por capítulos marcados ou cortes manuais.
- Se a fila não cabe nas 2h, o app mostra o que sobrou e propõe deixar para o próximo bloco.
- O usuário pode editar a divisão sugerida.

**RN05 – Fim de foco durante um vídeo.** Se o foco acabar no meio do vídeo, o usuário pode estender +5 min, até 2 vezes. O tempo extra sai primeiro da margem de 5 min e depois do foco seguinte, e o app recalcula o restante do bloco.

**RN06 – Pausas e interrupções.** Pausar o cronômetro no foco é permitido, mas o tempo parado não conta como foco e fica registrado como interrupção. A pausa de descanso pode ser pulada, e isso também fica registrado.

**RN07 – Notificações no bloco.** Aviso 2 min antes do fim do foco, no início e no fim de cada pausa e no fim do bloco.

**RN08 – Agenda e lembretes.** No horário de cada atividade, o app avisa "Hora de estudar <atividade>". Dias sem atividade são descanso e não geram lembrete.

**RN09 – Histórico e frequência.** Cada foco concluído é salvo com atividade, data, minutos reais e duração planejada. A frequência é calculada daí: dias estudados e minutos por atividade, por semana e por mês.

**RN10 – Offline.** Todos os dados ficam salvos no aparelho, sem conta e sem internet.

## Fora desta versão

Corações e sequência estilo Duolingo, cronograma em fases (os 8 meses do PDF), sincronização entre dispositivos e versão mobile.
