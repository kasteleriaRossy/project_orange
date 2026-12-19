import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/focus_record.dart' show RecordKind;
import '../domain/study_mode.dart';

part 'app_database.g.dart';

/// Os nomes das linhas (ActivityRow, ScheduleEntryRow e FocusRecordRow)
/// evitam choque com as classes do domínio.
@DataClassName('ActivityRow')
class Activities extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Um dia da agenda de uma atividade, com horário e modo próprios (RN08).
@DataClassName('ScheduleEntryRow')
class ScheduleEntries extends Table {
  TextColumn get activityId => text()();

  /// De 1 (segunda) a 7 (domingo).
  IntColumn get weekday => integer()();
  IntColumn get reminderHour => integer()();
  IntColumn get reminderMinute => integer()();
  TextColumn get mode => textEnum<StudyMode>()
      .withDefault(const Constant('practiceOnly'))();

  @override
  Set<Column> get primaryKey => {activityId, weekday};
}

@DataClassName('FocusRecordRow')
class FocusRecords extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId => text()();
  TextColumn get activityId => text()();
  DateTimeColumn get date => dateTime()();
  TextColumn get kind =>
      textEnum<RecordKind>().withDefault(const Constant('focus'))();
  IntColumn get plannedMin => integer()();
  IntColumn get actualMin => integer()();
  IntColumn get extensionMin => integer().withDefault(const Constant(0))();
  IntColumn get interruptedMin => integer().withDefault(const Constant(0))();
  BoolColumn get breakSkipped =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [Activities, ScheduleEntries, FocusRecords])
class AppDatabase extends _$AppDatabase {
  /// Sem argumento, abre o banco do app no disco. Os testes passam um banco
  /// em memória.
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (m) => m.createAll(),
      onUpgrade: (m, from, to) async {
        if (from < 2) {
          await transaction(() => _upgradeToV2(m));
        }
      },
    );
  }

  /// Versão 1 -> 2: a agenda sai de dentro da atividade (dias soltos e um
  /// horário só) para uma linha por dia, e o histórico ganha o tipo.
  Future<void> _upgradeToV2(Migrator m) async {
    // 1. Lê as atividades antigas antes de remover as colunas.
    final old = await customSelect(
      'SELECT id, weekdays, reminder_hour, reminder_minute FROM activities',
    ).get();

    // 2. Cria a agenda por dia e copia os dias antigos, no modo só prática.
    await m.createTable(scheduleEntries);
    for (final row in old) {
      final id = row.read<String>('id');
      final hour = row.read<int>('reminder_hour');
      final minute = row.read<int>('reminder_minute');
      final days =
      row.read<String>('weekdays').split(',').where((d) => d.isNotEmpty);
      for (final day in days) {
        await into(scheduleEntries).insertOnConflictUpdate(
          ScheduleEntriesCompanion.insert(
            activityId: id,
            weekday: int.parse(day),
            reminderHour: hour,
            reminderMinute: minute,
          ),
        );
      }
    }

    // 3. Remove as colunas antigas da atividade.
    await customStatement('ALTER TABLE activities DROP COLUMN weekdays');
    await customStatement('ALTER TABLE activities DROP COLUMN reminder_hour');
    await customStatement('ALTER TABLE activities DROP COLUMN reminder_minute');

    // 4. O histórico ganha o tipo; os registros antigos viram foco.
    await m.addColumn(focusRecords, focusRecords.kind);
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'project_orange',
      native: const DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
      ),
    );
  }
}