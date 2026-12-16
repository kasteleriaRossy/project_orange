import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:project_orange/domain/activity.dart';
import 'package:project_orange/main.dart';
import 'package:project_orange/presentation/providers.dart';

import '../support/fake_activity_repository.dart';

void main() {
  Activity blender({bool isActive = true}) => Activity(
    id: 'a1',
    name: 'Blender',
    weekdays: {DateTime.monday, DateTime.thursday},
    reminderHour: 20,
    reminderMinute: 0,
    isActive: isActive,
  );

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

  testWidgets('o botão de planejar abre o planejador e confirma o plano', (
      tester,
      ) async {
    await pumpApp(tester, blender());

    await tester.tap(find.byIcon(Icons.play_arrow));
    await tester.pumpAndSettle();
    expect(find.text('Planejar bloco'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Confirmar plano'));
    await tester.pumpAndSettle();

    expect(
      find.text('Bloco planejado: 4 focos, 100 min de foco.'),
      findsOneWidget,
    );
  });

  testWidgets('atividade inativa não pode ser planejada', (tester) async {
    await pumpApp(tester, blender(isActive: false));

    final button = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.play_arrow),
    );
    expect(button.onPressed, isNull);
  });
}
