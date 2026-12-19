import 'package:flutter_test/flutter_test.dart';
import 'package:project_orange/domain/schedule_entry.dart';
import 'package:project_orange/domain/study_mode.dart';
import 'package:project_orange/presentation/activities/activity_formatters.dart';

void main() {
  ScheduleEntry entry(
      int weekday, {
        int hour = 20,
        int minute = 0,
        StudyMode mode = StudyMode.practiceOnly,
      }) {
    return ScheduleEntry(
      weekday: weekday,
      reminderHour: hour,
      reminderMinute: minute,
      mode: mode,
    );
  }

  test('agenda uniforme fica curta', () {
    expect(formatSchedule([entry(1), entry(4)]), 'Seg, Qui · 20:00');
  });

  test('todos os dias com o mesmo horário', () {
    final all = [for (var d = 1; d <= 7; d++) entry(d, hour: 21, minute: 30)];
    expect(formatSchedule(all), 'Todos os dias · 21:30');
  });

  test('agenda uniforme com aula mostra o modo', () {
    final schedule = [
      entry(1, mode: StudyMode.withLesson),
      entry(4, mode: StudyMode.withLesson),
    ];
    expect(formatSchedule(schedule), 'Seg, Qui · 20:00 · Com aula');
  });

  test('modos diferentes listam cada dia', () {
    final schedule = [
      entry(6),
      entry(1, mode: StudyMode.withLesson),
      entry(4, mode: StudyMode.withLesson),
    ];
    expect(
      formatSchedule(schedule),
      'Seg 20:00 (aula) · Qui 20:00 (aula) · Sáb 20:00',
    );
  });

  test('horários diferentes listam cada dia', () {
    final schedule = [entry(1), entry(6, hour: 14, minute: 30)];
    expect(formatSchedule(schedule), 'Seg 20:00 · Sáb 14:30');
  });
}