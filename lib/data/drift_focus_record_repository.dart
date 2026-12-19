import 'package:drift/drift.dart';

import '../domain/focus_record.dart';
import '../domain/repositories.dart';
import 'app_database.dart';

class DriftFocusRecordRepository implements FocusRecordRepository {
  DriftFocusRecordRepository(this._db);

  final AppDatabase _db;

  @override
  Future<void> saveAll(List<FocusRecord> records) async {
    await _db.batch((batch) {
      batch.insertAllOnConflictUpdate(_db.focusRecords, [
        for (final r in records)
          FocusRecordsCompanion(
            id: Value(r.id),
            sessionId: Value(r.sessionId),
            activityId: Value(r.activityId),
            date: Value(r.date),
            kind: Value(r.kind),
            plannedMin: Value(r.plannedMin),
            actualMin: Value(r.actualMin),
            extensionMin: Value(r.extensionMin),
            interruptedMin: Value(r.interruptedMin),
            breakSkipped: Value(r.breakSkipped),
          ),
      ]);
    });
  }

  @override
  Future<List<FocusRecord>> getAll() async {
    final query = _db.select(_db.focusRecords)
      ..orderBy([(t) => OrderingTerm.asc(t.date)]);
    final rows = await query.get();
    return rows.map(_toDomain).toList();
  }

  @override
  Future<List<FocusRecord>> getByActivity(String activityId) async {
    final query = _db.select(_db.focusRecords)
      ..where((t) => t.activityId.equals(activityId))
      ..orderBy([(t) => OrderingTerm.asc(t.date)]);
    final rows = await query.get();
    return rows.map(_toDomain).toList();
  }

  @override
  Future<List<FocusRecord>> getBetween(DateTime from, DateTime to) async {
    final query = _db.select(_db.focusRecords)
      ..where(
            (t) => t.date.isBiggerOrEqualValue(from) & t.date.isSmallerThanValue(to),
      )
      ..orderBy([(t) => OrderingTerm.asc(t.date)]);
    final rows = await query.get();
    return rows.map(_toDomain).toList();
  }

  static FocusRecord _toDomain(FocusRecordRow row) {
    return FocusRecord(
      id: row.id,
      sessionId: row.sessionId,
      activityId: row.activityId,
      date: row.date,
      kind: row.kind,
      plannedMin: row.plannedMin,
      actualMin: row.actualMin,
      extensionMin: row.extensionMin,
      interruptedMin: row.interruptedMin,
      breakSkipped: row.breakSkipped,
    );
  }
}