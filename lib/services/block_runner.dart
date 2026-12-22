import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/block_session.dart';
import '../domain/focus_record.dart';
import '../domain/repositories.dart';
import '../domain/settings.dart';
import 'timer_engine.dart';

/// Põe o [TimerEngine] para andar: chama o tick a cada segundo, grava no
/// banco cada aula e cada foco assim que o motor os fecha, e avisa a tela
/// quando algo muda.
class BlockRunner extends ChangeNotifier {
  BlockRunner({
    required BlockSession block,
    required this.records,
    Settings? settings,
    DateTime Function()? clock,
    this.tickInterval = const Duration(seconds: 1),
    this.onNotice,
  }) : settings = settings ?? Settings() {
    engine = TimerEngine(
      block: block,
      settings: this.settings,
      clock: clock,
      onEvent: _onEvent,
    );
  }

  /// Onde o histórico é gravado.
  final FocusRecordRepository records;
  final Duration tickInterval;
  /// Chamado a cada evento do motor (por exemplo, para mostrar notificações).
  final void Function(BlockEvent event)? onNotice;
  final Settings settings;
  late final TimerEngine engine;

  /// Último aviso do motor. Uma ação do usuário limpa o aviso.
  BlockEvent? lastEvent;

  /// Erro ao gravar o histórico, se houve.
  Object? saveError;

  Timer? _timer;
  int _savedCount = 0;
  bool _disposed = false;

  /// O que a tela mostrou da última vez. O tick só avisa a tela quando o que
  /// ela mostraria agora é diferente disso.
  String _shown = '';

  /// O bloco acabou (encerrado ou cancelado)?
  bool get isOver =>
      engine.state == TimerState.finished ||
          engine.state == TimerState.cancelled;

  /// Tempo que falta na fase atual, arredondado para cima em segundos: um
  /// foco de 25 min mostra 25:00 no primeiro segundo, e não 24:59.
  Duration get remaining {
    final millis = engine.remaining.inMilliseconds;
    return Duration(seconds: (millis + 999) ~/ 1000);
  }

  /// Sair agora abandonaria algo em andamento? Se sim, a tela pede confirmação.
  bool get needsConfirmationToLeave {
    switch (engine.state) {
      case TimerState.lesson:
      case TimerState.lessonPaused:
      case TimerState.focusing:
      case TimerState.paused:
      case TimerState.focusEnded:
      case TimerState.resting:
        return true;
      case TimerState.ready:
      case TimerState.blockDone:
      case TimerState.longBreak:
      case TimerState.finished:
      case TimerState.cancelled:
        return false;
    }
  }

  /// Começa o bloco e liga o relógio de 1 segundo.
  void start() {
    _run(engine.start);
    _timer = Timer.periodic(tickInterval, (_) => tick());
  }

  /// Avança o motor. Só avisa a tela se algo visível mudou desde a última vez
  /// que ela foi avisada.
  void tick() {
    if (_disposed) return;
    engine.tick();
    _persistNewRecords();
    if (isOver) _timer?.cancel();
    if (_signature() != _shown) _notify();
  }

  void pause() => _run(engine.pause);
  void resume() => _run(engine.resume);
  void finishLesson() => _run(engine.finishLesson);
  void finishFocus() => _run(engine.finishFocus);
  void extend() => _run(engine.extend);
  void skipBreak() => _run(engine.skipBreak);
  void startLongBreak(int minutes) {
    _run(() => engine.startLongBreak(minutes: minutes));
  }

  void finish() => _run(engine.finish);
  void cancel() => _run(engine.cancel);

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }

  // ---------------------------------------------------------------- interno

  /// Roda uma ação do usuário. Se a tela estava desatualizada (o estado mudou
  /// no mesmo instante), o motor recusa com StateError e só atualizamos.
  void _run(void Function() action) {
    if (_disposed) return;
    lastEvent = null;
    try {
      action();
    } on StateError {
      // Ação fora de hora: ignora e redesenha.
    }
    _persistNewRecords();
    if (isOver) _timer?.cancel();
    _notify();
  }

  void _notify() {
    _shown = _signature();
    notifyListeners();
  }

  void _onEvent(BlockEvent event) {
    lastEvent = event;
    onNotice?.call(event);
  }

  /// Grava só os registros novos, uma vez cada.
  void _persistNewRecords() {
    final all = engine.records;
    if (all.length <= _savedCount) return;
    final fresh = all.sublist(_savedCount);
    _savedCount = all.length;
    unawaited(_save(fresh));
  }

  Future<void> _save(List<FocusRecord> fresh) async {
    try {
      await records.saveAll(fresh);
    } on Object catch (error) {
      saveError = error;
      if (!_disposed) _notify();
    }
  }

  /// Resumo do que a tela mostra agora.
  String _signature() {
    return '${engine.state.name}|${remaining.inSeconds}|'
        '${engine.lessonElapsed.inSeconds}|${engine.currentIndex}|'
        '${engine.extensionsLeft}|${engine.records.length}|'
        '${lastEvent?.type.name}|${saveError != null}';
  }
}