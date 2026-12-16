import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/activity.dart';
import '../activities/activity_form_page.dart';
import '../activities/activity_formatters.dart';
import '../planner/planner_page.dart';
import '../providers.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activities = ref.watch(activitiesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('project_orange')),
      body: activities.when(
        data: (list) => list.isEmpty
            ? const _EmptyState()
            : _ActivityList(activities: list),
        error: (error, stackTrace) => const Center(
          child: Text('Não foi possível carregar as atividades.'),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openActivityForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Nova atividade'),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.timer_outlined,
            size: 64,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 16),
          const Text('Nenhuma atividade ainda'),
          const SizedBox(height: 4),
          const Text('Crie a primeira para começar a estudar.'),
        ],
      ),
    );
  }
}

class _ActivityList extends StatelessWidget {
  const _ActivityList({required this.activities});

  final List<Activity> activities;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: activities.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) =>
          _ActivityTile(activity: activities[index]),
    );
  }
}

enum _TileAction { edit, delete }

class _ActivityTile extends ConsumerWidget {
  const _ActivityTile({required this.activity});

  final Activity activity;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Apagar atividade?'),
        content: Text(
          '"${activity.name}" será apagada. '
              'O histórico de estudo dela continua salvo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Apagar'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(activityRepositoryProvider).delete(activity.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final details =
        '${formatWeekdays(activity.weekdays)} · '
        '${formatTime(activity.reminderHour, activity.reminderMinute)}';

    return ListTile(
      title: Text(activity.name),
      subtitle: Text(activity.isActive ? details : '$details · Inativa'),
      onTap: () => openActivityForm(context, activity),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Planejar bloco',
            icon: const Icon(Icons.play_arrow),
            onPressed: activity.isActive
                ? () => openPlanner(context, activity)
                : null,
          ),
          Switch(
            value: activity.isActive,
            onChanged: (value) {
              ref
                  .read(activityRepositoryProvider)
                  .save(activity.copyWith(isActive: value));
            },
          ),
          PopupMenuButton<_TileAction>(
            onSelected: (action) {
              switch (action) {
                case _TileAction.edit:
                  openActivityForm(context, activity);
                case _TileAction.delete:
                  _confirmDelete(context, ref);
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: _TileAction.edit, child: Text('Editar')),
              PopupMenuItem(value: _TileAction.delete, child: Text('Apagar')),
            ],
          ),
        ],
      ),
    );
  }
}