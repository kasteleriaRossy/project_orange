import 'package:flutter_test/flutter_test.dart';
import 'package:project_orange/presentation/activities/activity_formatters.dart';

void main() {
  test('weekdayShortName vai de Seg a Dom', () {
    expect(weekdayShortName(1), 'Seg');
    expect(weekdayShortName(6), 'Sáb');
    expect(weekdayShortName(7), 'Dom');
  });

  test('formatWeekdays ordena os dias e resume a semana inteira', () {
    expect(formatWeekdays({4, 1}), 'Seg, Qui');
    expect(formatWeekdays({1, 2, 3, 4, 5}), 'Seg, Ter, Qua, Qui, Sex');
    expect(formatWeekdays({1, 2, 3, 4, 5, 6, 7}), 'Todos os dias');
  });

  test('formatTime completa com zero à esquerda', () {
    expect(formatTime(8, 5), '08:05');
    expect(formatTime(20, 0), '20:00');
  });
}
