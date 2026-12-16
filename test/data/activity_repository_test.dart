import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_orange/data/app_database.dart';
import 'package:project_orange/data/drift_activity_repository.dart';
import 'package:project_orange/domain/activity.dart';

void main() {
  late AppDatabase db;
  late DriftActivityRepository repo;

  Activity activity(
      String id,
      String name, {
        Set<int>? days,
        bool isActive = true,
      }) {
    return Activity(
      id: id,
      name: name,
      weekdays: days ?? {DateTime.monday, DateTime.thursday},
      reminderHour: 20,
      reminderMinute: 0,
      isActive: isActive,
    );
  }

  List<String> names(List<Activity> list) => list.map((a) => a.name).toList();

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = DriftActivityRepository(db);
  });

  tearDown(() => db.close());

  test('salva e lê uma atividade', () async {
    await repo.save(activity('a1', 'Blender'));

    final loaded = await repo.getById('a1');
    expect(loaded, isNotNull);
    expect(loaded!.name, 'Blender');
    expect(loaded.weekdays, {DateTime.monday, DateTime.thursday});
    expect(loaded.reminderHour, 20);
    expect(loaded.reminderMinute, 0);
    expect(loaded.isActive, isTrue);
  });

  test('todos os dias da semana voltam iguais', () async {
    await repo.save(activity('a1', 'Roteiro', days: Activity.everyDay));

    final loaded = await repo.getById('a1');
    expect(loaded!.weekdays, Activity.everyDay);
  });

  test('getAll devolve em ordem de nome', () async {
    await repo.save(activity('a1', 'Música'));
    await repo.save(activity('a2', 'Blender'));
    await repo.save(activity('a3', 'FL Studio'));

    expect(names(await repo.getAll()), ['Blender', 'FL Studio', 'Música']);
  });

  test('salvar de novo com o mesmo id atualiza a atividade', () async {
    await repo.save(activity('a1', 'Blender'));
    await repo.save(
      activity('a1', 'Blender 3D').copyWith(weekdays: {DateTime.tuesday}),
    );

    final all = await repo.getAll();
    expect(all.length, 1);
    expect(all.single.name, 'Blender 3D');
    expect(all.single.weekdays, {DateTime.tuesday});
  });

  test('guarda uma atividade inativa', () async {
    await repo.save(activity('a1', 'Blender', isActive: false));

    final loaded = await repo.getById('a1');
    expect(loaded!.isActive, isFalse);
  });

  test('apagar remove só a atividade escolhida', () async {
    await repo.save(activity('a1', 'Blender'));
    await repo.save(activity('a2', 'Música'));

    await repo.delete('a1');

    expect(names(await repo.getAll()), ['Música']);
  });

  test('getById devolve null quando não existe', () async {
    expect(await repo.getById('nao-existe'), isNull);
  });

  test('watchAll emite de novo quando uma atividade é salva', () async {
    await repo.save(activity('a1', 'Blender'));

    final expectation = expectLater(
      repo.watchAll().map(names),
      emitsInOrder([
        ['Blender'],
        ['Blender', 'Música'],
      ]),
    );

    await repo.save(activity('a2', 'Música'));
    await expectation;
  });
}
