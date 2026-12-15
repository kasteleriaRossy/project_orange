import 'package:flutter_test/flutter_test.dart';
import 'package:project_orange/domain/settings.dart';

void main() {
  test('valores padrão seguem as regras de negócio', () {
    final s = Settings();
    expect(s.defaultFocusMin, 25);
    expect(s.defaultBreakMin, 5);
    expect(s.longBreakMin, 15);
    expect(s.maxFocusMin, 60);
    expect(s.extensionMin, 5);
    expect(s.maxExtensions, 2);
    expect(s.warningLeadMin, 2);
  });

  test('pausa longa só entre 15 e 30 min', () {
    expect(() => Settings(longBreakMin: 14), throwsArgumentError);
    expect(() => Settings(longBreakMin: 31), throwsArgumentError);
    expect(Settings(longBreakMin: 30).longBreakMin, 30);
  });

  test('foco padrão não pode passar do foco máximo', () {
    expect(
          () => Settings(defaultFocusMin: 70, maxFocusMin: 60),
      throwsArgumentError,
    );
  });
}
