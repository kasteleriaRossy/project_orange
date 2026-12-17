import 'package:flutter_test/flutter_test.dart';
import 'package:project_orange/domain/focus_record.dart';

void main() {
  FocusRecord make({
    RecordKind? kind,
    int planned = 25,
    int actual = 25,
  }) {
    return FocusRecord(
      id: 'f1',
      sessionId: 'b1',
      activityId: 'a1',
      date: DateTime(2026, 12, 14, 20),
      plannedMin: planned,
      actualMin: actual,
      kind: kind ?? RecordKind.focus,
    );
  }

  test('o tipo padrão é foco', () {
    expect(make().kind, RecordKind.focus);
  });

  test('registro de aula aceita duração planejada zero', () {
    final record = make(kind: RecordKind.lesson, planned: 0, actual: 40);
    expect(record.kind, RecordKind.lesson);
    expect(record.plannedMin, 0);
    expect(record.actualMin, 40);
  });

  test('registro de foco continua exigindo duração planejada', () {
    expect(() => make(planned: 0), throwsArgumentError);
    expect(() => make(kind: RecordKind.lesson, planned: -1), throwsArgumentError);
  });
}
