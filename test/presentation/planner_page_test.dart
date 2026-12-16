import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:project_orange/core/theme/app_theme.dart';
import 'package:project_orange/domain/activity.dart';
import 'package:project_orange/domain/block_session.dart';
import 'package:project_orange/presentation/planner/planner_page.dart';

void main() {
  final blender = Activity(
    id: 'a1',
    name: 'Blender',
    weekdays: {DateTime.monday, DateTime.thursday},
    reminderHour: 20,
    reminderMinute: 0,
  );

  BlockSession? result;

  /// Abre o planejador por cima de uma tela com um botão, para poder
  /// capturar o bloco devolvido ao confirmar.
  Future<void> openPlannerPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    result = null;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () async {
                  result = await Navigator.of(context).push<BlockSession>(
                    MaterialPageRoute<BlockSession>(
                      builder: (_) => PlannerPage(activity: blender),
                    ),
                  );
                },
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
  }

  Future<void> addItem(
      WidgetTester tester,
      String title,
      String minutes,
      ) async {
    await tester.tap(find.text('Adicionar item'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), title);
    await tester.enterText(find.byType(TextField).at(1), minutes);
    await tester.tap(find.widgetWithText(FilledButton, 'Adicionar'));
    await tester.pumpAndSettle();
  }

  Future<void> editFocus(
      WidgetTester tester,
      String tileText,
      String minutes,
      ) async {
    await tester.tap(find.text(tileText));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), minutes);
    await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
    await tester.pumpAndSettle();
  }

  testWidgets('sem fila mostra a divisão padrão', (tester) async {
    await openPlannerPage(tester);

    expect(find.text('Planejar bloco'), findsOneWidget);
    expect(find.text('Blender'), findsOneWidget);
    expect(find.text('Foco 1 · 25 min'), findsOneWidget);
    expect(find.text('Foco 4 · 25 min'), findsOneWidget);
    expect(find.text('Total: 115 min · Margem: 5 min'), findsOneWidget);
  });

  testWidgets('adicionar um vídeo refaz a divisão', (tester) async {
    await openPlannerPage(tester);
    await addItem(tester, 'Aula 1', '40');

    expect(find.text('Aula 1'), findsOneWidget);
    expect(find.text('Foco 1 · 40 min'), findsOneWidget);
    expect(find.text('Foco 2 · 25 min'), findsNothing);
    expect(find.text('Total: 40 min · Margem: 80 min'), findsOneWidget);
  });

  testWidgets('o que não cabe aparece como sobra', (tester) async {
    await openPlannerPage(tester);
    await addItem(tester, 'Aula 1', '60');
    await addItem(tester, 'Aula 2', '60');

    expect(find.text('Foco 1 · 60 min'), findsOneWidget);
    expect(
      find.text('Ficam para o próximo bloco: Aula 2'),
      findsOneWidget,
    );
  });

  testWidgets('remover o item volta à divisão padrão', (tester) async {
    await openPlannerPage(tester);
    await addItem(tester, 'Aula 1', '40');

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();

    expect(find.text('Aula 1'), findsNothing);
    expect(find.text('Foco 4 · 25 min'), findsOneWidget);
  });

  testWidgets('editar um foco atualiza o total', (tester) async {
    await openPlannerPage(tester);
    await editFocus(tester, 'Foco 4 · 25 min', '20');

    expect(find.text('Foco 4 · 20 min'), findsOneWidget);
    expect(find.text('Total: 110 min · Margem: 10 min'), findsOneWidget);
  });

  testWidgets('foco que estoura 120 min mostra o erro no campo', (
      tester,
      ) async {
    await openPlannerPage(tester);
    await editFocus(tester, 'Foco 1 · 25 min', '30');

    expect(find.textContaining('passa de 120 min'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('Foco 1 · 25 min'), findsOneWidget);
  });

  testWidgets('refazer a divisão desfaz a edição', (tester) async {
    await openPlannerPage(tester);
    await editFocus(tester, 'Foco 4 · 25 min', '20');
    expect(find.text('Foco 4 · 20 min'), findsOneWidget);

    await tester.tap(find.text('Refazer divisão sugerida'));
    await tester.pumpAndSettle();

    expect(find.text('Foco 4 · 25 min'), findsOneWidget);
    expect(find.text('Refazer divisão sugerida'), findsNothing);
  });

  testWidgets('confirmar devolve o bloco planejado', (tester) async {
    await openPlannerPage(tester);
    await addItem(tester, 'Aula 1', '40');

    await tester.tap(find.widgetWithText(FilledButton, 'Confirmar plano'));
    await tester.pumpAndSettle();

    expect(result, isNotNull);
    expect(result!.activityId, 'a1');
    expect(result!.segments.length, 1);
    expect(result!.segments.single.focusMin, 40);
    expect(result!.status, BlockStatus.planned);
  });
}
