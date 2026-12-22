import 'timer_engine.dart';

/// Mostra avisos ao usuário fora da tela do app (notificações do sistema).
abstract class AppNotifier {
  Future<void> show({
    required int id,
    required String title,
    required String body,
  });
}

/// Não faz nada. É o padrão nos testes e nas plataformas ainda sem suporte.
class NoopNotifier implements AppNotifier {
  const NoopNotifier();

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
  }) async {}
}

/// Quais eventos do motor merecem uma notificação (RN07). Os que o próprio
/// usuário acabou de provocar (começar a aula, o foco ou a pausa longa) não.
bool shouldNotify(BlockEventType type) {
  return switch (type) {
    BlockEventType.lessonWarning ||
    BlockEventType.focusWarning ||
    BlockEventType.focusTimeUp ||
    BlockEventType.breakStarted ||
    BlockEventType.breakEnded ||
    BlockEventType.blockCompleted ||
    BlockEventType.longBreakEnded =>
    true,
    BlockEventType.lessonStarted ||
    BlockEventType.focusStarted ||
    BlockEventType.longBreakStarted =>
    false,
  };
}
