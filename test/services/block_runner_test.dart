import 'package:flutter_test/flutter_test.dart';
import 'package:project_orange/domain/block_planner.dart';
import 'package:project_orange/domain/block_session.dart';
import 'package:project_orange/domain/focus_record.dart';
import 'package:project_orange/domain/segment.dart';
import 'package:project_orange/domain/study_mode.dart';
import 'package:project_orange/services/block_runner.dart';
import 'package:project_orange/services/timer_engine.dart';

import '../support/fake_clock.dart';
import '../support/fake_focus_record_repository.dart';

void main() {
  late FakeClock clock;
  late FakeFocusRecordRepository repo;
  late BlockRunner runner;

  BlockSession practiceBlock() => BlockSession(
    id: 'b1',
    activityId: 'a1',
    segments: BlockPlanner().planDefault(),
  );

  BlockSession lessonBlock() => BlockSession(
    id: 'b1',
    activityId: 'a1',
    mode: StudyMode.withLesson,
    segments: [],
  );

  BlockRunner build(
      BlockSession block, {
        FakeFocusRecordRepository? records,
      }) {
    return BlockRunner(
      block: block,
      records: records ?? repo,
      clock: clock.now,
    );
  }

  void pass(Duration d) {
    clock.advance(d);
    runner.tick();
  }

  setUp(() {
    clock = FakeClock(DateTime(2026, 12, 14, 20));
    repo = FakeFocusRecordRepository();
    runner = build(practiceBlock());
  });

  tearDown(() => runner.dispose());

  test('começar inicia o motor e avisa a tela', () {
    var notified = 0;
    runner.addListener(() => notified++);

    runner.start();

    expect(runner.engine.state, TimerState.focusing);
    expect(notified, greaterThan(0));
    expect(runner.lastEvent!.type, BlockEventType.focusStarted);
  });

  test('grava o foco quando a pausa é pulada', () {
    runner.start();
    pass(const Duration(minutes: 25));
    runner.finishFocus();
    expect(repo.saved, isEmpty);

    runner.skipBreak();

    expect(repo.saved.length, 1);
    expect(repo.saved.single.id, 'b1-f1');
    expect(repo.saved.single.breakSkipped, isTrue);
  });

  test('grava a aula assim que ela termina', () {
    runner = build(lessonBlock());
    runner.start();
    pass(const Duration(minutes: 40));

    runner.finishLesson();

    expect(runner.engine.state, TimerState.focusing);
    expect(repo.saved.length, 1);
    expect(repo.saved.single.kind, RecordKind.lesson);
    expect(repo.saved.single.actualMin, 40);
  });

  test('um bloco completo grava cada registro uma vez só', () {
    runner.start();
    for (var i = 0; i < 4; i++) {
      pass(const Duration(minutes: 25));
      runner.finishFocus();
      if (i < 3) runner.skipBreak();
      runner.tick();
    }

    expect(repo.saved.map((r) => r.id).toList(), [
      'b1-f1',
      'b1-f2',
      'b1-f3',
      'b1-f4',
    ]);
  });

  test('uma ação fora de hora não lança erro', () {
    runner.start();

    expect(() => runner.extend(), returnsNormally);
    expect(runner.engine.state, TimerState.focusing);
  });

  test('o aviso do motor vira lastEvent e a ação do usuário limpa', () {
    runner.start();
    pass(const Duration(minutes: 23));
    expect(runner.lastEvent!.type, BlockEventType.focusWarning);

    runner.pause();

    expect(runner.lastEvent, isNull);
  });

  test('cancelar mantém o que já foi gravado', () {
    runner.start();
    pass(const Duration(minutes: 25));
    runner.finishFocus();
    runner.skipBreak();
    expect(repo.saved.length, 1);

    runner.cancel();

    expect(runner.engine.state, TimerState.cancelled);
    expect(repo.saved.length, 1);
    expect(runner.isOver, isTrue);
    expect(runner.needsConfirmationToLeave, isFalse);
  });

  test('pede confirmação para sair só enquanto há algo em andamento', () {
    runner = build(
      BlockSession(
        id: 'b2',
        activityId: 'a1',
        segments: [Segment(focusMin: 25, breakMin: 0)],
      ),
    );
    runner.start();
    expect(runner.needsConfirmationToLeave, isTrue);

    pass(const Duration(minutes: 25));
    runner.finishFocus();

    expect(runner.engine.state, TimerState.blockDone);
    expect(runner.needsConfirmationToLeave, isFalse);
  });

  test('erro ao gravar fica registrado em saveError', () async {
    runner = build(lessonBlock(), records: FakeFocusRecordRepository(failing: true));
    runner.start();
    pass(const Duration(minutes: 10));

    runner.finishLesson();
    await Future<void>.delayed(Duration.zero);

    expect(runner.saveError, isNotNull);
  });
}
