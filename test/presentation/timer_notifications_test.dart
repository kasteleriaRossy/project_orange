import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:project_orange/core/theme/app_theme.dart';
import 'package:project_orange/domain/block_planner.dart';
import 'package:project_orange/domain/block_session.dart';
import 'package:project_orange/presentation/providers.dart';
import 'package:project_orange/presentation/timer/timer_page.dart';

import '../support/fake_clock.dart';
import '../support/fake_focus_record_repository.dart';
import '../support/recording_notifier.dart';

void main() {
  late FakeClock clock;
  late RecordingNotifier notifier;

  Future<void> pumpTimer(WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    clock = FakeClock(DateTime(2026, 12, 14, 20));
    notifier = RecordingNotifier();
    final block = BlockSession(
      id: 'b1',
      activityId: 'a1',
      segments: BlockPlanner().planDefault(),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          focusRecordRepositoryProvider.overrideWithValue(
            FakeFocusRecordRepository(),
          ),
          appNotifierProvider.overrideWithValue(notifier),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: TimerPage(
            block: block,
            activityName: 'Blender',
            clock: clock.now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> advance(WidgetTester tester, Duration d) async {
    clock.advance(d);
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('começar o foco não gera notificação', (tester) async {
    await pumpTimer(tester);

    expect(notifier.shown, isEmpty);
  });

  testWidgets('avisa 2 minutos antes do fim do foco', (tester) async {
    await pumpTimer(tester);

    await advance(tester, const Duration(minutes: 23));

    expect(notifier.shown.length, 1);
    expect(notifier.shown.single.title, 'Blender');
    expect(
      notifier.shown.single.body,
      'Faltam 2 minutos para o fim do foco.',
    );
  });

  testWidgets('avisa o fim do foco e a hora da pausa', (tester) async {
    await pumpTimer(tester);

    await advance(tester, const Duration(minutes: 25));
    expect(
      notifier.shown.last.body,
      'O tempo do foco acabou. Conclua ou estenda.',
    );

    await tester.tap(find.text('Concluir foco'));
    await tester.pump();

    expect(notifier.shown.last.body, startsWith('Hora da pausa.'));
    expect(notifier.shown.length, 2);
  });
}
