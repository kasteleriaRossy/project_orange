import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// Os nomes das linhas (ActivityRow e FocusRecordRow) evitam choque com as
/// classes Activity e FocusRecord do domínio.
@DataClassName('ActivityRow')
class Activities extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();

  /// Dias da semana separados por vírgula, de 1 (segunda) a 7 (domingo).
  TextColumn get weekdays => text()();
  IntColumn get reminderHour => integer()();
  IntColumn get reminderMinute => integer()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('FocusRecordRow')
class FocusRecords extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId => text()();
  TextColumn get activityId => text()();
  DateTimeColumn get date => dateTime()();
  IntColumn get plannedMin => integer()();
  IntColumn get actualMin => integer()();
  IntColumn get extensionMin => integer().withDefault(const Constant(0))();
  IntColumn get interruptedMin => integer().withDefault(const Constant(0))();
  BoolColumn get breakSkipped =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [Activities, FocusRecords])
class AppDatabase extends _$AppDatabase {
  /// Sem argumento, abre o banco do app no disco. Os testes passam um banco
  /// em memória.
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'project_orange',
      native: const DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
      ),
    );
  }
}