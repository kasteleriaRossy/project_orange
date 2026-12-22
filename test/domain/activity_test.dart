import 'package:flutter_test/flutter_test.dart';
import 'package:project_orange/domain/activity.dart';
import 'package:project_orange/domain/schedule_entry.dart';
import 'package:project_orange/domain/study_mode.dart';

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

  Activity make({String name = 'Blender', List<ScheduleEntry>? schedule}) {
    return Activity(
      id: 'a1',
      name: name,
      schedule: schedule ?? [entry(DateTime.monday), entry(DateTime.thursday)],
    );
  }

  test('ocorre só nos dias da agenda', () {
    final a = make();
    expect(a.occursOn(DateTime(2026, 12, 14)), isTrue); // segunda
    expect(a.occursOn(DateTime(2026, 12, 15)), isFalse); // terça
    expect(a.occursOn(DateTime(2026, 12, 17)), isTrue); // quinta
  });

  test('atividade inativa nunca ocorre', () {
    final a = make().copyWith(isActive: false);
    expect(a.occursOn(DateTime(2026, 12, 14)), isFalse);
  });

  test('everyDay cobre os 7 dias', () {
    final a = make(schedule: [for (final d in Activity.everyDay) entry(d)]);
    for (var d = 14; d <= 20; d++) {
      expect(a.occursOn(DateTime(2026, 12, d)), isTrue);
    }
  });

  test('o nome é aparado', () {
    expect(make(name: '  Blender  ').name, 'Blender');
  });

  test('rejeita nome vazio', () {
    expect(() => make(name: '   '), throwsArgumentError);
  });

  test('rejeita agenda vazia', () {
    expect(() => make(schedule: []), throwsArgumentError);
  });

  test('rejeita o mesmo dia duas vezes', () {
    expect(
          () => make(schedule: [entry(1), entry(1, hour: 21)]),
      throwsArgumentError,
    );
  });

  test('a agenda sai ordenada por dia da semana', () {
    final a = make(schedule: [entry(4), entry(1)]);
    expect(a.schedule.map((e) => e.weekday).toList(), [1, 4]);
  });

  test('entryFor devolve o horário e o modo de cada dia', () {
    final a = make(
      schedule: [
        entry(1, mode: StudyMode.withLesson),
        entry(6, hour: 14, minute: 30),
      ],
    );

    expect(a.entryFor(1)!.mode, StudyMode.withLesson);
    expect(a.entryFor(1)!.reminderHour, 20);
    expect(a.entryFor(6)!.mode, StudyMode.practiceOnly);
    expect(a.entryFor(6)!.reminderHour, 14);
    expect(a.entryFor(6)!.reminderMinute, 30);
    expect(a.entryFor(2), isNull);
  });

  test('weekdays lista os dias da agenda', () {
    expect(make().weekdays, {DateTime.monday, DateTime.thursday});
  });

  test('copyWith troca só o que foi pedido', () {
    final a = make().copyWith(name: 'FL Studio');
    expect(a.name, 'FL Studio');
    expect(a.id, 'a1');
    expect(a.schedule.length, 2);
  });

  test('ScheduleEntry rejeita dia e horário inválidos', () {
    expect(() => entry(0), throwsArgumentError);
    expect(() => entry(8), throwsArgumentError);
    expect(() => entry(1, hour: 24), throwsArgumentError);
    expect(() => entry(1, minute: 60), throwsArgumentError);
  });

  test('o modo padrão de um dia é só prática', () {
    final e = ScheduleEntry(weekday: 1, reminderHour: 20, reminderMinute: 0);
    expect(e.mode, StudyMode.practiceOnly);
  });
}