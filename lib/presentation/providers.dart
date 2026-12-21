import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/app_database.dart';
import '../data/drift_activity_repository.dart';
import '../data/drift_focus_record_repository.dart';
import '../domain/activity.dart';
import '../domain/repositories.dart';

/// Banco local do app. Fecha sozinho quando o app encerra.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final activityRepositoryProvider = Provider<ActivityRepository>(
      (ref) => DriftActivityRepository(ref.watch(appDatabaseProvider)),
);

final focusRecordRepositoryProvider = Provider<FocusRecordRepository>(
      (ref) => DriftFocusRecordRepository(ref.watch(appDatabaseProvider)),
);

/// Lista de atividades, sempre atualizada.
final activitiesProvider = StreamProvider<List<Activity>>(
      (ref) => ref.watch(activityRepositoryProvider).watchAll(),
);