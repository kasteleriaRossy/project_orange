import '../../domain/settings.dart';
import '../../services/timer_engine.dart';

/// "25:00", ou "1:02:05" quando passa de uma hora.
String formatClock(Duration duration) {
  final total = duration.inSeconds < 0 ? 0 : duration.inSeconds;
  final hours = total ~/ 3600;
  final minutes = (total % 3600) ~/ 60;
  final seconds = total % 60;
  final mm = minutes.toString().padLeft(2, '0');
  final ss = seconds.toString().padLeft(2, '0');
  return hours > 0 ? '$hours:$mm:$ss' : '$mm:$ss';
}

/// Texto do aviso para um evento do motor, ou null se ele não precisa de aviso.
String? eventMessage(BlockEvent event, Settings settings) {
  return switch (event.type) {
    BlockEventType.lessonStarted => null,
    BlockEventType.lessonWarning =>
    'O bloco termina em ${settings.lessonWarningLeadMin} minutos. '
        'Termine a aula para sobrar tempo de foco.',
    BlockEventType.focusStarted =>
    'Foco ${(event.segmentIndex ?? 0) + 1} começou. Bom estudo!',
    BlockEventType.focusWarning =>
    'Faltam ${settings.warningLeadMin} minutos para o fim do foco.',
    BlockEventType.focusTimeUp =>
    'O tempo do foco acabou. Conclua ou estenda.',
    BlockEventType.breakStarted =>
    'Hora da pausa. Levante, beba água, descanse os olhos.',
    BlockEventType.breakEnded => 'A pausa acabou. Vamos para o próximo foco!',
    BlockEventType.blockCompleted => 'Bloco concluído!',
    BlockEventType.longBreakStarted => 'A pausa longa começou.',
    BlockEventType.longBreakEnded => 'A pausa longa acabou.',
  };
}
