import 'validation.dart';

/// Atividade de estudo, por exemplo "Blender", repetida em dias da semana.
/// Os dias seguem DateTime.monday (1) até DateTime.sunday (7).
class Activity {
  Activity({
    required this.id,
    required String name,
    required Set<int> weekdays,
    required this.reminderHour,
    required this.reminderMinute,
    this.isActive = true,
  })  : name = name.trim(),
        weekdays = Set<int>.unmodifiable(weekdays) {
    ensure(id.isNotEmpty, 'id não pode ser vazio');
    ensure(this.name.isNotEmpty, 'nome não pode ser vazio');
    ensure(this.weekdays.isNotEmpty, 'escolha ao menos um dia da semana');
    ensure(
      this.weekdays.every((d) => d >= DateTime.monday && d <= DateTime.sunday),
      'os dias devem ir de 1 (segunda) a 7 (domingo)',
    );
    ensure(reminderHour >= 0 && reminderHour <= 23, 'hora deve ir de 0 a 23');
    ensure(
      reminderMinute >= 0 && reminderMinute <= 59,
      'minuto deve ir de 0 a 59',
    );
  }

  /// Todos os dias da semana.
  static Set<int> get everyDay => {1, 2, 3, 4, 5, 6, 7};

  final String id;
  final String name;
  final Set<int> weekdays;
  final int reminderHour;
  final int reminderMinute;
  final bool isActive;

  /// A atividade acontece neste dia? (atividade inativa nunca acontece)
  bool occursOn(DateTime day) => isActive && weekdays.contains(day.weekday);

  Activity copyWith({
    String? name,
    Set<int>? weekdays,
    int? reminderHour,
    int? reminderMinute,
    bool? isActive,
  }) {
    return Activity(
      id: id,
      name: name ?? this.name,
      weekdays: weekdays ?? this.weekdays,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      isActive: isActive ?? this.isActive,
    );
  }
}
