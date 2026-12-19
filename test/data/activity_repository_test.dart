import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_orange/data/app_database.dart';
import 'package:project_orange/data/drift_activity_repository.dart';
import 'package:project_orange/domain/activity.dart';
import 'package:project_orange/domain/schedule_entry.dart';
import 'package:project_orange/domain/study_mode.dart';

import '../support/activity_builders.dart';

void main() {
  late AppDatabase db;
  late DriftActivityRepository repo;

  List<String> names(List<Activity> list) => list.map((a) => a.name).toList();

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = DriftActivityRepository(db);
  });

  tearDown(() => db.close());

  test('salva e lê uma atividade', () async {
    await repo.save(makeActivity('a1', 'Blender'));

    final loaded = await repo.getById('a1');
    expect(loaded, isNotNull);
    expect(loaded!.name, 'Blender');
    expect(loaded.weekdays, {DateTime.monday, DateTime.thursday});
    expect(loaded.schedule.first.reminderHour, 20);
    expect(loaded.schedule.first.reminderMinute, 0);
    expect(loaded.isActive, isTrue);
  });

  test('guarda horário e modo de cada dia', () async {
    await repo.save(
      Activity(
        id: 'a1',
        name: 'Blender',
        schedule: [
          ScheduleEntry(
            weekday: DateTime.monday,
            reminderHour: 20,
            reminderMinute: 0,
            mode: StudyMode.withLesson,
          ),
          ScheduleEntry(
            weekday: DateTime.saturday,
            reminderHour: 14,
            reminderMinute: 30,
          ),
        ],
      ),
    );

    final loaded = await repo.getById('a1');
    final monday = loaded!.entryFor(DateTime.monday)!;
    final saturday = loaded.entryFor(DateTime.saturday)!;
    expect(monday.mode, StudyMode.withLesson);
    expect(monday.reminderHour, 20);
    expect(saturday.mode, StudyMode.practiceOnly);
    expect(saturday.reminderHour, 14);
    expect(saturday.reminderMinute, 30);
  });

  test('todos os dias da semana voltam iguais', () async {
    await repo.save(makeActivity('a1', 'Roteiro', days: Activity.everyDay));

    final loaded = await repo.getById('a1');
    expect(loaded!.weekdays, Activity.everyDay);
  });

  test('getAll devolve em ordem de nome', () async {
    await repo.save(makeActivity('a1', 'Música'));
    await repo.save(makeActivity('a2', 'Blender'));
    await repo.save(makeActivity('a3', 'FL Studio'));

    expect(names(await repo.getAll()), ['Blender', 'FL Studio', 'Música']);
  });

  test('salvar de novo com o mesmo id atualiza a atividade', () async {
    await repo.save(makeActivity('a1', 'Blender'));
    await repo.save(
      makeActivity('a1', 'Blender 3D', days: {DateTime.tuesday}),
    );

    final all = await repo.getAll();
    expect(all.length, 1);
    expect(all.single.name, 'Blender 3D');
    expect(all.single.weekdays, {DateTime.tuesday});
  });

  test('guarda uma atividade inativa', () async {
    await repo.save(makeActivity('a1', 'Blender', isActive: false));

    final loaded = await repo.getById('a1');
    expect(loaded!.isActive, isFalse);
  });

  test('apagar remove só a atividade escolhida', () async {
    await repo.save(makeActivity('a1', 'Blender'));
    await repo.save(makeActivity('a2', 'Música'));

    await repo.delete('a1');

    expect(names(await repo.getAll()), ['Música']);
  });

  test('apagar também remove a agenda da atividade', () async {
    await repo.save(makeActivity('a1', 'Blender'));

    await repo.delete('a1');

    expect(await db.select(db.scheduleEntries).get(), isEmpty);
  });

  test('getById devolve null quando não existe', () async {
    expect(await repo.getById('nao-existe'), isNull);
  });

  test('watchAll emite de novo quando uma atividade é salva', () async {
    await repo.save(makeActivity('a1', 'Blender'));

    final expectation = expectLater(
      repo.watchAll().map((list) => names(list).join(',')).distinct(),
      emitsInOrder(['Blender', 'Blender,Música']),
    );

    await repo.save(makeActivity('a2', 'Música'));
    await expectation;
  });
}