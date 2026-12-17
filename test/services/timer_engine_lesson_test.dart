import 'package:flutter_test/flutter_test.dart';
import 'package:project_orange/domain/block_planner.dart';
import 'package:project_orange/domain/block_session.dart';
import 'package:project_orange/domain/focus_record.dart';
import 'package:project_orange/domain/study_mode.dart';
import 'package:project_orange/services/timer_engine.dart';

/// Relógio falso: o tempo só anda quando o teste manda.
class FakeClock {
  FakeClock(this.current);

  DateTime current;

  DateTime now() => current;

  void advance(Duration d) => current = current.add(d);
}

Duration m(int minutes) => Duration(minutes: minutes);

void main() {
  late FakeClock clock;
  late List<BlockEvent> events;
  late TimerEngine engine;

  BlockSession lessonBlock() => BlockSession(
    id: 'b1',
    activityId: 'a1',
    mode: StudyMode.withLesson,
    segments: [],
  );

  TimerEngine build(BlockSession block) =>
      TimerEngine(block: block, clock: clock.now, onEvent: events.add);

  void pass(Duration d) {
    clock.advance(d);
    engine.tick();
  }

  int count(BlockEventType type) => events.where((e) => e.type == type).length;

  List<int> focusOf() => engine.segments.map((s) => s.focusMin).toList();
  List<int> breaksOf() => engine.segments.map((s) => s.breakMin).toList();

  setUp(() {
    clock = FakeClock(DateTime(2026, 12, 14, 20));
    events = [];
    engine = build(lessonBlock());
  });

  test('o modo com aula começa pela fase de aula', () {
    engine.start();

    expect(engine.state, TimerState.lesson);
    expect(engine.status, BlockStatus.running);
    expect(engine.segments, isEmpty);
    expect(engine.lessonElapsed, Duration.zero);
    expect(count(BlockEventType.lessonStarted), 1);
    expect(events.single.segmentIndex, isNull);
  });

  test('o cronômetro da aula conta para cima', () {
    engine.start();
    pass(m(10));

    expect(engine.state, TimerState.lesson);
    expect(engine.lessonElapsed, m(10));
  });

  test('aula de 40 min deixa focos de 25, 25 e 20', () {
    engine.start();
    pass(m(40));
    engine.finishLesson();

    expect(engine.state, TimerState.focusing);
    expect(engine.lessonMin, 40);
    expect(focusOf(), [25, 25, 20]);
    expect(breaksOf(), [5, 5, 0]);
    expect(engine.marginMin, 0);
    expect(engine.remaining, m(25));
    expect(count(BlockEventType.focusStarted), 1);

    final lesson = engine.records.single;
    expect(lesson.kind, RecordKind.lesson);
    expect(lesson.plannedMin, 0);
    expect(lesson.actualMin, 40);
    expect(lesson.id, 'b1-lesson');
  });

  // A tabela da RN04 (minutos de aula -> focos).
  const cases = <int, List<int>>{
    20: [25, 25, 25],
    60: [25, 25],
    90: [25],
    100: [20],
  };
  for (final entry in cases.entries) {
    test('aula de ${entry.key} min deixa os focos ${entry.value}', () {
      engine.start();
      pass(m(entry.key));
      engine.finishLesson();

      expect(engine.lessonMin, entry.key);
      expect(focusOf(), entry.value);
    });
  }

  test('aula de 110 min não deixa tempo para foco e o bloco termina', () {
    engine.start();
    pass(m(110));
    engine.finishLesson();

    expect(engine.state, TimerState.blockDone);
    expect(engine.status, BlockStatus.completed);
    expect(engine.segments, isEmpty);
    expect(engine.records.single.kind, RecordKind.lesson);
    expect(count(BlockEventType.blockCompleted), 1);
    expect(engine.endedAt, clock.current);
  });

  test('pausar a aula não conta o tempo parado', () {
    engine.start();
    pass(m(10));
    engine.pause();
    expect(engine.state, TimerState.lessonPaused);
    expect(engine.lessonElapsed, m(10));

    pass(m(30));
    expect(engine.state, TimerState.lessonPaused);
    expect(engine.lessonElapsed, m(10));

    engine.resume();
    expect(engine.state, TimerState.lesson);
    pass(m(5));
    expect(engine.lessonElapsed, m(15));

    engine.finishLesson();
    expect(engine.lessonMin, 15);
    expect(focusOf(), [25, 25, 25, 15]);

    final lesson = engine.records.single;
    expect(lesson.actualMin, 15);
    expect(lesson.interruptedMin, 30);
  });

  test('terminar a aula pausada conta a pausa como interrupção', () {
    engine.start();
    pass(m(10));
    engine.pause();
    pass(m(5));
    engine.finishLesson();

    expect(engine.state, TimerState.focusing);
    final lesson = engine.records.single;
    expect(lesson.actualMin, 10);
    expect(lesson.interruptedMin, 5);
    expect(focusOf(), [25, 25, 25, 20]);
  });

  test('avisa 15 min antes do fim do bloco, uma vez só', () {
    engine.start();
    pass(m(104));
    expect(count(BlockEventType.lessonWarning), 0);

    pass(m(1));
    expect(count(BlockEventType.lessonWarning), 1);

    pass(m(5));
    expect(count(BlockEventType.lessonWarning), 1);
    expect(engine.state, TimerState.lesson);
  });

  test('a aula chega a 120 min e o bloco termina sozinho', () {
    engine.start();
    pass(m(110));
    expect(count(BlockEventType.lessonWarning), 1);

    pass(m(10));

    expect(engine.state, TimerState.blockDone);
    expect(engine.lessonMin, 120);
    expect(engine.records.single.actualMin, 120);
    expect(count(BlockEventType.blockCompleted), 1);
    expect(engine.endedAt, clock.current);
  });

  test('cancelar durante a aula descarta o tempo de aula', () {
    engine.start();
    pass(m(10));
    engine.cancel();

    expect(engine.state, TimerState.cancelled);
    expect(engine.status, BlockStatus.cancelled);
    expect(engine.records, isEmpty);
  });

  test('a extensão usa a margem recalculada depois da aula', () {
    engine.start();
    pass(m(40));
    engine.finishLesson();
    expect(engine.marginMin, 0);

    pass(m(25));
    expect(engine.state, TimerState.focusEnded);
    engine.extend();

    expect(engine.segments[0].focusMin, 30);
    expect(engine.segments[1].focusMin, 20);
    expect(engine.marginMin, 0);
    expect(engine.overflowMin, 0);
  });

  test('terminar a aula fora da fase de aula lança StateError', () {
    expect(() => engine.finishLesson(), throwsStateError);

    engine = build(
      BlockSession(
        id: 'b2',
        activityId: 'a1',
        segments: BlockPlanner().planDefault(),
      ),
    );
    engine.start();
    expect(() => engine.finishLesson(), throwsStateError);
  });

  test('o modo só prática não passa pela aula', () {
    engine = build(
      BlockSession(
        id: 'b2',
        activityId: 'a1',
        segments: BlockPlanner().planDefault(),
      ),
    );
    engine.start();

    expect(engine.state, TimerState.focusing);
    expect(engine.lessonMin, 0);
    expect(count(BlockEventType.lessonStarted), 0);
    expect(engine.records, isEmpty);
  });

  test('o histórico guarda a aula e depois os focos planejados', () {
    engine.start();
    pass(m(40));
    engine.finishLesson();
    pass(m(25));
    engine.finishFocus();
    engine.skipBreak();

    expect(engine.records.map((r) => r.id).toList(), ['b1-lesson', 'b1-f1']);
    expect(engine.records.map((r) => r.kind).toList(), [
      RecordKind.lesson,
      RecordKind.focus,
    ]);
    expect(engine.records[1].plannedMin, 25);
    expect(engine.records[1].actualMin, 25);
  });
}
