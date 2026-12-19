import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_orange/data/app_database.dart';
import 'package:project_orange/data/drift_activity_repository.dart';
import 'package:project_orange/data/drift_focus_record_repository.dart';
import 'package:project_orange/domain/activity.dart';
import 'package:project_orange/domain/focus_record.dart';
import 'package:project_orange/domain/schedule_entry.dart';
import 'package:project_orange/domain/study_mode.dart';

/// Cria um banco no formato da versão 1 (como o app antigo deixou no disco)
/// e abre com o código novo, que precisa migrar para a versão 2.
void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(
      NativeDatabase.memory(
        setup: (rawDb) {
          rawDb.execute(
            'CREATE TABLE activities ('
                'id TEXT NOT NULL, '
                'name TEXT NOT NULL, '
                'weekdays TEXT NOT NULL, '
                'reminder_hour INTEGER NOT NULL, '
                'reminder_minute INTEGER NOT NULL, '
                'is_active INTEGER NOT NULL DEFAULT 1 '
                'CHECK (is_active IN (0, 1)), '
                'PRIMARY KEY (id))',
          );
          rawDb.execute(
            'CREATE TABLE focus_records ('
                'id TEXT NOT NULL, '
                'session_id TEXT NOT NULL, '
                'activity_id TEXT NOT NULL, '
                'date INTEGER NOT NULL, '
                'planned_min INTEGER NOT NULL, '
                'actual_min INTEGER NOT NULL, '
                'extension_min INTEGER NOT NULL DEFAULT 0, '
                'interrupted_min INTEGER NOT NULL DEFAULT 0, '
                'break_skipped INTEGER NOT NULL DEFAULT 0 '
                'CHECK (break_skipped IN (0, 1)), '
                'PRIMARY KEY (id))',
          );
          rawDb.execute(
            "INSERT INTO activities VALUES ('a1', 'Blender', '1,4', 20, 0, 1)",
          );
          rawDb.execute(
            "INSERT INTO activities VALUES ('a2', 'Música', '2', 19, 30, 0)",
          );
          rawDb.execute(
            "INSERT INTO focus_records VALUES "
                "('b1-f1', 'b1', 'a1', 1797278400, 25, 25, 10, 3, 1)",
          );
          rawDb.execute('PRAGMA user_version = 1');
        },
      ),
    );
  });

  tearDown(() => db.close());

  test('as atividades antigas viram agenda por dia', () async {
    final activities = await DriftActivityRepository(db).getAll();

    expect(activities.map((a) => a.name).toList(), ['Blender', 'Música']);

    final blender = activities[0];
    expect(blender.weekdays, {DateTime.monday, DateTime.thursday});
    expect(blender.isActive, isTrue);
    for (final entry in blender.schedule) {
      expect(entry.reminderHour, 20);
      expect(entry.reminderMinute, 0);
      expect(entry.mode, StudyMode.practiceOnly);
    }

    final music = activities[1];
    expect(music.weekdays, {DateTime.tuesday});
    expect(music.schedule.single.reminderHour, 19);
    expect(music.schedule.single.reminderMinute, 30);
    expect(music.isActive, isFalse);
  });

  test('as colunas antigas deixam de existir', () async {
    final rows = await db.customSelect('PRAGMA table_info(activities)').get();
    final columns = rows.map((r) => r.read<String>('name')).toList();

    expect(columns, unorderedEquals(['id', 'name', 'is_active']));
  });

  test('o histórico antigo continua e vira tipo foco', () async {
    final records = await DriftFocusRecordRepository(db).getAll();

    expect(records.length, 1);
    final record = records.single;
    expect(record.id, 'b1-f1');
    expect(record.kind, RecordKind.focus);
    expect(record.plannedMin, 25);
    expect(record.actualMin, 25);
    expect(record.extensionMin, 10);
    expect(record.interruptedMin, 3);
    expect(record.breakSkipped, isTrue);
  });

  test('depois de migrar dá para salvar e apagar normalmente', () async {
    final repo = DriftActivityRepository(db);

    await repo.save(
      Activity(
        id: 'a3',
        name: 'FL Studio',
        schedule: [
          ScheduleEntry(
            weekday: DateTime.friday,
            reminderHour: 21,
            reminderMinute: 0,
            mode: StudyMode.withLesson,
          ),
        ],
      ),
    );
    await repo.delete('a1');

    final all = await repo.getAll();
    expect(all.map((a) => a.name).toList(), ['FL Studio', 'Música']);
    expect(all.first.entryFor(DateTime.friday)!.mode, StudyMode.withLesson);
  });
}
