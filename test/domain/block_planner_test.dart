import 'package:flutter_test/flutter_test.dart';
import 'package:project_orange/domain/block_planner.dart';
import 'package:project_orange/domain/block_session.dart';
import 'package:project_orange/domain/segment.dart';
import 'package:project_orange/domain/settings.dart';

void main() {
  late BlockPlanner planner;

  setUp(() => planner = BlockPlanner());

  List<int> focusOf(List<Segment> s) => s.map((x) => x.focusMin).toList();
  List<int> breaksOf(List<Segment> s) => s.map((x) => x.breakMin).toList();

  test('sem aula: 4 focos de 25 min com pausas de 5 min, somando 115', () {
    final plan = planner.planDefault();
    expect(focusOf(plan), [25, 25, 25, 25]);
    expect(breaksOf(plan), [5, 5, 5, 0]);
    expect(BlockPlanner.totalMin(plan), 115);
  });

  // A tabela de exemplos da RN04 (tempo restante -> focos).
  const cases = <int, List<int>>{
    120: [25, 25, 25, 25],
    80: [25, 25, 20],
    60: [25, 25],
    30: [25],
    20: [20],
    10: [],
  };
  for (final entry in cases.entries) {
    test('tempo restante de ${entry.key} min', () {
      expect(focusOf(planner.planFor(entry.key)), entry.value);
    });
  }

  test('a pausa entre focos é de 5 min e o último foco não tem pausa', () {
    final plan = planner.planFor(80);
    expect(breaksOf(plan), [5, 5, 0]);
    expect(BlockPlanner.totalMin(plan), 80);
  });

  test('o foco encurtado fica entre 15 e 24 min e vira o último', () {
    expect(focusOf(planner.planFor(45)), [25, 15]);
    expect(focusOf(planner.planFor(114)), [25, 25, 25, 24]);
  });

  test('com menos de 15 min não cria foco', () {
    expect(planner.planFor(14), isEmpty);
    expect(focusOf(planner.planFor(15)), [15]);
    expect(planner.planFor(0), isEmpty);
    expect(planner.planFor(-5), isEmpty);
  });

  test('nunca passa de 4 focos', () {
    expect(planner.planFor(500).length, 4);
  });

  test('o plano nunca passa do tempo restante e respeita os limites', () {
    for (var remaining = 0; remaining <= 120; remaining++) {
      final plan = planner.planFor(remaining);
      expect(
        BlockPlanner.totalMin(plan) <= remaining,
        isTrue,
        reason: 'restante $remaining',
      );
      expect(plan.length <= 4, isTrue, reason: 'restante $remaining');
      for (final s in plan) {
        expect(
          s.focusMin >= 15 && s.focusMin <= 25,
          isTrue,
          reason: 'restante $remaining',
        );
      }
      if (plan.isNotEmpty) {
        expect(plan.last.breakMin, 0, reason: 'restante $remaining');
      }
    }
  });

  test('usa as configurações de foco e pausa', () {
    final custom = BlockPlanner(
      settings: Settings(
        defaultFocusMin: 30,
        defaultBreakMin: 10,
        minFocusMin: 20,
      ),
    );
    final plan = custom.planFor(120);
    expect(focusOf(plan), [30, 30, 30]);
    expect(breaksOf(plan), [10, 10, 0]);
    expect(BlockPlanner.totalMin(plan), 110);
  });

  test('o plano forma um BlockSession válido', () {
    final block = BlockSession(
      id: 'b1',
      activityId: 'a1',
      segments: planner.planFor(80),
    );
    expect(block.segmentsTotalMin, 80);
  });
}