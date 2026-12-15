import 'package:flutter_test/flutter_test.dart';
import 'package:project_orange/domain/activity.dart';

void main() {
  Activity make({
    String name = 'Blender',
    Set<int>? weekdays,
    int hour = 20,
    int minute = 0,
  }) {
    return Activity(
      id: 'a1',
      name: name,
      weekdays: weekdays ?? {DateTime.monday, DateTime.thursday},
      reminderHour: hour,
      reminderMinute: minute,
    );
  }

  test('ocorre só nos dias escolhidos', () {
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
    final a = make(weekdays: Activity.everyDay);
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

  test('rejeita lista de dias vazia', () {
    expect(() => make(weekdays: <int>{}), throwsArgumentError);
  });

  test('rejeita dia fora de 1 a 7', () {
    expect(() => make(weekdays: {8}), throwsArgumentError);
    expect(() => make(weekdays: {0}), throwsArgumentError);
  });

  test('rejeita horário inválido', () {
    expect(() => make(hour: 24), throwsArgumentError);
    expect(() => make(minute: 60), throwsArgumentError);
  });

  test('copyWith troca só o que foi pedido', () {
    final a = make().copyWith(name: 'FL Studio');
    expect(a.name, 'FL Studio');
    expect(a.id, 'a1');
    expect(a.reminderHour, 20);
  });
}
