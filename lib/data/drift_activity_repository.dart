import 'package:drift/drift.dart';

import '../domain/activity.dart';
import '../domain/repositories.dart';
import '../domain/schedule_entry.dart';
import 'app_database.dart';

class DriftActivityRepository implements ActivityRepository {
  DriftActivityRepository(this._db);

  final AppDatabase _db;

  /// Atividades com a agenda, ordenadas por nome e depois por dia da semana.
  JoinedSelectStatement<HasResultSet, dynamic> _query({String? id}) {
    final query = _db.select(_db.activities).join([
      leftOuterJoin(
        _db.scheduleEntries,
        _db.scheduleEntries.activityId.equalsExp(_db.activities.id),
      ),
    ]);
    if (id != null) {
      query.where(_db.activities.id.equals(id));
    }
    query.orderBy([
      OrderingTerm.asc(_db.activities.name),
      OrderingTerm.asc(_db.scheduleEntries.weekday),
    ]);
    return query;
  }

  @override
  Future<List<Activity>> getAll() async => _fromRows(await _query().get());

  @override
  Stream<List<Activity>> watchAll() => _query().watch().map(_fromRows);

  @override
  Future<Activity?> getById(String id) async {
    final activities = _fromRows(await _query(id: id).get());
    return activities.isEmpty ? null : activities.single;
  }

  @override
  Future<void> save(Activity activity) async {
    await _db.transaction(() async {
      await _db.into(_db.activities).insertOnConflictUpdate(
        ActivitiesCompanion(
          id: Value(activity.id),
          name: Value(activity.name),
          isActive: Value(activity.isActive),
        ),
      );
      await (_db.delete(_db.scheduleEntries)
        ..where((t) => t.activityId.equals(activity.id)))
          .go();
      await _db.batch((batch) {
        batch.insertAll(_db.scheduleEntries, [
          for (final entry in activity.schedule)
            ScheduleEntriesCompanion.insert(
              activityId: activity.id,
              weekday: entry.weekday,
              reminderHour: entry.reminderHour,
              reminderMinute: entry.reminderMinute,
              mode: Value(entry.mode),
            ),
        ]);
      });
    });
  }

  @override
  Future<void> delete(String id) async {
    await _db.transaction(() async {
      await (_db.delete(_db.scheduleEntries)
        ..where((t) => t.activityId.equals(id)))
          .go();
      await (_db.delete(_db.activities)..where((t) => t.id.equals(id))).go();
    });
  }

  /// Junta as linhas do join (atividade + um dia da agenda por linha).
  /// Atividade sem nenhum dia na agenda não é válida e é ignorada.
  List<Activity> _fromRows(List<TypedResult> rows) {
    final order = <String>[];
    final activities = <String, ActivityRow>{};
    final entries = <String, List<ScheduleEntryRow>>{};

    for (final row in rows) {
      final activity = row.readTable(_db.activities);
      if (!activities.containsKey(activity.id)) {
        activities[activity.id] = activity;
        order.add(activity.id);
      }
      final entry = row.readTableOrNull(_db.scheduleEntries);
      if (entry != null) {
        (entries[activity.id] ??= []).add(entry);
      }
    }

    return [
      for (final id in order)
        if (entries[id] != null) _toDomain(activities[id]!, entries[id]!),
    ];
  }

  static Activity _toDomain(ActivityRow row, List<ScheduleEntryRow> entries) {
    return Activity(
      id: row.id,
      name: row.name,
      isActive: row.isActive,
      schedule: [
        for (final entry in entries)
          ScheduleEntry(
            weekday: entry.weekday,
            reminderHour: entry.reminderHour,
            reminderMinute: entry.reminderMinute,
            mode: entry.mode,
          ),
      ],
    );
  }
}