import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_orange/data/app_database.dart';
import 'package:project_orange/data/drift_focus_record_repository.dart';
import 'package:project_orange/domain/focus_record.dart';

void main() {
  late AppDatabase db;
  late DriftFocusRecordRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = DriftFocusRecordRepository(db);
  });

  tearDown(() => db.close());

  test('guarda o tipo do registro e a duração planejada zero da aula', () async {
    await repo.saveAll([
      FocusRecord(
        id: 'b1-lesson',
        sessionId: 'b1',
        activityId: 'a1',
        date: DateTime(2026, 12, 14, 20),
        kind: RecordKind.lesson,
        plannedMin: 0,
        actualMin: 40,
      ),
      FocusRecord(
        id: 'b1-f1',
        sessionId: 'b1',
        activityId: 'a1',
        date: DateTime(2026, 12, 14, 20, 40),
        plannedMin: 25,
        actualMin: 25,
      ),
    ]);

    final all = await repo.getAll();
    expect(all.map((r) => r.id).toList(), ['b1-lesson', 'b1-f1']);
    expect(all[0].kind, RecordKind.lesson);
    expect(all[0].plannedMin, 0);
    expect(all[0].actualMin, 40);
    expect(all[1].kind, RecordKind.focus);
  });
}
