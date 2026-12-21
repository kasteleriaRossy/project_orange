import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:project_orange/domain/activity.dart';
import 'package:project_orange/main.dart';
import 'package:project_orange/presentation/providers.dart';

import '../support/activity_builders.dart';
import '../support/fake_activity_repository.dart';
import '../support/fake_focus_record_repository.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester, Activity activity) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activityRepositoryProvider.overrideWithValue(
            FakeActivityRepository([activity]),
          ),
          focusRecordRepositoryProvider.overrideWithValue(
            FakeFocusRecordRepository(),
          ),
        ],
        child: const ProjectOrangeApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('o botão iniciar abre a tela Hoje e depois o timer', (
      tester,
      ) async {
    await pumpApp(tester, makeActivity('a1', 'Blender'));

    await tester.tap(find.byIcon(Icons.play_arrow));
    await tester.pumpAndSettle();
    expect(find.text('Hoje'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Começar bloco'));
    await tester.pumpAndSettle();

    expect(find.text('Foco 1 de 4'), findsOneWidget);
    expect(find.textContaining(RegExp(r'^2[45]:\d\d$')), findsOneWidget);
  });

  testWidgets('atividade inativa não pode iniciar um bloco', (tester) async {
    await pumpApp(tester, makeActivity('a1', 'Blender', isActive: false));

    final button = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.play_arrow),
    );
    expect(button.onPressed, isNull);
  });
}