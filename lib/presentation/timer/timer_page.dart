import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/block_session.dart';
import '../../domain/focus_record.dart';
import '../../services/block_runner.dart';
import '../../services/timer_engine.dart';
import '../../domain/settings.dart';
import '../../services/app_notifier.dart';
import '../providers.dart';
import 'timer_formatters.dart';

/// Tela do timer: executa um bloco já planejado.
class TimerPage extends ConsumerStatefulWidget {
  const TimerPage({
    super.key,
    required this.block,
    required this.activityName,
    this.clock,
  });

  final BlockSession block;
  final String activityName;

  /// Relógio do motor. Sem valor, usa a hora real (existe para os testes).
  final DateTime Function()? clock;

  @override
  ConsumerState<TimerPage> createState() => _TimerPageState();
}

class _TimerPageState extends ConsumerState<TimerPage> {
  late final BlockRunner _runner;

  @override
  void initState() {
    super.initState();
    final settings = Settings();
    final notifier = ref.read(appNotifierProvider);
    _runner = BlockRunner(
      block: widget.block,
      records: ref.read(focusRecordRepositoryProvider),
      settings: settings,
      clock: widget.clock,
      onNotice: (event) {
        if (!shouldNotify(event.type)) return;
        final message = eventMessage(event, settings);
        if (message == null) return;
        unawaited(
          notifier.show(
            id: event.type.index,
            title: widget.activityName,
            body: message,
          ),
        );
      },
    )..start();
  }

  @override
  void dispose() {
    _runner.dispose();
    super.dispose();
  }

