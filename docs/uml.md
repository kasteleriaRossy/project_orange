# project_orange – UML (v2)

## 1. Diagrama de classes (domínio)

```mermaid
classDiagram
    class Activity {
        +String id
        +String name
        +bool isActive
        +List~ScheduleEntry~ schedule
        +entryFor(int weekday) ScheduleEntry
        +occursOn(DateTime day) bool
    }

    class ScheduleEntry {
        +int weekday
        +int reminderHour
        +int reminderMinute
        +StudyMode mode
    }

    class StudyMode {
        <<enumeration>>
        withLesson
        practiceOnly
    }

    class Segment {
        +int focusMin
        +int breakMin
    }

    class BlockSession {
        +String id
        +String activityId
        +StudyMode mode
        +DateTime startedAt
        +DateTime endedAt
        +BlockStatus status
        +int lessonMin
        +int marginMin
        +int extensionsUsed
        +List~Segment~ segments
    }

    class BlockStatus {
        <<enumeration>>
        planned
        running
        completed
        cancelled
    }

    class FocusRecord {
        +String id
        +String sessionId
        +String activityId
        +DateTime date
        +RecordKind kind
        +int plannedMin
        +int actualMin
        +int extensionMin
        +int interruptedMin
        +bool breakSkipped
    }

    class RecordKind {
        <<enumeration>>
        lesson
        focus
    }

    class Settings {
        +int defaultFocusMin
        +int defaultBreakMin
        +int minFocusMin
        +int longBreakMin
        +int maxFocusMin
        +int extensionMin
        +int maxExtensions
        +int warningLeadMin
        +int lessonWarningLeadMin
    }

    class BlockPlanner {
        +planFor(int remainingMin) List~Segment~
    }

    class TimerEngine {
        +TimerState state
        +start()
        +finishLesson()
        +pause()
        +resume()
        +extend()
        +finishFocus()
        +skipBreak()
        +startLongBreak()
        +cancel()
    }

    class ReminderScheduler {
        +scheduleActivity(Activity a)
        +cancelActivity(String id)
        +notifyBlockEvent(BlockEvent e)
    }

    class FrequencyCalculator {
        +daysStudied(String activityId, DateRange r) int
        +minutesByKind(String activityId, DateRange r) Map
    }

    Activity "1" *-- "1..7" ScheduleEntry : agenda
    ScheduleEntry --> StudyMode
    Activity "1" --> "0..*" BlockSession : tem
    BlockSession --> StudyMode : modo do dia
    BlockSession "1" *-- "0..*" Segment : pomodoros
    BlockSession "1" --> "0..*" FocusRecord : gera
    BlockSession --> BlockStatus
    FocusRecord --> RecordKind
    BlockPlanner ..> Segment : monta
    BlockPlanner ..> Settings : lê
    TimerEngine --> BlockSession : executa
    TimerEngine ..> BlockPlanner : monta os focos após a aula
    TimerEngine ..> Settings : lê
    TimerEngine ..> ReminderScheduler : dispara avisos
    FrequencyCalculator ..> FocusRecord : lê
    ReminderScheduler ..> ScheduleEntry : agenda
```

## 2. Estados do timer

```mermaid
stateDiagram-v2
    [*] --> Ready
    Ready --> Lesson : começar, modo com aula
    Ready --> Focusing : começar, modo só prática
    Ready --> Cancelled : cancelar

    Lesson --> LessonPaused : pausar
    LessonPaused --> Lesson : retomar
    Lesson --> Focusing : terminei a aula, sobram 15 min ou mais
    Lesson --> BlockDone : terminei a aula, sobram menos de 15 min
    Lesson --> BlockDone : aula chegou a 120 min
    Lesson --> Cancelled : abandonar

    Focusing --> Paused : pausar
    Paused --> Focusing : retomar
    Focusing --> FocusEnded : tempo do foco acabou
    FocusEnded --> Focusing : estender 5 min, até 2 vezes
    FocusEnded --> Resting : concluir foco
    FocusEnded --> BlockDone : concluir último foco
    Resting --> Focusing : próximo foco
    Resting --> Focusing : pular pausa
    Focusing --> Cancelled : abandonar

    BlockDone --> LongBreak : escolher pausa longa
    BlockDone --> Finished : encerrar
    LongBreak --> Finished : fim da pausa longa
    Finished --> [*]
    Cancelled --> [*]
```

## 3. Começar o dia (modo do dia, RN11)

```mermaid
flowchart TD
    A["Usuário toca em iniciar na atividade"] --> B{"Hoje está na agenda da atividade?"}
    B -- Sim --> C["Modo do dia = modo da agenda"]
    B -- Não --> D["Modo do dia = só prática"]
    C --> E["Tela Hoje: o usuário pode trocar o modo só para hoje"]
    D --> E
    E --> F{"Modo escolhido"}
    F -- Com aula --> G["Fase de aula livre"]
    G --> H["Usuário toca em terminei a aula"]
    H --> I["Planejador monta os focos com 120 menos os minutos de aula"]
    F -- Só prática --> I
    I --> J["Timer dos pomodoros"]
```

## 4. Montagem dos focos (RN04)

```mermaid
flowchart TD
    A["Restante = 120 menos minutos de aula"] --> B{"Restante menor que 15 min?"}
    B -- Sim --> Z["Sem focos: o bloco termina após a aula"]
    B -- Não --> C["Usado = 0, nenhum foco ainda"]
    C --> D{"Já tem 4 focos?"}
    D -- Sim --> Y["Fim: a sobra é margem"]
    D -- Não --> E["Disponível = restante - usado - pausa anterior"]
    E --> F{"Disponível maior ou igual a 25?"}
    F -- Sim --> G["Novo foco de 25 min"]
    F -- Não --> H{"Disponível maior ou igual a 15?"}
    H -- Sim --> I["Último foco encurtado ao disponível"]
    H -- Não --> Y
    G --> J["Somar foco e pausa de 5 min ao usado"]
    J --> D
    I --> Y
```

## 5. Camadas e pastas

```
lib/
  main.dart
  core/            # tema laranja e branco, constantes, utilitários
  domain/          # entidades e regras puras (Activity, ScheduleEntry, BlockPlanner...)
  data/            # banco local (Drift) e repositórios
  services/        # TimerEngine, ReminderScheduler, FrequencyCalculator
  presentation/    # telas: atividades, tela Hoje, timer, histórico
test/              # testes das regras, do banco e das telas
docs/              # regras de negócio e UML
```

## 6. O que sai do código atual

- `StudyItem`, `PlanResult`, `BlockPlanner.planFromItems`, `planCustom` e `validate`.
- `BlockDraft` e a tela do planejador com fila de itens (Etapa 7).
- A lista simples de dias da atividade, que vira a agenda com um `ScheduleEntry` por dia.
