import 'package:flutter_test/flutter_test.dart';
import 'package:project_orange/domain/block_planner.dart';
import 'package:project_orange/domain/block_session.dart';
import 'package:project_orange/services/block_runner.dart';

import '../support/fake_clock.dart';
import '../support/fake_focus_record_repository.dart';

void main() {
  late FakeClock clock;
  late BlockRunner runner;

  setUp(() {
    clock = FakeClock(DateTime(2026, 12, 14, 20));
    runner = BlockRunner(
      block: BlockSession(
        id: 'b1',
        activityId: 'a1',
        segments: BlockPlanner().planDefault(),
      ),
      records: FakeFocusRecordRepository(),
      clock: clock.now,
    );
  });

  tearDown(() => runner.dispose());

  test('o tick avisa a tela quando o relógio anda', () {
    runner.start();
    var notified = 0;
    runner.addListener(() => notified++);

    clock.advance(const Duration(seconds: 1));
    runner.tick();

    expect(notified, 1);
    expect(runner.remaining, const Duration(minutes: 24, seconds: 59));
  });

  test('o tick não avisa a tela quando nada mudou', () {
    runner.start();
    var notified = 0;
    runner.addListener(() => notified++);

    runner.tick();
    runner.tick();

    expect(notified, 0);
    expect(runner.remaining, const Duration(minutes: 25));
  });
}
