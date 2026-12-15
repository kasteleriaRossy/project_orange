import 'package:flutter_test/flutter_test.dart';
import 'package:project_orange/main.dart';

void main() {
  testWidgets('abre a tela inicial', (tester) async {
    await tester.pumpWidget(const ProjectOrangeApp());

    expect(find.text('project_orange'), findsOneWidget);
    expect(find.text('Nenhuma atividade ainda'), findsOneWidget);
  });
}