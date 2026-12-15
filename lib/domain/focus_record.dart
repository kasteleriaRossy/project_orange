import 'validation.dart';

/// Registro de um foco concluído (base do histórico, RN09).
class FocusRecord {
  FocusRecord({
    required this.id,
    required this.sessionId,
    required this.activityId,
    required this.date,
    required this.plannedMin,
    required this.actualMin,
    this.extensionMin = 0,
    this.interruptedMin = 0,
    this.breakSkipped = false,
  }) {
    ensure(id.isNotEmpty, 'id não pode ser vazio');
    ensure(sessionId.isNotEmpty, 'sessionId não pode ser vazio');
    ensure(activityId.isNotEmpty, 'activityId não pode ser vazio');
    ensure(plannedMin > 0, 'plannedMin deve ser maior que zero');
    ensure(actualMin >= 0, 'actualMin não pode ser negativo');
    ensure(extensionMin >= 0, 'extensionMin não pode ser negativo');
    ensure(interruptedMin >= 0, 'interruptedMin não pode ser negativo');
  }

  final String id;
  final String sessionId;
  final String activityId;
  final DateTime date;
  final int plannedMin;
  final int actualMin;
  final int extensionMin;
  final int interruptedMin;
  final bool breakSkipped;
}
