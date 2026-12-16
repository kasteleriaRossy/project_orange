import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_orange/data/app_database.dart';
import 'package:project_orange/data/drift_activity_repository.dart';
import 'package:project_orange/data/drift_focus_record_repository.dart';
import 'package:project_orange/domain/activity.dart';
import 'package:project_orange/domain/focus_record.dart';

void main() {
  late AppDatabase db;
  late DriftFocusRecordRepository repo;

  FocusRecord record(
      String id,
      DateTime date, {
        String activityId = 'a1',
        int actualMin = 25,
        int extensionMin = 0,
        int interruptedMin = 0,
        bool breakSkipped = false,
      }) {
    return FocusRecord(
      id: id,
      sessionId: 'b1',
      activityId: activityId,
      date: date,
      plannedMin: 25,
      actualMin: actualMin,
      extensionMin: extensionMin,
      interruptedMin: interruptedMin,
      breakSkipped: breakSkipped,
    );
  }

  List<String> ids(List<FocusRecord> list) => list.map((r) => r.id).toList();

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = DriftFocusRecordRepository(db);
  });

  tearDown(() => db.close());

  test('salva e lê registros com todos os campos', () async {
    final date = DateTime(2026, 12, 14, 20);
    await repo.saveAll([
      record(
        'b1-f1',
        date,
        actualMin: 35,
        extensionMin: 10,
        interruptedMin: 3,
        breakSkipped: true,
      ),
    ]);

    final loaded = (await repo.getAll()).single;
    expect(loaded.id, 'b1-f1');
    expect(loaded.sessionId, 'b1');
    expect(loaded.activityId, 'a1');
    expect(loaded.date, date);
    expect(loaded.plannedMin, 25);
    expect(loaded.actualMin, 35);
    expect(loaded.extensionMin, 10);
    expect(loaded.interruptedMin, 3);
    expect(loaded.breakSkipped, isTrue);
  });

  test('salvar de novo o mesmo id atualiza e não duplica', () async {
    final date = DateTime(2026, 12, 14, 20);
    await repo.saveAll([record('b1-f1', date, actualMin: 20)]);
    await repo.saveAll([record('b1-f1', date, actualMin: 25)]);

    final all = await repo.getAll();
    expect(all.length, 1);
    expect(all.single.actualMin, 25);
  });

  test('getByActivity devolve só os registros daquela atividade', () async {
    await repo.saveAll([
      record('r1', DateTime(2026, 12, 14, 20)),
      record('r2', DateTime(2026, 12, 15, 20), activityId: 'a2'),
      record('r3', DateTime(2026, 12, 16, 20)),
    ]);

    expect(ids(await repo.getByActivity('a1')), ['r1', 'r3']);
  });

  test('getBetween inclui o início e exclui o fim', () async {
    await repo.saveAll([
      record('r1', DateTime(2026, 12, 14, 20)),
      record('r2', DateTime(2026, 12, 15, 20)),
      record('r3', DateTime(2026, 12, 16, 20)),
    ]);

    final result = await repo.getBetween(
      DateTime(2026, 12, 15, 20),
      DateTime(2026, 12, 16, 20),
    );
    expect(ids(result), ['r2']);
  });

  test('apagar a atividade mantém o histórico dela', () async {
    final activities = DriftActivityRepository(db);
    await activities.save(
      Activity(
        id: 'a1',
        name: 'Blender',
        weekdays: {DateTime.monday},
        reminderHour: 20,
        reminderMinute: 0,
      ),
    );
    await repo.saveAll([record('r1', DateTime(2026, 12, 14, 20))]);

    await activities.delete('a1');

    expect(await activities.getById('a1'), isNull);
    expect(ids(await repo.getAll()), ['r1']);
  });
}
