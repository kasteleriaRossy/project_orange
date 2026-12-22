import 'package:flutter_test/flutter_test.dart';
import 'package:project_orange/domain/block_planner.dart';
import 'package:project_orange/domain/block_session.dart';
import 'package:project_orange/services/block_runner.dart';
import 'package:project_orange/services/timer_engine.dart';

import '../support/fake_clock.dart';
import '../support/fake_focus_record_repository.dart';

void main() {
  late FakeClock clock;
  late List<BlockEventType> received;
  late BlockRunner runner;

  setUp(() {
    clock = FakeClock(DateTime(2026, 12, 14, 20));
    received = [];
    runner = BlockRunner(
      block: BlockSession(
        id: 'b1',
        activityId: 'a1',
        segments: BlockPlanner().planDefault(),
      ),
      records: FakeFocusRecordRepository(),
      clock: clock.now,
      onNotice: (event) => received.add(event.type),
    );
  });

  tearDown(() => runner.dispose());

  test('entrega o início do foco e o aviso de 2 minutos', () {
    runner.start();
    clock.advance(const Duration(minutes: 23));
    runner.tick();

    expect(received, [
      BlockEventType.focusStarted,
      BlockEventType.focusWarning,
    ]);
  });

  test('entrega o fim do foco e o início da pausa', () {
    runner.start();
    clock.advance(const Duration(minutes: 25));
    runner.tick();
    runner.finishFocus();

    expect(received, [
      BlockEventType.focusStarted,
      BlockEventType.focusTimeUp,
      BlockEventType.breakStarted,
    ]);
  });
}
