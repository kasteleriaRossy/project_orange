import '../domain/block_planner.dart';
import '../domain/block_session.dart';
import '../domain/segment.dart';
import '../domain/study_item.dart';
import '../domain/validation.dart';

/// Rascunho de um bloco enquanto o usuário monta e ajusta a divisão.
/// É imutável: cada ação devolve um rascunho novo.
class BlockDraft {
  BlockDraft._(
      this._planner,
      List<StudyItem> items,
      List<Segment> segments,
      List<StudyItem> leftover,
      this.edited,
      )   : items = List<StudyItem>.unmodifiable(items),
        segments = List<Segment>.unmodifiable(segments),
        leftover = List<StudyItem>.unmodifiable(leftover);

  /// Rascunho inicial: sem fila, com a divisão padrão (RN02).
  factory BlockDraft.initial([BlockPlanner? planner]) {
    final p = planner ?? BlockPlanner();
    return BlockDraft._(p, const [], p.planDefault(), const [], false);
  }

  final BlockPlanner _planner;

  /// Fila de itens informada pelo usuário.
  final List<StudyItem> items;

  /// Divisão atual do bloco.
  final List<Segment> segments;

  /// Itens que não couberam nas 2h.
  final List<StudyItem> leftover;

  /// A divisão foi editada à mão?
  final bool edited;

  int get totalMin => BlockPlanner.totalMin(segments);

  int get marginMin => BlockSession.blockMinutes - totalMin;

  /// Adiciona um item à fila e refaz a divisão sugerida (RN04).
  BlockDraft withItem(StudyItem item) => _replan([...items, item]);

  /// Remove um item da fila e refaz a divisão sugerida.
  BlockDraft withoutItem(String id) {
    return _replan([
      for (final item in items)
        if (item.id != id) item,
    ]);
  }

  /// Descarta as edições manuais e volta à divisão sugerida.
  BlockDraft reset() => _replan(items);

  /// Muda o foco de um segmento (RN03). A pausa dele é recalculada.
  /// Lança [ArgumentError] com mensagem para o usuário se o valor não vale.
  BlockDraft withFocus(int index, int focusMin) {
    ensure(index >= 0 && index < segments.length, 'Foco inexistente');
    final maxFocus = _planner.settings.maxFocusMin;
    ensure(
      focusMin >= 1 && focusMin <= maxFocus,
      'O foco deve ter de 1 a $maxFocus min',
    );

    final updated = [...segments];
    final isLast = index == segments.length - 1;
    updated[index] = segments[index].copyWith(
      focusMin: focusMin,
      breakMin: isLast ? 0 : _planner.breakFor(focusMin),
    );
    ensure(
      _planner.validate(updated),
      'Com esse foco o bloco passa de ${BlockSession.blockMinutes} min',
    );
    return BlockDraft._(_planner, items, updated, leftover, true);
  }

  /// Transforma o rascunho em um bloco pronto para o timer.
  BlockSession toSession({required String id, required String activityId}) {
    return BlockSession(id: id, activityId: activityId, segments: segments);
  }

  BlockDraft _replan(List<StudyItem> newItems) {
    if (newItems.isEmpty) {
      return BlockDraft._(
        _planner,
        const [],
        _planner.planDefault(),
        const [],
        false,
      );
    }
    final result = _planner.planFromItems(newItems);
    return BlockDraft._(
      _planner,
      newItems,
      result.segments,
      result.leftover,
      false,
    );
  }
}
