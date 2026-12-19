import 'package:material_ui/material_ui.dart';

import '../../domain/activity.dart';
import '../../domain/block_planner.dart';
import '../../domain/block_session.dart';
import '../../domain/study_mode.dart';
import '../activities/activity_formatters.dart';

/// Abre a tela Hoje. Na Etapa 8 este é o ponto que passa a abrir o timer.
Future<void> openToday(BuildContext context, Activity activity) async {
  final session = await Navigator.of(context).push<BlockSession>(
    MaterialPageRoute<BlockSession>(
      builder: (_) => TodayPage(activity: activity),
    ),
  );
  if (session == null || !context.mounted) return;

  final text = session.mode == StudyMode.withLesson
      ? 'Bloco pronto: aula livre e depois os focos.'
      : 'Bloco pronto: ${session.segments.length} focos, '
      '${session.focusTotalMin} min de foco.';
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

/// Tela Hoje (RN11): mostra o modo da agenda de hoje e deixa trocar só para
/// este bloco, sem mexer na agenda da atividade.
class TodayPage extends StatefulWidget {
  const TodayPage({super.key, required this.activity, this.today});

  final Activity activity;

  /// Dia do bloco. Sem valor, usa o dia de hoje (existe para os testes).
  final DateTime? today;

  @override
  State<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends State<TodayPage> {
  late final DateTime _today;
  late bool _withLesson;

  @override
  void initState() {
    super.initState();
    _today = widget.today ?? DateTime.now();
    _withLesson = widget.activity.modeOn(_today) == StudyMode.withLesson;
  }

  String _two(int value) => value.toString().padLeft(2, '0');

  void _confirm() {
    final mode = _withLesson ? StudyMode.withLesson : StudyMode.practiceOnly;
    final session = BlockSession(
      id: 'blk-${DateTime.now().microsecondsSinceEpoch}',
      activityId: widget.activity.id,
      mode: mode,
      segments: _withLesson ? [] : BlockPlanner().planDefault(),
    );
    Navigator.of(context).pop(session);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entry = widget.activity.entryFor(_today.weekday);
    final planner = BlockPlanner();
    final plan = planner.planDefault();
    final total = BlockPlanner.totalMin(plan);
    final dateText = '${weekdayShortName(_today.weekday)}, '
        '${_two(_today.day)}/${_two(_today.month)}';

    final agendaText = entry == null
        ? 'Hoje não está na agenda desta atividade. '
        'O bloco começa em "só prática".'
        : 'Na agenda de hoje: ${modeLabel(entry.mode)} · '
        '${formatTime(entry.reminderHour, entry.reminderMinute)}';

    final previewText = _withLesson
        ? 'Primeiro a videoaula, sem tempo fixo: toque em "Terminei a aula" '
        'quando acabar. Depois vêm os focos de '
        '${planner.settings.defaultFocusMin} min com o tempo que sobrar '
        'das 2h.'
        : '${plan.length} focos de ${planner.settings.defaultFocusMin} min, '
        'pausas de ${planner.settings.defaultBreakMin} min · '
        '$total min, margem de ${BlockSession.blockMinutes - total} min';

    return Scaffold(
      appBar: AppBar(title: const Text('Hoje')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(widget.activity.name, style: theme.textTheme.headlineSmall),
          Text(dateText),
          const SizedBox(height: 16),
          Text(agendaText),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Vou assistir videoaula hoje'),
            subtitle: const Text(
              'A troca vale só para hoje e não muda a agenda.',
            ),
            value: _withLesson,
            onChanged: (value) => setState(() => _withLesson = value),
          ),
          const SizedBox(height: 16),
          Text('Como o bloco vai ser', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(previewText),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _confirm,
            child: const Text('Começar bloco'),
          ),
        ],
      ),
    );
  }
}
