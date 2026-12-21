import 'package:flutter_test/flutter_test.dart';
import 'package:project_orange/domain/activity.dart';
import 'package:project_orange/domain/schedule_entry.dart';
import 'package:project_orange/domain/study_mode.dart';

void main() {
  final blender = Activity(
    id: 'a1',
    name: 'Blender',
    schedule: [
      ScheduleEntry(
        weekday: DateTime.monday,
        reminderHour: 20,
        reminderMinute: 0,
        mode: StudyMode.withLesson,
      ),
      ScheduleEntry(
        weekday: DateTime.saturday,
        reminderHour: 14,
        reminderMinute: 30,
      ),
    ],
  );

  test('o modo do dia vem da agenda', () {
    expect(blender.modeOn(DateTime(2026, 12, 14)), StudyMode.withLesson);
  });

  test('um dia de só prática na agenda continua só prática', () {
    expect(blender.modeOn(DateTime(2026, 12, 19)), StudyMode.practiceOnly);
  });

  test('um dia fora da agenda começa em só prática', () {
    expect(blender.modeOn(DateTime(2026, 12, 15)), StudyMode.practiceOnly);
  });
}
