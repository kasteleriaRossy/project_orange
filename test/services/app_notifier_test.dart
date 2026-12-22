import 'package:flutter_test/flutter_test.dart';
import 'package:project_orange/services/app_notifier.dart';
import 'package:project_orange/services/timer_engine.dart';

void main() {
  test('avisa o que precisa da atenção do usuário', () {
    const types = [
      BlockEventType.lessonWarning,
      BlockEventType.focusWarning,
      BlockEventType.focusTimeUp,
      BlockEventType.breakStarted,
      BlockEventType.breakEnded,
      BlockEventType.blockCompleted,
      BlockEventType.longBreakEnded,
    ];
    for (final type in types) {
      expect(shouldNotify(type), isTrue, reason: type.name);
    }
  });

  test('não avisa o que o próprio usuário acabou de provocar', () {
    const types = [
      BlockEventType.lessonStarted,
      BlockEventType.focusStarted,
      BlockEventType.longBreakStarted,
    ];
    for (final type in types) {
      expect(shouldNotify(type), isFalse, reason: type.name);
    }
  });

  test('o notificador vazio não faz nada e não falha', () async {
    await const NoopNotifier().show(id: 1, title: 'título', body: 'texto');
  });
}
