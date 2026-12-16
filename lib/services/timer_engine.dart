import 'dart:math';

import '../domain/block_session.dart';
import '../domain/focus_record.dart';
import '../domain/segment.dart';
import '../domain/settings.dart';
import '../domain/validation.dart';

/// Estados do timer. O planejamento acontece antes, na tela do planejador,
/// e os estados finais [finished] e [cancelled] fazem o papel do Idle do UML.
enum TimerState {
  ready,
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

/// Executa um bloco planejado: foco, pausa, extensão e pausa longa.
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
        _marginMin = block.marginMin {
    ensure(
      block.status == BlockStatus.planned,
      'o bloco precisa estar planejado (planned)',
    );
  }

  /// Menor foco que a compensação de extensões deixa para trás (RN05).
  static const int _minFocusAfterCut = 5;

  /// Chamado a cada evento do bloco (RN07).
  final void Function(BlockEvent event)? onEvent;

  final BlockSession _block;
  final Settings _settings;
  final DateTime Function() _clock;
  final List<Segment> _segments;
  final List<FocusRecord> _records = [];

  int _marginMin;
  int _overflowMin = 0;
  TimerState _state = TimerState.ready;
  int _index = 0;
  DateTime? _startedAt;
  DateTime? _endedAt;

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

  // ---------------------------------------------------------------- leitura

  TimerState get state => _state;

  BlockStatus get status => switch (_state) {
    TimerState.ready => BlockStatus.planned,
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

  /// Segmentos atuais, já com os ajustes das extensões.
  List<Segment> get segments => List<Segment>.unmodifiable(_segments);

  /// Focos concluídos até agora (base do histórico, RN09).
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

  /// Começa o primeiro foco.
  void start() {
    _require(_state == TimerState.ready, 'iniciar');
    final now = _clock();
    _startedAt = now;
    _beginFocus(0, now);
  }

  /// Pausa o cronômetro durante o foco (RN06).
  void pause() {
    tick();
    _require(_state == TimerState.focusing, 'pausar');
    final now = _clock();
    final left = _phaseEnd!.difference(now);
    _remainingAtPause = left.isNegative ? Duration.zero : left;
    _pausedAt = now;
    _state = TimerState.paused;
  }

  /// Retoma o foco; o tempo parado fica como interrupção.
  void resume() {
    _require(_state == TimerState.paused, 'retomar');
    final now = _clock();
    _interruptedSec += now.difference(_pausedAt!).inSeconds;
    _phaseEnd = now.add(_remainingAtPause);
    _state = TimerState.focusing;
  }

  /// Estende o foco quando o tempo acabou no meio de um vídeo (RN05).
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
      plannedMin: _block.segments[_index].focusMin,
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

  /// Abandona o bloco. O foco em andamento é descartado.
  void cancel() {
    tick();
    _require(
      _state == TimerState.ready ||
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

  /// Faz uma transição automática, se já chegou a hora. Devolve true se fez.
  bool _step(DateTime now) {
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

  void _emit(BlockEventType type, DateTime at) {
    onEvent?.call(BlockEvent(type: type, at: at, segmentIndex: _index));
  }

  void _require(bool allowed, String action) {
    if (!allowed) {
      throw StateError('não é possível $action no estado ${_state.name}');
    }
  }
}