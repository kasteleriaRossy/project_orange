import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/activity.dart';
import '../../domain/schedule_entry.dart';
import '../../domain/study_mode.dart';
import '../providers.dart';
import 'activity_formatters.dart';

/// Abre o formulário para criar (sem [activity]) ou editar uma atividade.
void openActivityForm(BuildContext context, [Activity? activity]) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ActivityFormPage(activity: activity),
    ),
  );
}

class ActivityFormPage extends ConsumerStatefulWidget {
  const ActivityFormPage({super.key, this.activity});

  /// Atividade que está sendo editada, ou null ao criar uma nova.
  final Activity? activity;

  @override
  ConsumerState<ActivityFormPage> createState() => _ActivityFormPageState();
}

class _ActivityFormPageState extends ConsumerState<ActivityFormPage> {
  late final TextEditingController _nameController;

  /// Agenda em edição: um item por dia marcado.
  late final Map<int, ScheduleEntry> _entries;

  /// Último horário escolhido, usado como padrão ao marcar um dia novo.
  late TimeOfDay _lastTime;
  String? _nameError;
  String? _daysError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final activity = widget.activity;
    _nameController = TextEditingController(text: activity?.name ?? '');
    _entries = {
      for (final entry in activity?.schedule ?? <ScheduleEntry>[])
        entry.weekday: entry,
    };
    final first = activity?.schedule.first;
    _lastTime = TimeOfDay(
      hour: first?.reminderHour ?? 20,
      minute: first?.reminderMinute ?? 0,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  ScheduleEntry _newEntry(int day) {
    return ScheduleEntry(
      weekday: day,
      reminderHour: _lastTime.hour,
      reminderMinute: _lastTime.minute,
    );
  }

  void _toggleDay(int day, bool selected) {
    setState(() {
      if (selected) {
        _entries[day] = _newEntry(day);
      } else {
        _entries.remove(day);
      }
      _daysError = null;
    });
  }

  void _selectAllDays() {
    setState(() {
      for (var day = DateTime.monday; day <= DateTime.sunday; day++) {
        _entries.putIfAbsent(day, () => _newEntry(day));
      }
      _daysError = null;
    });
  }

  Future<void> _pickTime(int day) async {
    final entry = _entries[day]!;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: entry.reminderHour,
        minute: entry.reminderMinute,
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _lastTime = picked;
      _entries[day] = entry.copyWith(
        reminderHour: picked.hour,
        reminderMinute: picked.minute,
      );
    });
  }

  void _setLesson(int day, bool withLesson) {
    setState(() {
      _entries[day] = _entries[day]!.copyWith(
        mode: withLesson ? StudyMode.withLesson : StudyMode.practiceOnly,
      );
    });
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    setState(() {
      _nameError = name.isEmpty ? 'Informe um nome' : null;
      _daysError = _entries.isEmpty ? 'Escolha ao menos um dia' : null;
    });
    if (_nameError != null || _daysError != null) return;

    setState(() => _saving = true);
    final existing = widget.activity;
    final schedule = _entries.values.toList();
    final activity = existing == null
        ? Activity(
      id: 'act-${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      schedule: schedule,
    )
        : existing.copyWith(name: name, schedule: schedule);

    await ref.read(activityRepositoryProvider).save(activity);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.activity != null;
    final theme = Theme.of(context);
    final days = _entries.keys.toList()..sort();

    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Editar atividade' : 'Criar atividade'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _nameController,
            maxLength: 40,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: 'Nome da atividade',
              hintText: 'Ex.: Blender',
              errorText: _nameError,
              counterText: '',
            ),
          ),
          const SizedBox(height: 16),
          Text('Dias da semana', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var day = DateTime.monday; day <= DateTime.sunday; day++)
                FilterChip(
                  label: Text(weekdayShortName(day)),
                  selected: _entries.containsKey(day),
                  onSelected: (selected) => _toggleDay(day, selected),
                ),
            ],
          ),
          if (_daysError != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _daysError!,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: _selectAllDays,
              child: const Text('Todos os dias'),
            ),
          ),
          for (final day in days)
            _DayCard(
              entry: _entries[day]!,
              onPickTime: () => _pickTime(day),
              onLessonChanged: (value) => _setLesson(day, value),
            ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }
}

/// Cartão de um dia da agenda: horário do lembrete e modo do dia.
class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.entry,
    required this.onPickTime,
    required this.onLessonChanged,
  });

  final ScheduleEntry entry;
  final VoidCallback onPickTime;
  final ValueChanged<bool> onLessonChanged;

  @override
  Widget build(BuildContext context) {
    final day = entry.weekday;

    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  weekdayLongName(day),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const Spacer(),
                TextButton.icon(
                  key: ValueKey('time-$day'),
                  onPressed: onPickTime,
                  icon: const Icon(Icons.alarm),
                  label: Text(
                    formatTime(entry.reminderHour, entry.reminderMinute),
                  ),
                ),
              ],
            ),
            SwitchListTile(
              key: ValueKey('mode-$day'),
              contentPadding: EdgeInsets.zero,
              title: const Text('Começar com videoaula'),
              subtitle: const Text('Desligado: vai direto para os pomodoros'),
              value: entry.mode == StudyMode.withLesson,
              onChanged: onLessonChanged,
            ),
          ],
        ),
      ),
    );
  }
}