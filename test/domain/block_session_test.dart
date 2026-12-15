import 'package:flutter_test/flutter_test.dart';
import 'package:project_orange/domain/block_session.dart';
import 'package:project_orange/domain/focus_record.dart';
import 'package:project_orange/domain/segment.dart';

void main() {
  List<Segment> standardPlan() => [
    Segment(focusMin: 25, breakMin: 5),
    Segment(focusMin: 25, breakMin: 5),
    Segment(focusMin: 25, breakMin: 5),
    Segment(focusMin: 25, breakMin: 0),
  ];

  test('divisão padrão soma 115 min e deixa 5 min de margem', () {
    final b = BlockSession(
      id: 'b1',
      activityId: 'a1',
      segments: standardPlan(),
    );
    expect(b.segmentsTotalMin, 115);
    expect(b.focusTotalMin, 100);
    expect(b.marginMin, 5);
    expect(b.status, BlockStatus.planned);
  });

  test('bloco de 2 focos de 50 min cabe nas 2h', () {
    final b = BlockSession(
      id: 'b1',
      activityId: 'a1',
      segments: [
        Segment(focusMin: 50, breakMin: 10),
        Segment(focusMin: 50, breakMin: 0),
      ],
    );
    expect(b.marginMin, 10);
  });

  test('rejeita bloco que passa de 120 min', () {
    expect(
          () => BlockSession(
        id: 'b1',
        activityId: 'a1',
        segments: [
          Segment(focusMin: 60, breakMin: 12),
          Segment(focusMin: 60, breakMin: 12),
        ],
      ),
      throwsArgumentError,
    );
  });

  test('rejeita bloco sem segmentos', () {
    expect(
          () => BlockSession(id: 'b1', activityId: 'a1', segments: []),
      throwsArgumentError,
    );
  });

  test('copyWith muda o status sem perder o resto', () {
    final b = BlockSession(
      id: 'b1',
      activityId: 'a1',
      segments: standardPlan(),
    ).copyWith(status: BlockStatus.running, extensionsUsed: 1);
    expect(b.status, BlockStatus.running);
    expect(b.extensionsUsed, 1);
    expect(b.segments.length, 4);
  });

  test('FocusRecord rejeita valores inválidos', () {
    FocusRecord make({int planned = 25, int actual = 25}) => FocusRecord(
      id: 'f1',
      sessionId: 'b1',
      activityId: 'a1',
      date: DateTime(2026, 12, 14),
      plannedMin: planned,
      actualMin: actual,
    );

    expect(make().actualMin, 25);
    expect(() => make(planned: 0), throwsArgumentError);
    expect(() => make(actual: -1), throwsArgumentError);
  });
}
