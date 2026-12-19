import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:project_orange/domain/activity.dart';
import 'package:project_orange/domain/schedule_entry.dart';
import 'package:project_orange/domain/study_mode.dart';
import 'package:project_orange/main.dart';
import 'package:project_orange/presentation/providers.dart';

import '../support/fake_activity_repository.dart';

void main() {
  late FakeActivityRepository repo;

  Future<void> pumpApp(
      WidgetTester tester, {
        List<Activity> initial = const [],
      }) async {
    tester.view.physicalSize = const Size(900, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    repo = FakeActivityRepository(initial);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [activityRepositoryProvider.overrideWithValue(repo)],
        child: const ProjectOrangeApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openNewForm(WidgetTester tester) async {
    await tester.tap(find.text('Nova atividade'));
    await tester.pumpAndSettle();
  }

  Future<void> tapDay(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(FilterChip, label));
    await tester.pump();
  }

  bool lessonOn(WidgetTester tester, int day) {
    return tester
        .widget<SwitchListTile>(find.byKey(ValueKey('mode-$day')))
        .value;
  }

  testWidgets('ao marcar um dia aparece o cartão com horário e modo', (
      tester,
      ) async {
    await pumpApp(tester);
    await openNewForm(tester);
    expect(find.byKey(const ValueKey('mode-1')), findsNothing);

    await tapDay(tester, 'Seg');

    expect(find.text('Segunda'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('time-1')),
        matching: find.text('20:00'),
      ),
      findsOneWidget,
    );
    expect(lessonOn(tester, 1), isFalse);
  });

  testWidgets('cria uma atividade com modo diferente em cada dia', (
      tester,
      ) async {
    await pumpApp(tester);
    await openNewForm(tester);

    await tester.enterText(find.byType(TextField), 'Blender');
    await tapDay(tester, 'Seg');
    await tapDay(tester, 'Qui');
    await tapDay(tester, 'Sáb');
    await tester.tap(find.byKey(const ValueKey('mode-1')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('mode-4')));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
    await tester.pumpAndSettle();

    final saved = repo.items.single;
    expect(saved.entryFor(DateTime.monday)!.mode, StudyMode.withLesson);
    expect(saved.entryFor(DateTime.thursday)!.mode, StudyMode.withLesson);
    expect(saved.entryFor(DateTime.saturday)!.mode, StudyMode.practiceOnly);
    expect(
      find.text('Seg 20:00 (aula) · Qui 20:00 (aula) · Sáb 20:00'),
      findsOneWidget,
    );
  });

  testWidgets('editar mostra e mantém horário e modo de cada dia', (
      tester,
      ) async {
    await pumpApp(
      tester,
      initial: [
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
      ],
    );
    expect(find.text('Seg 20:00 (aula) · Sáb 14:30'), findsOneWidget);

    await tester.tap(find.text('Blender'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(const ValueKey('time-6')),
        matching: find.text('14:30'),
      ),
      findsOneWidget,
    );
    expect(lessonOn(tester, 1), isTrue);
    expect(lessonOn(tester, 6), isFalse);

    await tester.enterText(find.byType(TextField), 'Blender 3D');
    await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
    await tester.pumpAndSettle();

    final saved = repo.items.single;
    expect(saved.name, 'Blender 3D');
    expect(saved.entryFor(DateTime.monday)!.mode, StudyMode.withLesson);
    expect(saved.entryFor(DateTime.saturday)!.reminderHour, 14);
    expect(saved.entryFor(DateTime.saturday)!.reminderMinute, 30);
    expect(saved.entryFor(DateTime.saturday)!.mode, StudyMode.practiceOnly);
  });

  testWidgets('desmarcar um dia remove o cartão dele', (tester) async {
    await pumpApp(tester);
    await openNewForm(tester);

    await tapDay(tester, 'Seg');
    expect(find.byKey(const ValueKey('mode-1')), findsOneWidget);

    await tapDay(tester, 'Seg');
    expect(find.byKey(const ValueKey('mode-1')), findsNothing);
  });

  testWidgets('"Todos os dias" cria um cartão para cada dia', (tester) async {
    await pumpApp(tester);
    await openNewForm(tester);

    await tester.tap(find.text('Todos os dias'));
    await tester.pump();
    for (var day = 1; day <= 7; day++) {
      expect(find.byKey(ValueKey('mode-$day')), findsOneWidget);
    }

    await tester.enterText(find.byType(TextField), 'Roteiro');
    await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
    await tester.pumpAndSettle();

    expect(repo.items.single.weekdays, Activity.everyDay);
    expect(find.text('Todos os dias · 20:00'), findsOneWidget);
  });
}
