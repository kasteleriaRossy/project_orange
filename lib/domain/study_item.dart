import 'validation.dart';

/// Item de estudo com duração conhecida, como uma videoaula de 40 min.
class StudyItem {
  StudyItem({
    required this.id,
    required String title,
    required this.durationMin,
  }) : title = title.trim() {
    ensure(id.isNotEmpty, 'id não pode ser vazio');
    ensure(this.title.isNotEmpty, 'título não pode ser vazio');
    ensure(durationMin > 0, 'duração deve ser maior que zero');
  }

  final String id;
  final String title;
  final int durationMin;
}
