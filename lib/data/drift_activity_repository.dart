import 'package:drift/drift.dart';

import '../domain/activity.dart';
import '../domain/repositories.dart';
import 'app_database.dart';

class DriftActivityRepository implements ActivityRepository {
  DriftActivityRepository(this._db);

  final AppDatabase _db;

  @override
  Future<List<Activity>> getAll() async {
    final query = _db.select(_db.activities)
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    final rows = await query.get();
    return rows.map(_toDomain).toList();
  }

  @override
  Stream<List<Activity>> watchAll() {
    final query = _db.select(_db.activities)
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Future<Activity?> getById(String id) async {
    final query = _db.select(_db.activities)..where((t) => t.id.equals(id));
    final row = await query.getSingleOrNull();
    return row == null ? null : _toDomain(row);
  }

  @override
  Future<void> save(Activity activity) async {
    await _db.into(_db.activities).insertOnConflictUpdate(
      ActivitiesCompanion(
        id: Value(activity.id),
        name: Value(activity.name),
        weekdays: Value(_encodeDays(activity.weekdays)),
        reminderHour: Value(activity.reminderHour),
        reminderMinute: Value(activity.reminderMinute),
        isActive: Value(activity.isActive),
      ),
    );
  }

  @override
  Future<void> delete(String id) async {
    await (_db.delete(_db.activities)..where((t) => t.id.equals(id))).go();
  }

  static String _encodeDays(Set<int> days) => (days.toList()..sort()).join(',');

  static Set<int> _decodeDays(String text) =>
      text.split(',').map(int.parse).toSet();

  static Activity _toDomain(ActivityRow row) {
    return Activity(
      id: row.id,
      name: row.name,
      weekdays: _decodeDays(row.weekdays),
      reminderHour: row.reminderHour,
      reminderMinute: row.reminderMinute,
      isActive: row.isActive,
    );
  }
}
