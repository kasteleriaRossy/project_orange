import 'package:flutter_test/flutter_test.dart';
import 'package:project_orange/domain/segment.dart';
import 'package:project_orange/domain/study_item.dart';

void main() {
  test('totalMin soma foco e pausa', () {
    expect(Segment(focusMin: 25, breakMin: 5).totalMin, 30);
  });

  test('aceita pausa zero (último segmento do bloco)', () {
    expect(Segment(focusMin: 25, breakMin: 0).totalMin, 25);
  });

  test('rejeita foco zero ou pausa negativa', () {
    expect(() => Segment(focusMin: 0, breakMin: 5), throwsArgumentError);
    expect(() => Segment(focusMin: 25, breakMin: -1), throwsArgumentError);
  });

  test('guarda os itens do segmento', () {
    final video = StudyItem(id: 'v1', title: 'Aula 1', durationMin: 40);
    final s = Segment(focusMin: 40, breakMin: 8, items: [video]);
    expect(s.items.single.title, 'Aula 1');
  });

  test('item rejeita duração zero e título vazio', () {
    expect(
          () => StudyItem(id: 'v1', title: 'Aula', durationMin: 0),
      throwsArgumentError,
    );
    expect(
          () => StudyItem(id: 'v1', title: ' ', durationMin: 10),
      throwsArgumentError,
    );
  });
}
