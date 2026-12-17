import 'dart:math';

import '../domain/block_planner.dart';
import '../domain/block_session.dart';
import '../domain/focus_record.dart';
import '../domain/segment.dart';
import '../domain/settings.dart';
import '../domain/study_mode.dart';
import '../domain/validation.dart';

/// Estados do timer. O planejamento acontece antes, na tela do planejador,
/// e os estados finais [finished] e [cancelled] fazem o papel do Idle do UML.
enum TimerState {
  ready,
  lesson,
  lessonPaused,
  focusing,
  paused,
  focusEnded,
  resting,
  blockDone,
  longBreak,
  finished,
  cancelled,
}

/// Eventos que viram notificações (RN07).
enum BlockEventType {
  lessonStarted,
  lessonWarning,
  focusStarted,
  focusWarning,
  focusTimeUp,
  breakStarted,
  breakEnded,
  blockCompleted,
  longBreakStarted,
  longBreakEnded,
}

class BlockEvent {
  const BlockEvent({required this.type, required this.at, this.segmentIndex});

  final BlockEventType type;
  final DateTime at;

  /// Índice do foco, ou null nos eventos da fase de aula.
  final int? segmentIndex;
}

/// Foco já concluído, esperando saber se a pausa seguinte foi pulada.
class _PendingRecord {
  _PendingRecord({
    required this.index,
    required this.startedAt,
    required this.plannedMin,
    required this.actualSec,
    required this.extensionMin,
    required this.interruptedSec,
  });

  final int index;
  final DateTime startedAt;
  final int plannedMin;
  final int actualSec;
  final int extensionMin;
  final int interruptedSec;
}

/// Executa um bloco: fase de aula (opcional), focos, pausas, extensões e
/// pausa longa.
///
/// A tela deve chamar [tick] a cada segundo. Todas as ações públicas também
/// chamam [tick] antes, então o motor nunca fica desatualizado.
class TimerEngine {
  TimerEngine({
    required BlockSession block,
    Settings? settings,
    DateTime Function()? clock,
    this.onEvent,
  })  : _block = block,
        _settings = settings ?? Settings(),
        _clock = clock ?? DateTime.now,
        _segments = List<Segment>.of(block.segments),
        _planned = List<Segment>.of(block.segments),
        _marginMin = block.marginMin {
    ensure(
      block.status == BlockStatus.planned,
      'o bloco precisa estar planejado (planned)',
    );
  }

  /// Menor foco que a compensação de extensões deixa para trás (RN05).
  static const int _minFocusAfterCut = 5;

  /// A aula nunca passa do bloco inteiro (RN03).
  static const int _lessonMaxSec = BlockSession.blockMinutes * 60;

  /// Chamado a cada evento do bloco (RN07).
  final void Function(BlockEvent event)? onEvent;

  final BlockSession _block;
  final Settings _settings;
  final DateTime Function() _clock;

  /// Focos atuais, já com os ajustes das extensões.
  final List<Segment> _segments;

  /// Focos como foram planejados, antes das extensões (base do histórico).
  final List<Segment> _planned;
  final List<FocusRecord> _records = [];

  int _marginMin;
  int _overflowMin = 0;
  TimerState _state = TimerState.ready;
  int _index = 0;
  DateTime? _startedAt;
  DateTime? _endedAt;

  // Aula.
  DateTime? _lessonStartedAt;
  DateTime? _lessonResumedAt;
  int _lessonBaseSec = 0;
  int _lessonInterruptedSec = 0;
  int _lessonMin = 0;
  bool _lessonWarned = false;

  // Fase atual (foco, pausa ou pausa longa).
  DateTime? _phaseEnd;
  Duration _remainingAtPause = Duration.zero;
  DateTime? _pausedAt;

  // Foco atual.
  DateTime? _focusStartedAt;
  int _focusDurationSec = 0;
  int _interruptedSec = 0;
  int _extensionsInFocus = 0;
  int _extensionMinInFocus = 0;
  int _extensionsTotal = 0;
  bool _warned = false;
  _PendingRecord? _pending;

  BlockPlanner get _planner => BlockPlanner(settings: _settings);

  // ---------------------------------------------------------------- leitura

  TimerState get state => _state;

  BlockStatus get status => switch (_state) {
    TimerState.ready => BlockStatus.planned,
    TimerState.lesson ||
    TimerState.lessonPaused ||
    TimerState.focusing ||
    TimerState.paused ||
    TimerState.focusEnded ||
    TimerState.resting =>
    BlockStatus.running,
    TimerState.blockDone ||
    TimerState.longBreak ||
    TimerState.finished =>
    BlockStatus.completed,
    TimerState.cancelled => BlockStatus.cancelled,
  };

