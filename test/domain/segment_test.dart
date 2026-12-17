import 'package:flutter_test/flutter_test.dart';
import 'package:project_orange/domain/segment.dart';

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
}