import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:project_orange/domain/activity.dart';
import 'package:project_orange/main.dart';
import 'package:project_orange/presentation/providers.dart';

import '../support/activity_builders.dart';
import '../support/fake_activity_repository.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester, Activity activity) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final repo = FakeActivityRepository([activity]);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [activityRepositoryProvider.overrideWithValue(repo)],
        child: const ProjectOrangeApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('o botão iniciar abre a tela Hoje e começa o bloco', (
      tester,
      ) async {
    await pumpApp(tester, makeActivity('a1', 'Blender'));

    await tester.tap(find.byIcon(Icons.play_arrow));
    await tester.pumpAndSettle();
    expect(find.text('Hoje'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Começar bloco'));
    await tester.pumpAndSettle();

    expect(
      find.text('Bloco pronto: 4 focos, 100 min de foco.'),
      findsOneWidget,
    );
  });

  testWidgets('atividade inativa não pode iniciar um bloco', (tester) async {
    await pumpApp(tester, makeActivity('a1', 'Blender', isActive: false));

    final button = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.play_arrow),
    );
    expect(button.onPressed, isNull);
  });
}
