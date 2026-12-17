import 'package:flutter_test/flutter_test.dart';
import 'package:project_orange/domain/block_planner.dart';
import 'package:project_orange/domain/block_session.dart';
import 'package:project_orange/domain/study_mode.dart';

void main() {
  test('modo com aula aceita bloco sem focos (vêm depois da aula)', () {
    final block = BlockSession(
      id: 'b1',
      activityId: 'a1',
      mode: StudyMode.withLesson,
      segments: [],
    );
    expect(block.segments, isEmpty);
    expect(block.marginMin, 120);
  });

  test('modo só prática continua exigindo focos', () {
    expect(
          () => BlockSession(id: 'b1', activityId: 'a1', segments: []),
      throwsArgumentError,
    );
  });

  test('a aula entra na conta das 2h', () {
    final plan = BlockPlanner().planFor(80);

    final block = BlockSession(
      id: 'b1',
      activityId: 'a1',
      mode: StudyMode.withLesson,
      lessonMin: 40,
      segments: plan,
    );
    expect(block.marginMin, 0);

    expect(
          () => BlockSession(
        id: 'b1',
        activityId: 'a1',
        mode: StudyMode.withLesson,
        lessonMin: 50,
        segments: plan,
      ),
      throwsArgumentError,
    );
  });
}
