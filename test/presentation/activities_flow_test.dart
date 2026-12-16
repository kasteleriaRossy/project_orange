import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:project_orange/domain/activity.dart';
import 'package:project_orange/main.dart';
import 'package:project_orange/presentation/providers.dart';

import '../support/fake_activity_repository.dart';

void main() {
  late FakeActivityRepository repo;

  Activity activity(
      String id,
      String name, {
        Set<int>? days,
        int hour = 20,
        int minute = 0,
      }) {
    return Activity(
      id: id,
      name: name,
      weekdays: days ?? {DateTime.monday, DateTime.thursday},
      reminderHour: hour,
      reminderMinute: minute,
    );
  }

  Future<void> pumpApp(
      WidgetTester tester, {
        List<Activity> initial = const [],
      }) async {
    tester.view.physicalSize = const Size(900, 1600);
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

  testWidgets('sem atividades mostra o estado vazio', (tester) async {
    await pumpApp(tester);

    expect(find.text('project_orange'), findsOneWidget);
    expect(find.text('Nenhuma atividade ainda'), findsOneWidget);
    expect(find.text('Nova atividade'), findsOneWidget);
  });

  testWidgets('lista as atividades salvas com dias e horário', (tester) async {
    await pumpApp(
      tester,
      initial: [
        activity('a1', 'Blender'),
        activity('a2', 'FL Studio', days: Activity.everyDay, hour: 21, minute: 30),
      ],
    );

    expect(find.text('Blender'), findsOneWidget);
    expect(find.text('Seg, Qui · 20:00'), findsOneWidget);
    expect(find.text('FL Studio'), findsOneWidget);
    expect(find.text('Todos os dias · 21:30'), findsOneWidget);
    expect(find.text('Nenhuma atividade ainda'), findsNothing);
  });

  testWidgets('cria uma atividade pelo formulário', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Nova atividade'));
    await tester.pumpAndSettle();
    expect(find.text('Criar atividade'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Blender');
    await tester.tap(find.widgetWithText(FilterChip, 'Seg'));
    await tester.tap(find.widgetWithText(FilterChip, 'Qui'));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
    await tester.pumpAndSettle();

    expect(find.text('Blender'), findsOneWidget);
    expect(find.text('Seg, Qui · 20:00'), findsOneWidget);
    expect(repo.items.length, 1);
    expect(repo.items.single.weekdays, {DateTime.monday, DateTime.thursday});
  });

  testWidgets('não salva sem nome e sem dias', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Nova atividade'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
    await tester.pumpAndSettle();

    expect(find.text('Informe um nome'), findsOneWidget);
    expect(find.text('Escolha ao menos um dia'), findsOneWidget);
    expect(find.text('Criar atividade'), findsOneWidget);
    expect(repo.items, isEmpty);
  });

  testWidgets('edita uma atividade tocando nela', (tester) async {
    await pumpApp(tester, initial: [activity('a1', 'Blender')]);

    await tester.tap(find.text('Blender'));
    await tester.pumpAndSettle();
    expect(find.text('Editar atividade'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      'Blender',
    );

    await tester.enterText(find.byType(TextField), 'Blender 3D');
    await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
    await tester.pumpAndSettle();

    expect(find.text('Blender 3D'), findsOneWidget);
    expect(repo.items.single.id, 'a1');
    expect(repo.items.single.name, 'Blender 3D');
    expect(repo.items.single.weekdays, {DateTime.monday, DateTime.thursday});
  });

  testWidgets('apaga uma atividade depois de confirmar', (tester) async {
    await pumpApp(
      tester,
      initial: [activity('a1', 'Blender'), activity('a2', 'FL Studio')],
    );

    await tester.tap(find.byIcon(Icons.more_vert).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apagar'));
    await tester.pumpAndSettle();
    expect(find.text('Apagar atividade?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Apagar'));
    await tester.pumpAndSettle();

    expect(find.text('Blender'), findsNothing);
    expect(find.text('FL Studio'), findsOneWidget);
    expect(repo.items.length, 1);
  });

  testWidgets('cancelar o apagar mantém a atividade', (tester) async {
    await pumpApp(tester, initial: [activity('a1', 'Blender')]);

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apagar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Cancelar'));
    await tester.pumpAndSettle();

    expect(find.text('Blender'), findsOneWidget);
    expect(repo.items.length, 1);
  });

  testWidgets('o interruptor liga e desliga a atividade', (tester) async {
    await pumpApp(tester, initial: [activity('a1', 'Blender')]);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(repo.items.single.isActive, isFalse);
    expect(find.text('Seg, Qui · 20:00 · Inativa'), findsOneWidget);
  });
}
