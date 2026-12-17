import 'package:project_orange/domain/activity.dart';
import 'package:project_orange/domain/schedule_entry.dart';
import 'package:project_orange/domain/study_mode.dart';

/// Cria uma atividade de teste com o mesmo horário e modo em todos os dias.
Activity makeActivity(
    String id,
    String name, {
      Set<int>? days,
      int hour = 20,
      int minute = 0,
      StudyMode mode = StudyMode.practiceOnly,
      bool isActive = true,
    }) {
  return Activity(
    id: id,
    name: name,
    schedule: [
      for (final day in days ?? {DateTime.monday, DateTime.thursday})
        ScheduleEntry(
          weekday: day,
          reminderHour: hour,
          reminderMinute: minute,
          mode: mode,
        ),
    ],
    isActive: isActive,
  );
}
