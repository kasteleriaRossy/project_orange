# project_orange – UML (v1)

## 1. Diagrama de classes (domínio)

```mermaid
classDiagram
    class Activity {
        +String id
        +String name
        +Set~int~ weekdays
        +int reminderHour
        +int reminderMinute
        +bool isActive
        +occursOn(DateTime day) bool
    }

    class StudyItem {
        +String id
        +String title
        +int durationMin
    }

    class Segment {
        +int focusMin
        +int breakMin
        +List~StudyItem~ items
    }

    class BlockSession {
        +String id
        +String activityId
        +DateTime startedAt
        +DateTime endedAt
        +BlockStatus status
        +int marginMin
        +int extensionsUsed
        +List~Segment~ segments
    }

    class FocusRecord {
        +String id
        +String sessionId
        +String activityId
        +DateTime date
        +int plannedMin
        +int actualMin
        +int extensionMin
        +int interruptedMin
        +bool breakSkipped
    }

    class Settings {
        +int defaultFocusMin
        +int defaultBreakMin
        +int longBreakMin
        +int maxFocusMin
        +int extensionMin
        +int maxExtensions
        +int warningLeadMin
    }

    class BlockStatus {
        <<enumeration>>
        planned
        running
        completed
        cancelled
    }

    class BlockPlanner {
        +planDefault() List~Segment~
        +planFromItems(List~StudyItem~ items) PlanResult
        +validate(List~Segment~ segments) bool
    }

    class PlanResult {
        +List~Segment~ segments
        +List~StudyItem~ leftover
        +int marginMin
    }

    class TimerEngine {
        +TimerState state
        +start()
        +pause()
        +resume()
        +extend()
        +finishFocus()
        +skipBreak()
        +cancel()
    }

    class ReminderScheduler {
        +scheduleActivity(Activity a)
        +cancelActivity(String id)
        +notifyBlockEvent(BlockEvent e)
    }

    class FrequencyCalculator {
        +daysStudied(String activityId, DateRange r) int
        +minutesByActivity(DateRange r) Map
    }

    Activity "1" --> "0..*" BlockSession : tem
    BlockSession "1" *-- "1..*" Segment : contém
    Segment "1" o-- "0..*" StudyItem : agrupa
    BlockSession "1" --> "0..*" FocusRecord : gera
    BlockSession --> BlockStatus
    BlockPlanner ..> PlanResult : devolve
    PlanResult o-- Segment
    TimerEngine --> BlockSession : executa
    TimerEngine ..> Settings : lê
    BlockPlanner ..> Settings : lê
    TimerEngine ..> ReminderScheduler : dispara avisos
    FrequencyCalculator ..> FocusRecord : lê
    ReminderScheduler ..> Activity : agenda
```

## 2. Estados do timer

```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle --> Planning : iniciar bloco
    Planning --> Ready : confirmar divisão
    Ready --> Focusing : começar
    Focusing --> Paused : pausar
    Paused --> Focusing : retomar
    Focusing --> FocusEnded : tempo do foco acabou
    FocusEnded --> Focusing : estender 5 min, até 2 vezes
    FocusEnded --> Resting : concluir foco
    FocusEnded --> BlockDone : concluir último foco
    Resting --> Focusing : próximo foco
    Resting --> Focusing : pular pausa
    Resting --> BlockDone : último segmento
    BlockDone --> LongBreak : escolher pausa longa
    BlockDone --> Idle : encerrar
    LongBreak --> Idle : fim da pausa longa
    Focusing --> Cancelled : abandonar
    Cancelled --> Idle
```

## 3. Fluxo do planejador (RN03 e RN04)

```mermaid
flowchart TD
    A["Usuário escolhe a atividade"] --> B{"Tem fila de itens?"}
    B -- Não --> C["Divisão padrão: 4x25 min + 3x5 min"]
    B -- Sim --> D["Pegar próximo item da fila"]
    D --> E{"Item maior que 60 min?"}
    E -- Sim --> F["Dividir em partes de até 60 min ou por capítulos"]
    E -- Não --> G{"Item menor que 25 min?"}
    G -- Sim --> H["Agrupar com os próximos até 25 a 35 min"]
    G -- Não --> I["Foco = duração do item"]
    F --> J["Pausa = foco / 5, mínimo 5 min"]
    H --> J
    I --> J
    J --> K{"Soma total maior que 120 min?"}
    K -- Sim --> N["Remover último segmento e listar como sobra"]
    K -- Não --> L{"Ainda há itens?"}
    L -- Sim --> D
    L -- Não --> M["Mostrar divisão para o usuário editar"]
    N --> M
    C --> M
    M --> O["Confirmar e ir para o timer"]
```

## 4. Camadas e pastas propostas

```
lib/
  main.dart
  core/            # tema laranja e branco, constantes, utilitários
  domain/          # entidades e regras puras (Activity, Segment, BlockPlanner...)
  data/            # armazenamento local e repositórios
  services/        # TimerEngine, ReminderScheduler, FrequencyCalculator
  presentation/    # telas e widgets (atividades, planejador, timer, histórico)
test/              # testes das regras (planejador e timer)
docs/              # regras de negócio e UML
```

A pasta `domain/` não depende de Flutter, então as regras do planejador e do timer podem ser testadas sem abrir o app.
