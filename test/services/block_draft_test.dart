import 'package:flutter_test/flutter_test.dart';
import 'package:project_orange/domain/block_session.dart';
import 'package:project_orange/domain/study_item.dart';
import 'package:project_orange/services/block_draft.dart';

void main() {
  StudyItem item(String id, int min) =>
      StudyItem(id: id, title: 'Aula $id', durationMin: min);

  List<int> focusOf(BlockDraft d) => d.segments.map((s) => s.focusMin).toList();
  List<int> breaksOf(BlockDraft d) =>
      d.segments.map((s) => s.breakMin).toList();

  test('começa com a divisão padrão e sem fila', () {
    final draft = BlockDraft.initial();

    expect(focusOf(draft), [25, 25, 25, 25]);
    expect(breaksOf(draft), [5, 5, 5, 0]);
    expect(draft.items, isEmpty);
    expect(draft.leftover, isEmpty);
    expect(draft.totalMin, 115);
    expect(draft.marginMin, 5);
    expect(draft.edited, isFalse);
  });

  test('um vídeo de 40 min vira um foco de 40 min', () {
    final draft = BlockDraft.initial().withItem(item('a', 40));

    expect(focusOf(draft), [40]);
    expect(draft.items.length, 1);
    expect(draft.totalMin, 40);
    expect(draft.marginMin, 80);
    expect(draft.edited, isFalse);
  });

  test('dois vídeos de 40 min têm pausa de 8 min entre eles', () {
    final draft =
    BlockDraft.initial().withItem(item('a', 40)).withItem(item('b', 40));

    expect(focusOf(draft), [40, 40]);
    expect(breaksOf(draft), [8, 0]);
  });

  test('remover o último item volta à divisão padrão', () {
    final draft =
    BlockDraft.initial().withItem(item('a', 40)).withoutItem('a');

    expect(draft.items, isEmpty);
    expect(focusOf(draft), [25, 25, 25, 25]);
  });

  test('o que não cabe nas 2h vai para a sobra', () {
    final draft =
    BlockDraft.initial().withItem(item('a', 60)).withItem(item('b', 60));

    expect(focusOf(draft), [60]);
    expect(draft.leftover.map((i) => i.id), ['b']);
  });

  test('editar um foco recalcula a pausa e marca como editado', () {
    final draft = BlockDraft.initial().withFocus(0, 29);

    expect(focusOf(draft), [29, 25, 25, 25]);
    expect(breaksOf(draft), [6, 5, 5, 0]);
    expect(draft.totalMin, 120);
    expect(draft.marginMin, 0);
    expect(draft.edited, isTrue);
  });

  test('rejeita foco que estoura 120 min ou sai dos limites', () {
    final draft = BlockDraft.initial();

    expect(() => draft.withFocus(0, 30), throwsArgumentError);
    expect(() => draft.withFocus(0, 61), throwsArgumentError);
    expect(() => draft.withFocus(0, 0), throwsArgumentError);
    expect(() => draft.withFocus(9, 20), throwsArgumentError);
  });

  test('editar um foco mantém os itens e a pausa zero do último', () {
    final draft = BlockDraft.initial()
        .withItem(item('a', 40))
        .withItem(item('b', 40))
        .withFocus(1, 30);

    expect(focusOf(draft), [40, 30]);
    expect(breaksOf(draft), [8, 0]);
    expect(draft.segments[1].items.single.id, 'b');
  });

  test('mexer na fila ou refazer descarta a edição manual', () {
    final edited = BlockDraft.initial().withFocus(3, 20);
    expect(edited.edited, isTrue);

    final reset = edited.reset();
    expect(reset.edited, isFalse);
    expect(focusOf(reset), [25, 25, 25, 25]);

    final withItem = edited.withItem(item('a', 40));
    expect(withItem.edited, isFalse);
    expect(focusOf(withItem), [40]);
  });

  test('toSession cria um bloco planejado com a divisão atual', () {
    final session = BlockDraft.initial().toSession(id: 'b1', activityId: 'a1');

    expect(session.activityId, 'a1');
    expect(session.status, BlockStatus.planned);
    expect(session.segments.length, 4);
    expect(session.marginMin, 5);
  });
}
