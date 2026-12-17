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
  late Set<int> _weekdays;
  late TimeOfDay _time;
  String? _nameError;
  String? _daysError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final activity = widget.activity;
    final first = activity?.schedule.first;
    _nameController = TextEditingController(text: activity?.name ?? '');
    _weekdays = Set<int>.of(activity?.weekdays ?? <int>{});
    _time = TimeOfDay(
      hour: first?.reminderHour ?? 20,
      minute: first?.reminderMinute ?? 0,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null && mounted) {
      setState(() => _time = picked);
    }
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    setState(() {
      _nameError = name.isEmpty ? 'Informe um nome' : null;
      _daysError = _weekdays.isEmpty ? 'Escolha ao menos um dia' : null;
    });
    if (_nameError != null || _daysError != null) return;

    setState(() => _saving = true);
    final existing = widget.activity;
    final schedule = [
      for (final day in _weekdays)
        ScheduleEntry(
          weekday: day,
          reminderHour: _time.hour,
          reminderMinute: _time.minute,
          mode: existing?.entryFor(day)?.mode ?? StudyMode.practiceOnly,
        ),
    ];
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
                  selected: _weekdays.contains(day),
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _weekdays.add(day);
                      } else {
                        _weekdays.remove(day);
                      }
                      _daysError = null;
                    });
                  },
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
              onPressed: () {
                setState(() {
                  _weekdays = Activity.everyDay;
                  _daysError = null;
                });
              },
              child: const Text('Todos os dias'),
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.alarm),
            title: const Text('Horário do lembrete'),
            subtitle: Text(formatTime(_time.hour, _time.minute)),
            onTap: _pickTime,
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