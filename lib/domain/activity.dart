import 'schedule_entry.dart';
import 'study_mode.dart';
import 'validation.dart';

/// Atividade de estudo, por exemplo "Blender", com uma agenda semanal.
/// Cada dia da agenda tem seu horário e seu modo (RN08).
class Activity {
  Activity({
    required this.id,
    required String name,
    required List<ScheduleEntry> schedule,
    this.isActive = true,
  })  : name = name.trim(),
        schedule = List<ScheduleEntry>.unmodifiable(
          [...schedule]..sort((a, b) => a.weekday.compareTo(b.weekday)),
        ) {
    ensure(id.isNotEmpty, 'id não pode ser vazio');
    ensure(this.name.isNotEmpty, 'nome não pode ser vazio');
    ensure(this.schedule.isNotEmpty, 'escolha ao menos um dia da semana');
    ensure(
      this.schedule.map((e) => e.weekday).toSet().length ==
          this.schedule.length,
      'cada dia da semana só pode aparecer uma vez',
    );
  }

  /// Todos os dias da semana.
  static Set<int> get everyDay => {1, 2, 3, 4, 5, 6, 7};

  final String id;
  final String name;

  /// Agenda, ordenada por dia da semana.
  final List<ScheduleEntry> schedule;
  final bool isActive;

  /// Dias da semana em que a atividade acontece.
  Set<int> get weekdays => {for (final entry in schedule) entry.weekday};

  /// A entrada da agenda para o dia da semana, ou null se for dia de descanso.
  ScheduleEntry? entryFor(int weekday) {
    for (final entry in schedule) {
      if (entry.weekday == weekday) {
        return entry;
      }
    }
    return null;
  }

  /// A atividade acontece neste dia? (atividade inativa nunca acontece)
  bool occursOn(DateTime day) => isActive && entryFor(day.weekday) != null;

  /// Modo padrão do bloco neste dia (RN11): o da agenda, ou só prática se o
  /// dia não está na agenda.
  StudyMode modeOn(DateTime day) =>
      entryFor(day.weekday)?.mode ?? StudyMode.practiceOnly;

  Activity copyWith({
    String? name,
    List<ScheduleEntry>? schedule,
    bool? isActive,
  }) {
    return Activity(
      id: id,
      name: name ?? this.name,
      schedule: schedule ?? this.schedule,
      isActive: isActive ?? this.isActive,
    );
  }
}