  int get currentIndex => _index;
  Segment get currentSegment => _segments[_index];

  /// Focos atuais. No modo com aula ficam vazios até a aula terminar.
  List<Segment> get segments => List<Segment>.unmodifiable(_segments);

  /// Aulas e focos concluídos até agora (base do histórico, RN09).
  List<FocusRecord> get records => List<FocusRecord>.unmodifiable(_records);

  /// Margem que ainda sobra das 2h.
  int get marginMin => _marginMin;

  /// Minutos que o bloco passou das 2h por causa de extensões.
  int get overflowMin => _overflowMin;

  /// Extensões usadas no bloco inteiro.
  int get extensionsUsed => _extensionsTotal;

  /// Extensões que ainda podem ser usadas no foco atual (o limite é por foco).
  int get extensionsLeft =>
      max(0, _settings.maxExtensions - _extensionsInFocus);

  /// Minutos da aula concluída (0 antes de a aula terminar ou sem aula).
  int get lessonMin => _lessonMin;

  /// Tempo de aula até agora. Depois que a aula termina, vale o total.
  Duration get lessonElapsed {
    if (_state == TimerState.lesson || _state == TimerState.lessonPaused) {
      return Duration(seconds: _lessonElapsedSec(_clock()));
    }
    return Duration(minutes: _lessonMin);
  }

  DateTime? get startedAt => _startedAt;
  DateTime? get endedAt => _endedAt;

  /// Tempo que falta na fase atual (foco, pausa ou pausa longa).
  Duration get remaining {
    if (_state == TimerState.paused) return _remainingAtPause;
    final active = _state == TimerState.focusing ||
        _state == TimerState.resting ||
        _state == TimerState.longBreak;
    if (!active) return Duration.zero;
    final left = _phaseEnd!.difference(_clock());
    return left.isNegative ? Duration.zero : left;
  }

  // ------------------------------------------------------------------ ações

  /// Avança o motor até o horário atual. Chame a cada segundo.
  void tick() {
    final now = _clock();
    while (_step(now)) {}
  }

  /// Começa o bloco: pela aula (modo com aula) ou direto pelo primeiro foco.
  void start() {
    _require(_state == TimerState.ready, 'iniciar');
    final now = _clock();
    _startedAt = now;
    if (_block.mode == StudyMode.withLesson) {
      _lessonStartedAt = now;
      _lessonResumedAt = now;
      _state = TimerState.lesson;
      _emit(BlockEventType.lessonStarted, now, lesson: true);
    } else {
      _beginFocus(0, now);
    }
  }

  /// Termina a aula e monta os focos com o tempo que sobrou (RN03 e RN04).
  void finishLesson() {
    tick();
    _require(
      _state == TimerState.lesson || _state == TimerState.lessonPaused,
      'terminar a aula',
    );
    final now = _clock();
    if (_state == TimerState.lessonPaused) {
      _lessonInterruptedSec += now.difference(_pausedAt!).inSeconds;
    }
    _completeLesson(now, min(_lessonMaxSec, _lessonElapsedSec(now)));
  }

  /// Pausa o cronômetro durante a aula ou o foco (RN06).
  void pause() {
    tick();
    final now = _clock();
    if (_state == TimerState.lesson) {
      _lessonBaseSec += now.difference(_lessonResumedAt!).inSeconds;
      _pausedAt = now;
      _state = TimerState.lessonPaused;
      return;
    }
    _require(_state == TimerState.focusing, 'pausar');
    final left = _phaseEnd!.difference(now);
    _remainingAtPause = left.isNegative ? Duration.zero : left;
    _pausedAt = now;
    _state = TimerState.paused;
  }

  /// Retoma a aula ou o foco; o tempo parado fica como interrupção.
  void resume() {
    final now = _clock();
    if (_state == TimerState.lessonPaused) {
      _lessonInterruptedSec += now.difference(_pausedAt!).inSeconds;
      _lessonResumedAt = now;
      _state = TimerState.lesson;
      return;
    }
    _require(_state == TimerState.paused, 'retomar');
    _interruptedSec += now.difference(_pausedAt!).inSeconds;
    _phaseEnd = now.add(_remainingAtPause);
    _state = TimerState.focusing;
  }

