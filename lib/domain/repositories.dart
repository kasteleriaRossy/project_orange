import 'activity.dart';
import 'focus_record.dart';

/// Acesso às atividades salvas.
abstract class ActivityRepository {
  /// Todas as atividades, em ordem de nome.
  Future<List<Activity>> getAll();

  /// Igual a [getAll], mas emite de novo sempre que algo muda.
  Stream<List<Activity>> watchAll();

  Future<Activity?> getById(String id);

  /// Cria a atividade ou atualiza se o id já existir.
  Future<void> save(Activity activity);

  /// Apaga a atividade. O histórico de focos dela é mantido.
  Future<void> delete(String id);
}

/// Acesso ao histórico de focos concluídos (RN09).
abstract class FocusRecordRepository {
  /// Salva os registros. Um id que já existe é atualizado, não duplicado.
  Future<void> saveAll(List<FocusRecord> records);

  /// Todos os registros, do mais antigo para o mais novo.
  Future<List<FocusRecord>> getAll();

  Future<List<FocusRecord>> getByActivity(String activityId);

  /// Registros com data de [from] (inclusive) até [to] (exclusive).
  Future<List<FocusRecord>> getBetween(DateTime from, DateTime to);
}