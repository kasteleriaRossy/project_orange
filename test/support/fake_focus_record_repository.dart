import 'package:project_orange/domain/focus_record.dart';
import 'package:project_orange/domain/repositories.dart';

/// Histórico em memória para testes, sem banco. Com [failing] simula falha
/// ao gravar.
class FakeFocusRecordRepository implements FocusRecordRepository {
  FakeFocusRecordRepository({this.failing = false});

  final bool failing;

  /// Registros gravados até agora, na ordem em que chegaram.
  final List<FocusRecord> saved = [];

  @override
  Future<void> saveAll(List<FocusRecord> records) async {
    if (failing) {
      throw StateError('falha simulada ao gravar');
    }
    saved.addAll(records);
  }

  @override
  Future<List<FocusRecord>> getAll() async => List.of(saved);

  @override
  Future<List<FocusRecord>> getByActivity(String activityId) async {
    return saved.where((r) => r.activityId == activityId).toList();
  }

  @override
  Future<List<FocusRecord>> getBetween(DateTime from, DateTime to) async {
    return saved
        .where((r) => !r.date.isBefore(from) && r.date.isBefore(to))
        .toList();
  }
}