  /// Estende o foco quando o tempo acabou no meio de uma tarefa (RN05).
  /// O limite de extensões vale por foco.
  void extend() {
    tick();
    _require(_state == TimerState.focusEnded, 'estender');
    if (_extensionsInFocus >= _settings.maxExtensions) {
      throw StateError(
        'limite de ${_settings.maxExtensions} extensões neste foco atingido',
      );
    }
    final now = _clock();
    final ext = _settings.extensionMin;

    _extensionsInFocus++;
    _extensionsTotal++;
    _extensionMinInFocus += ext;
    _focusDurationSec += ext * 60;
    _segments[_index] = _segments[_index].copyWith(
      focusMin: _segments[_index].focusMin + ext,
    );
    _absorb(ext);

    _phaseEnd = now.add(Duration(minutes: ext));
    _warned = false;
    _state = TimerState.focusing;
  }

  /// Conclui o foco atual, no fim do tempo ou antes dele.
  void finishFocus() {
    tick();
    _require(
      _state == TimerState.focusing || _state == TimerState.focusEnded,
      'concluir o foco',
    );
    final now = _clock();
    final remainingSec = max(0, _phaseEnd!.difference(now).inSeconds);
    final actualSec = max(0, _focusDurationSec - remainingSec);

    _pending = _PendingRecord(
      index: _index,
      startedAt: _focusStartedAt!,
      plannedMin: _planned[_index].focusMin,
      actualSec: actualSec,
      extensionMin: _extensionMinInFocus,
      interruptedSec: _interruptedSec,
    );

    if (_index == _segments.length - 1) {
      _finalizePending(skipped: false);
      _state = TimerState.blockDone;
      _endedAt = now;
      _emit(BlockEventType.blockCompleted, now);
    } else {
      _state = TimerState.resting;
      _phaseEnd = now.add(Duration(minutes: _segments[_index].breakMin));
      _emit(BlockEventType.breakStarted, now);
    }
  }

  /// Pula a pausa de descanso e começa o próximo foco (RN06).
  void skipBreak() {
    tick();
    _require(_state == TimerState.resting, 'pular a pausa');
    final now = _clock();
    _finalizePending(skipped: true);
    _beginFocus(_index + 1, now);
  }

  /// Pausa longa depois do bloco (RN02), de 15 a 30 min.
  void startLongBreak({int? minutes}) {
    _require(_state == TimerState.blockDone, 'iniciar a pausa longa');
    final length = minutes ?? _settings.longBreakMin;
    ensure(
      length >= 15 && length <= 30,
      'a pausa longa deve ficar entre 15 e 30 min',
    );
    final now = _clock();
    _phaseEnd = now.add(Duration(minutes: length));
    _state = TimerState.longBreak;
    _emit(BlockEventType.longBreakStarted, now);
  }

  /// Encerra o bloco concluído, com ou sem a pausa longa.
  void finish() {
    tick();
    _require(
      _state == TimerState.blockDone || _state == TimerState.longBreak,
      'encerrar',
    );
    _state = TimerState.finished;
  }

  /// Abandona o bloco. A aula ou o foco em andamento é descartado.
  void cancel() {
    tick();
    _require(
      _state == TimerState.ready ||
          _state == TimerState.lesson ||
          _state == TimerState.lessonPaused ||
          _state == TimerState.focusing ||
          _state == TimerState.paused ||
          _state == TimerState.focusEnded ||
          _state == TimerState.resting,
      'cancelar',
    );
    if (_state == TimerState.resting) {
      _finalizePending(skipped: false);
    }
    _pending = null;
    _state = TimerState.cancelled;
    _endedAt = _clock();
  }

  // ---------------------------------------------------------------- interno

  /// Segundos de aula até [now], sem contar o tempo pausado.
  int _lessonElapsedSec(DateTime now) {
    if (_state == TimerState.lesson) {
      final running = now.difference(_lessonResumedAt!).inSeconds;
      return _lessonBaseSec + max(0, running);
    }
    return _lessonBaseSec;
  }