  Future<void> _confirmExit() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Abandonar o bloco?'),
        content: const Text(
          'O que já foi concluído fica salvo, mas a aula ou o foco em '
              'andamento é descartado.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Continuar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Abandonar'),
          ),
        ],
      ),
    );
    if (leave == true && mounted) {
      _runner.cancel();
      Navigator.of(context).pop();
    }
  }

  void _leave() {
    if (_runner.needsConfirmationToLeave) {
      _confirmExit();
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<void> _chooseLongBreak() async {
    final minutes = await showDialog<int>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Quanto tempo de pausa?'),
        children: [
          for (final option in const [15, 20, 25, 30])
            SimpleDialogOption(
              onPressed: () => Navigator.of(dialogContext).pop(option),
              child: Text('Pausa de $option min'),
            ),
        ],
      ),
    );
    if (minutes != null && mounted) {
      _runner.startLongBreak(minutes);
    }
  }

  Widget _primary(String label, VoidCallback onPressed) {
    return FilledButton(onPressed: onPressed, child: Text(label));
  }

  Widget _secondary(String label, VoidCallback onPressed) {
    return OutlinedButton(onPressed: onPressed, child: Text(label));
  }

  /// O que mostrar em cada estado do motor.
  _View _viewFor(TimerEngine engine) {
    final total = engine.segments.length;
    final number = engine.currentIndex + 1;

    switch (engine.state) {
      case TimerState.ready:
        return const _View(title: 'Preparando o bloco');

      case TimerState.lesson:
        return _View(
          title: 'Videoaula',
          subtitle: 'O tempo de aula conta dentro das 2h.',
          clock: formatClock(engine.lessonElapsed),
          actions: [
            _primary('Terminei a aula', _runner.finishLesson),
            _secondary('Pausar', _runner.pause),
          ],
        );

      case TimerState.lessonPaused:
        return _View(
          title: 'Videoaula pausada',
          clock: formatClock(engine.lessonElapsed),
          actions: [
            _primary('Retomar', _runner.resume),
            _secondary('Terminei a aula', _runner.finishLesson),
          ],
        );

      case TimerState.focusing:
        return _View(
          title: 'Foco $number de $total',
          subtitle: 'Sem interrupções. Nada de redes sociais ou mensagens.',
          clock: formatClock(_runner.remaining),
          actions: [
            _primary('Pausar', _runner.pause),
            _secondary('Concluir foco', _runner.finishFocus),
          ],
        );

      case TimerState.paused:
        return _View(
          title: 'Foco $number de $total pausado',
          clock: formatClock(_runner.remaining),
          actions: [_primary('Retomar', _runner.resume)],
        );

      case TimerState.focusEnded:
        final canExtend = engine.extensionsLeft > 0;
        return _View(
          title: 'O tempo do foco acabou',
          subtitle: 'Foco $number de $total',
          clock: formatClock(Duration.zero),
          actions: [
            if (canExtend)
              _primary(
                'Estender +${_runner.settings.extensionMin} min '
                    '(restam ${engine.extensionsLeft})',
                _runner.extend,
              ),
            if (canExtend)
              _secondary('Concluir foco', _runner.finishFocus)
            else
              _primary('Concluir foco', _runner.finishFocus),
          ],
        );

      case TimerState.resting:
        return _View(
          title: 'Pausa',
          subtitle: 'Levante, beba água, alongue-se ou descanse os olhos.',
          clock: formatClock(_runner.remaining),
          actions: [_primary('Pular pausa', _runner.skipBreak)],
        );

      case TimerState.blockDone:
        final focus = engine.records
            .where((r) => r.kind == RecordKind.focus)
            .toList();
        final focusMin = focus.fold<int>(0, (sum, r) => sum + r.actualMin);
        return _View(
          title: 'Bloco concluído',
          body: [
            if (engine.lessonMin > 0) Text('Aula: ${engine.lessonMin} min'),
            Text('Focos concluídos: ${focus.length} · $focusMin min de foco'),
            if (engine.overflowMin > 0)
              Text(
                'O bloco passou ${engine.overflowMin} min das 2h '
                    'por causa das extensões.',
              ),
          ],
          actions: [
            _primary('Pausa longa', _chooseLongBreak),
            _secondary('Encerrar', _runner.finish),
          ],
        );

      case TimerState.longBreak:
        return _View(
          title: 'Pausa longa',
          clock: formatClock(_runner.remaining),
          actions: [_primary('Encerrar', _runner.finish)],
        );

      case TimerState.finished:
        return _View(
          title: 'Bloco encerrado',
          actions: [_primary('Voltar', () => Navigator.of(context).pop())],
        );

      case TimerState.cancelled:
        return _View(
          title: 'Bloco cancelado',
          actions: [_primary('Voltar', () => Navigator.of(context).pop())],
        );
    }
  }

  Widget _content(BuildContext context) {
    final theme = Theme.of(context);
    final view = _viewFor(_runner.engine);
    final event = _runner.lastEvent;
    final banner = event == null ? null : eventMessage(event, _runner.settings);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              view.title,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            if (view.subtitle != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(view.subtitle!, textAlign: TextAlign.center),
              ),
            if (view.clock != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Text(
                  view.clock!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.displayLarge?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            for (final line in view.body)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: line,
              ),
            if (banner != null) _Banner(message: banner),
            if (_runner.saveError != null)
              const _Banner(
                message: 'Não foi possível salvar o histórico deste bloco.',
                isError: true,
              ),
            const SizedBox(height: 16),
            for (final action in view.actions)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: SizedBox(height: 48, child: action),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _runner,
      builder: (context, child) {
        return PopScope(
          canPop: !_runner.needsConfirmationToLeave,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) _confirmExit();
          },
          child: Scaffold(
            appBar: AppBar(
              title: Text(widget.activityName),
              leading: IconButton(
                tooltip: 'Sair do bloco',
                icon: const Icon(Icons.close),
                onPressed: _leave,
              ),
            ),
            body: _content(context),
          ),
        );
      },
    );
  }
}

/// O que a tela mostra num estado: título, relógio grande, textos e botões.
class _View {
  const _View({
    required this.title,
    this.subtitle,
    this.clock,
    this.body = const [],
    this.actions = const [],
  });

  final String title;
  final String? subtitle;
  final String? clock;
  final List<Widget> body;
  final List<Widget> actions;
}

/// Faixa de aviso dentro do app (as notificações do sistema ficam para a
/// Etapa 9).
class _Banner extends StatelessWidget {
  const _Banner({required this.message, this.isError = false});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isError ? scheme.errorContainer : scheme.primaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(isError ? Icons.error_outline : Icons.notifications_none),
          const SizedBox(width: 12),
          Expanded(child: Text(message)),
        ],
      ),
    );
  }
}
