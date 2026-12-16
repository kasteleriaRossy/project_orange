import 'package:material_ui/material_ui.dart';

import '../../domain/activity.dart';
import '../../domain/block_session.dart';
import '../../domain/segment.dart';
import '../../domain/study_item.dart';
import '../../services/block_draft.dart';

/// Abre o planejador. Na Etapa 8 este é o ponto que passa a abrir o timer.
Future<void> openPlanner(BuildContext context, Activity activity) async {
  final session = await Navigator.of(context).push<BlockSession>(
    MaterialPageRoute<BlockSession>(
      builder: (_) => PlannerPage(activity: activity),
    ),
  );
  if (session == null || !context.mounted) return;

  final count = session.segments.length;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        'Bloco planejado: $count ${count == 1 ? 'foco' : 'focos'}, '
            '${session.focusTotalMin} min de foco.',
      ),
    ),
  );
}

class PlannerPage extends StatefulWidget {
  const PlannerPage({super.key, required this.activity});

  final Activity activity;

  @override
  State<PlannerPage> createState() => _PlannerPageState();
}

class _PlannerPageState extends State<PlannerPage> {
  late BlockDraft _draft;

  @override
  void initState() {
    super.initState();
    _draft = BlockDraft.initial();
  }

  Future<void> _addItem() async {
    final result = await showDialog<(String, int)>(
      context: context,
      builder: (_) => const _ItemDialog(),
    );
    if (result == null || !mounted) return;

    final (title, minutes) = result;
    final item = StudyItem(
      id: 'item-${DateTime.now().microsecondsSinceEpoch}',
      title: title.isEmpty ? 'Item ${_draft.items.length + 1}' : title,
      durationMin: minutes,
    );
    setState(() => _draft = _draft.withItem(item));
  }

  Future<void> _editFocus(int index) async {
    final draft = _draft;
    final minutes = await showDialog<int>(
      context: context,
      builder: (_) => _FocusDialog(
        title: 'Editar foco ${index + 1}',
        initialMinutes: draft.segments[index].focusMin,
        validate: (value) {
          try {
            draft.withFocus(index, value);
            return null;
          } on ArgumentError catch (error) {
            return error.message.toString();
          }
        },
      ),
    );
    if (minutes == null || !mounted) return;
    setState(() => _draft = draft.withFocus(index, minutes));
  }

  void _confirm() {
    final session = _draft.toSession(
      id: 'blk-${DateTime.now().microsecondsSinceEpoch}',
      activityId: widget.activity.id,
    );
    Navigator.of(context).pop(session);
  }

  String _segmentDetails(Segment segment) {
    final parts = <String>[
      if (segment.items.isNotEmpty) segment.items.map((i) => i.title).join(', '),
      segment.breakMin > 0 ? 'Pausa de ${segment.breakMin} min' : 'Fim do bloco',
    ];
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Planejar bloco')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(widget.activity.name, style: theme.textTheme.headlineSmall),
          const Text('Bloco de 2h'),
          const SizedBox(height: 24),
          Text('Fila de estudo (opcional)', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          const Text(
            'Adicione vídeos ou aulas com a duração de cada um e o app encaixa '
                'nos focos. Sem fila, o bloco usa 4 focos de 25 min. '
                'Mudar a fila refaz a divisão sugerida.',
          ),
          for (final item in _draft.items)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(item.title),
              subtitle: Text('${item.durationMin} min'),
              trailing: IconButton(
                tooltip: 'Remover',
                icon: const Icon(Icons.delete_outline),
                onPressed: () {
                  setState(() => _draft = _draft.withoutItem(item.id));
                },
              ),
            ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: _addItem,
              icon: const Icon(Icons.add),
              label: const Text('Adicionar item'),
            ),
          ),
          const SizedBox(height: 24),
          Text('Divisão do bloco', style: theme.textTheme.titleMedium),
          for (var i = 0; i < _draft.segments.length; i++)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Foco ${i + 1} · ${_draft.segments[i].focusMin} min'),
              subtitle: Text(_segmentDetails(_draft.segments[i])),
              trailing: const Icon(Icons.edit_outlined),
              onTap: () => _editFocus(i),
            ),
          const SizedBox(height: 8),
          Text(
            'Total: ${_draft.totalMin} min · Margem: ${_draft.marginMin} min',
            style: theme.textTheme.titleSmall,
          ),
          if (_draft.leftover.isNotEmpty)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.info_outline),
              title: Text(
                'Ficam para o próximo bloco: '
                    '${_draft.leftover.map((i) => i.title).join(', ')}',
              ),
            ),
          if (_draft.edited)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => setState(() => _draft = _draft.reset()),
                icon: const Icon(Icons.restart_alt),
                label: const Text('Refazer divisão sugerida'),
              ),
            ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _confirm,
            child: const Text('Confirmar plano'),
          ),
        ],
      ),
    );
  }
}

/// Dialog para adicionar um item à fila: título (opcional) e duração.
class _ItemDialog extends StatefulWidget {
  const _ItemDialog();

  @override
  State<_ItemDialog> createState() => _ItemDialogState();
}

class _ItemDialogState extends State<_ItemDialog> {
  final _titleController = TextEditingController();
  final _minutesController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _titleController.dispose();
    _minutesController.dispose();
    super.dispose();
  }

  void _submit() {
    final minutes = int.tryParse(_minutesController.text.trim());
    if (minutes == null || minutes < 1 || minutes > 600) {
      setState(() => _error = 'Informe a duração em minutos (de 1 a 600)');
      return;
    }
    Navigator.of(context).pop((_titleController.text.trim(), minutes));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Adicionar item'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'Título (opcional)',
              hintText: 'Ex.: Aula 3',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _minutesController,
            decoration: InputDecoration(
              labelText: 'Duração',
              suffixText: 'min',
              errorText: _error,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Adicionar')),
      ],
    );
  }
}

/// Dialog para editar os minutos de um foco. O erro de regra aparece no campo.
class _FocusDialog extends StatefulWidget {
  const _FocusDialog({
    required this.title,
    required this.initialMinutes,
    required this.validate,
  });

  final String title;
  final int initialMinutes;

  /// Devolve a mensagem de erro, ou null se o valor vale.
  final String? Function(int minutes) validate;

  @override
  State<_FocusDialog> createState() => _FocusDialogState();
}

class _FocusDialogState extends State<_FocusDialog> {
  late final TextEditingController _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '${widget.initialMinutes}');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final minutes = int.tryParse(_controller.text.trim());
    if (minutes == null) {
      setState(() => _error = 'Informe os minutos');
      return;
    }
    final error = widget.validate(minutes);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pop(minutes);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        decoration: InputDecoration(
          labelText: 'Duração do foco',
          suffixText: 'min',
          errorText: _error,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Salvar')),
      ],
    );
  }
}