  /// Faz uma transição automática, se já chegou a hora. Devolve true se fez.
  bool _step(DateTime now) {
    if (_state == TimerState.lesson) {
      final elapsed = _lessonElapsedSec(now);
      if (elapsed >= _lessonMaxSec) {
        final limitAt = now.subtract(
          Duration(seconds: elapsed - _lessonMaxSec),
        );
        _completeLesson(limitAt, _lessonMaxSec);
        return true;
      }
      final lead = _settings.lessonWarningLeadMin;
      if (!_lessonWarned &&
          lead > 0 &&
          elapsed >= _lessonMaxSec - lead * 60) {
        _lessonWarned = true;
        _emit(BlockEventType.lessonWarning, now, lesson: true);
      }
      return false;
    }

    final end = _phaseEnd;
    if (end == null) return false;

    if (_state == TimerState.focusing) {
      final left = end.difference(now);
      if (left > Duration.zero) {
        final lead = Duration(minutes: _settings.warningLeadMin);
        if (!_warned &&
            lead > Duration.zero &&
            _focusDurationSec > lead.inSeconds &&
            left <= lead) {
          _warned = true;
          _emit(BlockEventType.focusWarning, now);
        }
        return false;
      }
      _state = TimerState.focusEnded;
      _emit(BlockEventType.focusTimeUp, end);
      return true;
    }

    if (_state == TimerState.resting) {
      if (now.isBefore(end)) return false;
      _emit(BlockEventType.breakEnded, end);
      _finalizePending(skipped: false);
      _beginFocus(_index + 1, end);
      return true;
    }

    if (_state == TimerState.longBreak) {
      if (now.isBefore(end)) return false;
      _state = TimerState.finished;
      _emit(BlockEventType.longBreakEnded, end);
      return true;
    }

    return false;
  }

  /// Fecha a aula: guarda o registro, monta os focos com o tempo restante e
  /// começa o primeiro foco (ou encerra o bloco se não sobrar tempo).
  void _completeLesson(DateTime at, int lessonSec) {
    final lessonMin = min(BlockSession.blockMinutes, (lessonSec + 30) ~/ 60);
    _lessonMin = lessonMin;

    if (lessonMin > 0) {
      _records.add(
        FocusRecord(
          id: '${_block.id}-lesson',
          sessionId: _block.id,
          activityId: _block.activityId,
          date: _lessonStartedAt!,
          kind: RecordKind.lesson,
          plannedMin: 0,
          actualMin: lessonMin,
          interruptedMin: (_lessonInterruptedSec + 30) ~/ 60,
        ),
      );
    }

    final remaining = BlockSession.blockMinutes - lessonMin;
    final plan = _planner.planFor(remaining);
    _segments
      ..clear()
      ..addAll(plan);
    _planned
      ..clear()
      ..addAll(plan);
    _marginMin = remaining - BlockPlanner.totalMin(plan);

    if (plan.isEmpty) {
      _state = TimerState.blockDone;
      _endedAt = at;
      _emit(BlockEventType.blockCompleted, at, lesson: true);
    } else {
      _beginFocus(0, at);
    }
  }

  void _beginFocus(int index, DateTime at) {
    _index = index;
    _state = TimerState.focusing;
    _focusDurationSec = _segments[index].focusMin * 60;
    _phaseEnd = at.add(Duration(seconds: _focusDurationSec));
    _focusStartedAt = at;
    _interruptedSec = 0;
    _extensionsInFocus = 0;
    _extensionMinInFocus = 0;
    _warned = false;
    _emit(BlockEventType.focusStarted, at);
  }

  /// Compensa os minutos de uma extensão: primeiro a margem, depois os focos
  /// seguintes (nunca abaixo de [_minFocusAfterCut]). O que não der para
  /// compensar vira excesso.
  void _absorb(int minutes) {
    var left = minutes;

    final fromMargin = min(_marginMin, left);
    _marginMin -= fromMargin;
    left -= fromMargin;

    for (var i = _index + 1; i < _segments.length && left > 0; i++) {
      final segment = _segments[i];
      final cut = min(left, max(0, segment.focusMin - _minFocusAfterCut));
      if (cut > 0) {
        _segments[i] = segment.copyWith(focusMin: segment.focusMin - cut);
        left -= cut;
      }
    }

    _overflowMin += left;
  }

  void _finalizePending({required bool skipped}) {
    final p = _pending;
    if (p == null) return;
    _records.add(
      FocusRecord(
        id: '${_block.id}-f${p.index + 1}',
        sessionId: _block.id,
        activityId: _block.activityId,
        date: p.startedAt,
        plannedMin: p.plannedMin,
        actualMin: (p.actualSec + 30) ~/ 60,
        extensionMin: p.extensionMin,
        interruptedMin: (p.interruptedSec + 30) ~/ 60,
        breakSkipped: skipped,
      ),
    );
    _pending = null;
  }

  void _emit(BlockEventType type, DateTime at, {bool lesson = false}) {
    onEvent?.call(
      BlockEvent(type: type, at: at, segmentIndex: lesson ? null : _index),
    );
  }

  void _require(bool allowed, String action) {
    if (!allowed) {
      throw StateError('não é possível $action no estado ${_state.name}');
    }
  }
}