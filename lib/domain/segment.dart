import 'validation.dart';

/// Um período de foco seguido de uma pausa. O último segmento de um bloco
/// tem pausa 0, porque depois dele vem a pausa longa opcional.
class Segment {
  Segment({required this.focusMin, required this.breakMin}) {
    ensure(focusMin > 0, 'o foco deve ser maior que zero');
    ensure(breakMin >= 0, 'a pausa não pode ser negativa');
  }

  final int focusMin;
  final int breakMin;

  int get totalMin => focusMin + breakMin;

  Segment copyWith({int? focusMin, int? breakMin}) {
    return Segment(
      focusMin: focusMin ?? this.focusMin,
      breakMin: breakMin ?? this.breakMin,
    );
  }
}