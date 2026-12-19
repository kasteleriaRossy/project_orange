import '../../domain/schedule_entry.dart';
import '../../domain/study_mode.dart';

const List<String> _shortNames = [
  'Seg',
  'Ter',
  'Qua',
  'Qui',
  'Sex',
  'Sáb',
  'Dom',
];

const List<String> _longNames = [
  'Segunda',
  'Terça',
  'Quarta',
  'Quinta',
  'Sexta',
  'Sábado',
  'Domingo',
];

/// Nome curto do dia, de 1 (segunda) a 7 (domingo).
String weekdayShortName(int weekday) => _shortNames[weekday - 1];

/// Nome completo do dia, de 1 (segunda) a 7 (domingo).
String weekdayLongName(int weekday) => _longNames[weekday - 1];

/// "Seg, Qui" ou "Todos os dias".
String formatWeekdays(Set<int> weekdays) {
  if (weekdays.length == 7) return 'Todos os dias';
  final sorted = weekdays.toList()..sort();
  return sorted.map(weekdayShortName).join(', ');
}

/// "08:05".
String formatTime(int hour, int minute) {
  return '${hour.toString().padLeft(2, '0')}:'
      '${minute.toString().padLeft(2, '0')}';
}

/// "com aula" ou "só prática".
String modeLabel(StudyMode mode) {
  return mode == StudyMode.withLesson ? 'com aula' : 'só prática';
}

/// Resumo da agenda. Se todos os dias têm o mesmo horário e o mesmo modo,
/// fica curto ("Seg, Qui · 20:00"). Senão lista cada dia
/// ("Seg 20:00 (aula) · Sáb 14:30").
String formatSchedule(List<ScheduleEntry> schedule) {
  final entries = [...schedule]
    ..sort((a, b) => a.weekday.compareTo(b.weekday));
  final first = entries.first;
  final sameTime = entries.every(
        (e) =>
    e.reminderHour == first.reminderHour &&
        e.reminderMinute == first.reminderMinute,
  );
  final sameMode = entries.every((e) => e.mode == first.mode);

  if (sameTime && sameMode) {
    final days = formatWeekdays({for (final e in entries) e.weekday});
    final time = formatTime(first.reminderHour, first.reminderMinute);
    final lesson = first.mode == StudyMode.withLesson ? ' · Com aula' : '';
    return '$days · $time$lesson';
  }

  return entries.map((e) {
    final time = formatTime(e.reminderHour, e.reminderMinute);
    final lesson = e.mode == StudyMode.withLesson ? ' (aula)' : '';
    return '${weekdayShortName(e.weekday)} $time$lesson';
  }).join(' · ');
}