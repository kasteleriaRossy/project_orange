import 'package:flutter_test/flutter_test.dart';
import 'package:project_orange/domain/block_planner.dart';
import 'package:project_orange/domain/block_session.dart';
import 'package:project_orange/domain/segment.dart';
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

  BlockSession defaultBlock() => BlockSession(
    id: 'b1',
    activityId: 'a1',
    segments: BlockPlanner().planDefault(),
  );

  TimerEngine build(BlockSession block) =>
      TimerEngine(block: block, clock: clock.now, onEvent: events.add);

  void pass(Duration d) {
    clock.advance(d);
    engine.tick();
  }

  int count(BlockEventType type) => events.where((e) => e.type == type).length;

  /// Roda os 4 focos padrão, pulando as pausas, até o fim do bloco.
  void completeBlock() {
    engine.start();
    for (var i = 0; i < 4; i++) {
      pass(m(25));
      engine.finishFocus();
      if (i < 3) engine.skipBreak();
    }
  }

  setUp(() {
    clock = FakeClock(DateTime(2026, 12, 14, 20));
    events = [];
    engine = build(defaultBlock());
  });

  test('começa em ready e start inicia o primeiro foco', () {
    expect(engine.state, TimerState.ready);
    expect(engine.status, BlockStatus.planned);

    engine.start();

    expect(engine.state, TimerState.focusing);
    expect(engine.status, BlockStatus.running);
    expect(engine.currentIndex, 0);
    expect(engine.remaining, m(25));
    expect(engine.startedAt, clock.current);
    expect(count(BlockEventType.focusStarted), 1);
  });

  test('o tempo restante diminui com o relógio', () {
    engine.start();
    pass(m(10));
    expect(engine.remaining, m(15));
  });

  test('avisa 2 minutos antes do fim do foco, uma vez só', () {
    engine.start();
    pass(m(22));
    expect(count(BlockEventType.focusWarning), 0);

    pass(m(1));
    expect(count(BlockEventType.focusWarning), 1);

    pass(const Duration(seconds: 30));
    expect(count(BlockEventType.focusWarning), 1);
  });

  test('ao acabar o tempo vai para focusEnded', () {
    engine.start();
    pass(m(25));

    expect(engine.state, TimerState.focusEnded);
    expect(engine.remaining, Duration.zero);
    expect(count(BlockEventType.focusTimeUp), 1);
  });

  test('concluir o foco inicia a pausa de 5 min', () {
    engine.start();
    pass(m(25));
    engine.finishFocus();

    expect(engine.state, TimerState.resting);
    expect(engine.remaining, m(5));
    expect(count(BlockEventType.breakStarted), 1);
  });

  test('a pausa termina sozinha e começa o próximo foco', () {
    engine.start();
    pass(m(25));
    engine.finishFocus();
    pass(m(5));

    expect(engine.state, TimerState.focusing);
    expect(engine.currentIndex, 1);
    expect(engine.remaining, m(25));
    expect(count(BlockEventType.breakEnded), 1);
    expect(count(BlockEventType.focusStarted), 2);

    final record = engine.records.single;
    expect(record.plannedMin, 25);
    expect(record.actualMin, 25);
    expect(record.extensionMin, 0);
    expect(record.interruptedMin, 0);
    expect(record.breakSkipped, isFalse);
  });

  test('pular a pausa inicia o próximo foco e marca o registro', () {
    engine.start();
    pass(m(25));
    engine.finishFocus();
    engine.skipBreak();

    expect(engine.state, TimerState.focusing);
    expect(engine.currentIndex, 1);
    expect(engine.records.single.breakSkipped, isTrue);
  });

  test('pausar congela o tempo e registra a interrupção', () {
    engine.start();
    pass(m(10));
    engine.pause();
    expect(engine.state, TimerState.paused);
    expect(engine.remaining, m(15));

    pass(m(30));
    expect(engine.state, TimerState.paused);
    expect(engine.remaining, m(15));

    engine.resume();
    expect(engine.state, TimerState.focusing);
    expect(engine.remaining, m(15));

    pass(m(15));
    expect(engine.state, TimerState.focusEnded);
    engine.finishFocus();
    engine.skipBreak();

    final record = engine.records.single;
    expect(record.actualMin, 25);
    expect(record.interruptedMin, 30);
  });

  test('concluir o foco antes do tempo registra os minutos reais', () {
    engine.start();
    pass(m(10));
    engine.finishFocus();
    engine.skipBreak();

    final record = engine.records.single;
    expect(record.plannedMin, 25);
    expect(record.actualMin, 10);
  });

  test('estender usa primeiro a margem e depois o foco seguinte (RN05)', () {
    engine.start();
    pass(m(25));
    expect(engine.state, TimerState.focusEnded);

    engine.extend();
    expect(engine.state, TimerState.focusing);
    expect(engine.remaining, m(5));
    expect(engine.marginMin, 0);
    expect(engine.segments[0].focusMin, 30);
    expect(engine.segments[1].focusMin, 25);

    pass(m(5));
    engine.extend();
    expect(engine.marginMin, 0);
    expect(engine.segments[0].focusMin, 35);
    expect(engine.segments[1].focusMin, 20);
    expect(engine.extensionsUsed, 2);
    expect(engine.overflowMin, 0);
  });

  test('não permite mais extensões que o limite por foco', () {
    engine.start();
    pass(m(25));
    engine.extend();
    pass(m(5));
    engine.extend();
    pass(m(5));

    expect(engine.extensionsLeft, 0);
    expect(() => engine.extend(), throwsStateError);

    engine.finishFocus();
    engine.skipBreak();

    final record = engine.records.single;
    expect(record.plannedMin, 25);
    expect(record.actualMin, 35);
    expect(record.extensionMin, 10);
  });

  test('estender no último segmento sem margem gera excesso', () {
    engine = build(
      BlockSession(
        id: 'b2',
        activityId: 'a1',
        segments: [
          Segment(focusMin: 60, breakMin: 12),
          Segment(focusMin: 48, breakMin: 0),
        ],
      ),
    );

    engine.start();
    pass(m(60));
    engine.finishFocus();
    pass(m(12));
    expect(engine.currentIndex, 1);

    pass(m(48));
    expect(engine.state, TimerState.focusEnded);
    engine.extend();

    expect(engine.marginMin, 0);
    expect(engine.overflowMin, 5);
    expect(engine.segments[1].focusMin, 53);
  });

  test('ações fora de hora lançam StateError', () {
    expect(() => engine.pause(), throwsStateError);
    expect(() => engine.resume(), throwsStateError);
    expect(() => engine.extend(), throwsStateError);
    expect(() => engine.finishFocus(), throwsStateError);
    expect(() => engine.skipBreak(), throwsStateError);
    expect(() => engine.startLongBreak(), throwsStateError);

    engine.start();
    expect(() => engine.start(), throwsStateError);
    expect(() => engine.extend(), throwsStateError);
    expect(() => engine.skipBreak(), throwsStateError);
  });

  test('bloco completo: 4 focos, pausa longa e fim', () {
    completeBlock();

    expect(engine.state, TimerState.blockDone);
    expect(engine.status, BlockStatus.completed);
    expect(engine.records.length, 4);
    expect(
      engine.records.map((r) => r.breakSkipped).toList(),
      [true, true, true, false],
    );
    expect(count(BlockEventType.blockCompleted), 1);

    engine.startLongBreak();
    expect(engine.state, TimerState.longBreak);
    expect(engine.remaining, m(15));

    pass(m(15));
    expect(engine.state, TimerState.finished);
    expect(count(BlockEventType.longBreakEnded), 1);
  });

  test('finish encerra o bloco sem pausa longa', () {
    completeBlock();
    engine.finish();

    expect(engine.state, TimerState.finished);
    expect(engine.status, BlockStatus.completed);
    expect(engine.endedAt, isNotNull);
  });

  test('cancelar no foco descarta o foco em andamento', () {
    engine.start();
    pass(m(10));
    engine.cancel();

    expect(engine.state, TimerState.cancelled);
    expect(engine.status, BlockStatus.cancelled);
    expect(engine.records, isEmpty);
    expect(engine.endedAt, clock.current);
  });

  test('cancelar na pausa mantém o foco concluído', () {
    engine.start();
    pass(m(25));
    engine.finishFocus();
    engine.cancel();

    expect(engine.state, TimerState.cancelled);
    expect(engine.records.length, 1);
  });

  test('tick atrasado processa várias transições', () {
    engine.start();
    pass(m(25));
    engine.finishFocus();

    // A pausa acabou aos 5 min e o segundo foco aos 30 min.
    pass(m(40));

    expect(engine.state, TimerState.focusEnded);
    expect(engine.currentIndex, 1);
    expect(count(BlockEventType.breakEnded), 1);
    expect(count(BlockEventType.focusStarted), 2);
    expect(count(BlockEventType.focusTimeUp), 2);
    expect(engine.records.length, 1);
  });

  test('rejeita bloco que não está planejado', () {
    final running = BlockSession(
      id: 'b3',
      activityId: 'a1',
      segments: BlockPlanner().planDefault(),
      status: BlockStatus.running,
    );

    expect(() => TimerEngine(block: running), throwsArgumentError);
  });

  test('pausa longa só entre 15 e 30 min', () {
    completeBlock();

    expect(() => engine.startLongBreak(minutes: 10), throwsArgumentError);
    expect(() => engine.startLongBreak(minutes: 31), throwsArgumentError);

    engine.startLongBreak(minutes: 30);
    expect(engine.remaining, m(30));
  });
}
