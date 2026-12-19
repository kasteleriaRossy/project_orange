import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:project_orange/core/theme/app_theme.dart';
import 'package:project_orange/domain/activity.dart';
import 'package:project_orange/domain/block_session.dart';
import 'package:project_orange/domain/study_mode.dart';
import 'package:project_orange/presentation/today/today_page.dart';

import '../support/activity_builders.dart';

void main() {
  BlockSession? result;

  // Segunda-feira 14/12/2026 e terça-feira 15/12/2026.
  final monday = DateTime(2026, 12, 14);
  final tuesday = DateTime(2026, 12, 15);

  Activity lessonOnMonday() => makeActivity(
    'a1',
    'Blender',
    days: {DateTime.monday},
    mode: StudyMode.withLesson,
  );

  /// Abre a tela Hoje por cima de uma tela com um botão, para capturar o
  /// bloco devolvido ao confirmar.
  Future<void> pumpToday(
      WidgetTester tester,
      Activity activity,
      DateTime today,
      ) async {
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
                      builder: (_) =>
                          TodayPage(activity: activity, today: today),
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

  bool lessonSwitch(WidgetTester tester) =>
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value;

  testWidgets('mostra o dia da semana e a data', (tester) async {
    await pumpToday(tester, lessonOnMonday(), monday);

    expect(find.text('Hoje'), findsOneWidget);
    expect(find.text('Blender'), findsOneWidget);
    expect(find.text('Seg, 14/12'), findsOneWidget);
  });

  testWidgets('o modo vem da agenda de hoje', (tester) async {
    await pumpToday(tester, lessonOnMonday(), monday);

    expect(find.text('Na agenda de hoje: com aula · 20:00'), findsOneWidget);
    expect(lessonSwitch(tester), isTrue);
    expect(find.textContaining('Primeiro a videoaula'), findsOneWidget);
  });

  testWidgets('dia fora da agenda começa em só prática', (tester) async {
    await pumpToday(tester, lessonOnMonday(), tuesday);

    expect(find.textContaining('não está na agenda'), findsOneWidget);
    expect(lessonSwitch(tester), isFalse);
    expect(
      find.text('4 focos de 25 min, pausas de 5 min · 115 min, margem de 5 min'),
      findsOneWidget,
    );
  });

  testWidgets('trocar o modo vale só para hoje', (tester) async {
    final activity = lessonOnMonday();
    await pumpToday(tester, activity, monday);

    await tester.tap(find.byType(SwitchListTile));
    await tester.pump();
    expect(lessonSwitch(tester), isFalse);
    expect(
      find.text('4 focos de 25 min, pausas de 5 min · 115 min, margem de 5 min'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Começar bloco'));
    await tester.pumpAndSettle();

    expect(result!.mode, StudyMode.practiceOnly);
    expect(result!.segments.length, 4);
    // A agenda da atividade não mudou.
    expect(activity.entryFor(DateTime.monday)!.mode, StudyMode.withLesson);
  });

  testWidgets('só prática devolve o bloco com os 4 focos', (tester) async {
    await pumpToday(tester, makeActivity('a1', 'Blender'), monday);

    await tester.tap(find.widgetWithText(FilledButton, 'Começar bloco'));
    await tester.pumpAndSettle();

    expect(result!.mode, StudyMode.practiceOnly);
    expect(result!.activityId, 'a1');
    expect(result!.segments.length, 4);
    expect(result!.focusTotalMin, 100);
  });

  testWidgets('com aula devolve o bloco sem focos', (tester) async {
    await pumpToday(tester, lessonOnMonday(), monday);

    await tester.tap(find.widgetWithText(FilledButton, 'Começar bloco'));
    await tester.pumpAndSettle();

    expect(result!.mode, StudyMode.withLesson);
    expect(result!.activityId, 'a1');
    expect(result!.segments, isEmpty);
  });
}
