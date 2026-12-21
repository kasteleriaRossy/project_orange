import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:project_orange/core/theme/app_theme.dart';
import 'package:project_orange/domain/block_planner.dart';
import 'package:project_orange/domain/block_session.dart';
import 'package:project_orange/domain/segment.dart';
import 'package:project_orange/domain/study_mode.dart';
import 'package:project_orange/presentation/providers.dart';
import 'package:project_orange/presentation/timer/timer_page.dart';

import '../support/fake_clock.dart';
import '../support/fake_focus_record_repository.dart';

void main() {
  late FakeClock clock;
  late FakeFocusRecordRepository repo;

  BlockSession practiceBlock() => BlockSession(
    id: 'b1',
    activityId: 'a1',
    segments: BlockPlanner().planDefault(),
  );

  BlockSession lessonBlock() => BlockSession(
    id: 'b1',
    activityId: 'a1',
    mode: StudyMode.withLesson,
    segments: [],
  );

  /// Abre o timer por cima de uma tela com um botão, para poder ver o que
  /// acontece ao sair.
  Future<void> pumpTimer(WidgetTester tester, BlockSession block) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    clock = FakeClock(DateTime(2026, 12, 14, 20));
    repo = FakeFocusRecordRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [focusRecordRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(
          theme: AppTheme.light,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: () {
                    Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => TimerPage(
                          block: block,
                          activityName: 'Blender',
                          clock: clock.now,
                        ),
                      ),
                    );
                  },
                  child: const Text('abrir'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
  }

  /// Anda o relógio falso e deixa o timer de 1 segundo da tela disparar.
  Future<void> advance(WidgetTester tester, Duration d) async {
    clock.advance(d);
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('bloco só prática mostra o foco e a contagem', (tester) async {
    await pumpTimer(tester, practiceBlock());

    expect(find.text('Blender'), findsOneWidget);
    expect(find.text('Foco 1 de 4'), findsOneWidget);
    expect(find.text('25:00'), findsOneWidget);
    expect(find.text('Pausar'), findsOneWidget);
    expect(find.text('Concluir foco'), findsOneWidget);
  });

  testWidgets('a contagem acompanha o relógio', (tester) async {
    await pumpTimer(tester, practiceBlock());

    await advance(tester, const Duration(minutes: 10));

    expect(find.text('15:00'), findsOneWidget);
  });

  testWidgets('no fim do foco dá para estender', (tester) async {
    await pumpTimer(tester, practiceBlock());

    await advance(tester, const Duration(minutes: 25));
    expect(find.text('O tempo do foco acabou'), findsOneWidget);
    expect(find.text('Estender +5 min (restam 2)'), findsOneWidget);

    await tester.tap(find.text('Estender +5 min (restam 2)'));
    await tester.pump();

    expect(find.text('Foco 1 de 4'), findsOneWidget);
    expect(find.text('05:00'), findsOneWidget);
  });

  testWidgets('com aula: o cronômetro sobe e terminar monta os focos', (
      tester,
      ) async {
    await pumpTimer(tester, lessonBlock());
    expect(find.text('Videoaula'), findsOneWidget);
    expect(find.text('00:00'), findsOneWidget);

    await advance(tester, const Duration(minutes: 40));
    expect(find.text('40:00'), findsOneWidget);

    await tester.tap(find.text('Terminei a aula'));
    await tester.pump();

    expect(find.text('Foco 1 de 3'), findsOneWidget);
    expect(find.text('25:00'), findsOneWidget);
    expect(repo.saved.length, 1);
  });

  testWidgets('concluir o foco leva à pausa e pular volta ao foco', (
      tester,
      ) async {
    await pumpTimer(tester, practiceBlock());

    await tester.tap(find.text('Concluir foco'));
    await tester.pump();
    expect(find.text('Pausa'), findsOneWidget);
    expect(find.text('Pular pausa'), findsOneWidget);

    await tester.tap(find.text('Pular pausa'));
    await tester.pump();

    expect(find.text('Foco 2 de 4'), findsOneWidget);
  });

  testWidgets('sair durante o foco pede confirmação e abandona', (
      tester,
      ) async {
    await pumpTimer(tester, practiceBlock());

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('Abandonar o bloco?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Abandonar'));
    await tester.pumpAndSettle();

    expect(find.text('abrir'), findsOneWidget);
    expect(repo.saved, isEmpty);
  });

  testWidgets('continuar mantém o bloco rodando', (tester) async {
    await pumpTimer(tester, practiceBlock());

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Continuar'));
    await tester.pumpAndSettle();

    expect(find.text('Foco 1 de 4'), findsOneWidget);
  });

  testWidgets('bloco concluído mostra o resumo e a pausa longa', (
      tester,
      ) async {
    await pumpTimer(
      tester,
      BlockSession(
        id: 'b9',
        activityId: 'a1',
        segments: [Segment(focusMin: 25, breakMin: 0)],
      ),
    );
    expect(find.text('Foco 1 de 1'), findsOneWidget);

    await advance(tester, const Duration(minutes: 25));
    await tester.tap(find.text('Concluir foco'));
    await tester.pump();

    expect(find.text('Bloco concluído'), findsOneWidget);
    expect(find.textContaining('25 min de foco'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Pausa longa'));
    await tester.pumpAndSettle();
    expect(find.text('Quanto tempo de pausa?'), findsOneWidget);

    await tester.tap(find.text('Pausa de 20 min'));
    await tester.pumpAndSettle();

    expect(find.text('Pausa longa'), findsOneWidget);
    expect(find.text('20:00'), findsOneWidget);
  });

  testWidgets('encerrar termina o bloco e voltar sai da tela', (tester) async {
    await pumpTimer(
      tester,
      BlockSession(
        id: 'b9',
        activityId: 'a1',
        segments: [Segment(focusMin: 25, breakMin: 0)],
      ),
    );

    await advance(tester, const Duration(minutes: 25));
    await tester.tap(find.text('Concluir foco'));
    await tester.pump();
    await tester.tap(find.text('Encerrar'));
    await tester.pump();

    expect(find.text('Bloco encerrado'), findsOneWidget);

    await tester.tap(find.text('Voltar'));
    await tester.pumpAndSettle();

    expect(find.text('abrir'), findsOneWidget);
  });
}
