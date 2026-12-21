import 'package:flutter_test/flutter_test.dart';
import 'package:project_orange/domain/settings.dart';
import 'package:project_orange/presentation/timer/timer_formatters.dart';
import 'package:project_orange/services/timer_engine.dart';

void main() {
  final settings = Settings();

  BlockEvent event(BlockEventType type, {int? index}) {
    return BlockEvent(
      type: type,
      at: DateTime(2026, 12, 14, 20),
      segmentIndex: index,
    );
  }

  test('formatClock mostra minutos e segundos', () {
    expect(formatClock(Duration.zero), '00:00');
    expect(formatClock(const Duration(seconds: 65)), '01:05');
    expect(formatClock(const Duration(minutes: 25)), '25:00');
    expect(formatClock(const Duration(seconds: -5)), '00:00');
  });

  test('formatClock mostra horas quando passa de 60 min', () {
    expect(formatClock(const Duration(seconds: 3725)), '1:02:05');
    expect(formatClock(const Duration(hours: 2)), '2:00:00');
  });

  test('o aviso do foco usa o tempo das configurações', () {
    expect(
      eventMessage(event(BlockEventType.focusWarning), settings),
      'Faltam 2 minutos para o fim do foco.',
    );
  });

  test('o início da aula não gera aviso', () {
    expect(eventMessage(event(BlockEventType.lessonStarted), settings), isNull);
  });

  test('o início do foco mostra o número do foco', () {
    expect(
      eventMessage(event(BlockEventType.focusStarted, index: 1), settings),
      'Foco 2 começou. Bom estudo!',
    );
  });

  test('o aviso da aula usa o tempo das configurações', () {
    expect(
      eventMessage(event(BlockEventType.lessonWarning), settings),
      'O bloco termina em 15 minutos. Termine a aula para sobrar tempo de foco.',
    );
  });

  test('todos os outros eventos têm mensagem', () {
    for (final type in BlockEventType.values) {
      if (type == BlockEventType.lessonStarted) continue;
      expect(
        eventMessage(event(type), settings),
        isNotNull,
        reason: type.name,
      );
    }
  });
}