import 'study_mode.dart';
import 'validation.dart';

/// Um dia da agenda de uma atividade: horário do lembrete e modo padrão (RN08).
/// Os dias seguem DateTime.monday (1) até DateTime.sunday (7).
class ScheduleEntry {
  ScheduleEntry({
    required this.weekday,
    required this.reminderHour,
    required this.reminderMinute,
    this.mode = StudyMode.practiceOnly,
  }) {
    ensure(
      weekday >= DateTime.monday && weekday <= DateTime.sunday,
      'o dia deve ir de 1 (segunda) a 7 (domingo)',
    );
    ensure(reminderHour >= 0 && reminderHour <= 23, 'hora deve ir de 0 a 23');
    ensure(
      reminderMinute >= 0 && reminderMinute <= 59,
      'minuto deve ir de 0 a 59',
    );
  }

  final int weekday;
  final int reminderHour;
  final int reminderMinute;
  final StudyMode mode;

  ScheduleEntry copyWith({
    int? weekday,
    int? reminderHour,
    int? reminderMinute,
    StudyMode? mode,
  }) {
    return ScheduleEntry(
      weekday: weekday ?? this.weekday,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      mode: mode ?? this.mode,
    );
  }
}
