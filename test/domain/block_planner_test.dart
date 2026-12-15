import 'package:flutter_test/flutter_test.dart';
import 'package:project_orange/domain/block_planner.dart';
import 'package:project_orange/domain/block_session.dart';
import 'package:project_orange/domain/segment.dart';
import 'package:project_orange/domain/settings.dart';
import 'package:project_orange/domain/study_item.dart';

void main() {
  late BlockPlanner planner;

  setUp(() => planner = BlockPlanner());

  StudyItem item(String id, int min) =>
      StudyItem(id: id, title: 'Aula $id', durationMin: min);

  List<int> focusOf(List<Segment> s) => s.map((x) => x.focusMin).toList();
  List<int> breaksOf(List<Segment> s) => s.map((x) => x.breakMin).toList();

  group('breakFor', () {
    test('é 1/5 do foco, com mínimo de 5 min', () {
      expect(planner.breakFor(25), 5);
      expect(planner.breakFor(40), 8);
      expect(planner.breakFor(50), 10);
      expect(planner.breakFor(60), 12);
      expect(planner.breakFor(15), 5);
      expect(planner.breakFor(20), 5);
    });
  });

  group('planDefault (RN02)', () {
    test('4 focos de 25 min com pausas de 5 min, somando 115', () {
      final plan = planner.planDefault();
      expect(focusOf(plan), [25, 25, 25, 25]);
      expect(breaksOf(plan), [5, 5, 5, 0]);
      expect(BlockPlanner.totalMin(plan), 115);
      expect(planner.validate(plan), isTrue);
    });

    test('respeita as 2h quando o foco padrão é maior', () {
      final custom = BlockPlanner(
        settings: Settings(defaultFocusMin: 40, defaultBreakMin: 8),
      );
      final plan = custom.planDefault();
      expect(plan.length, 2);
      expect(breaksOf(plan), [8, 0]);
      expect(BlockPlanner.totalMin(plan), 88);
    });
  });

  group('planCustom (RN03)', () {
    test('2 focos de 50 min', () {
      final plan = planner.planCustom([50, 50]);
      expect(focusOf(plan), [50, 50]);
      expect(breaksOf(plan), [10, 0]);
      expect(BlockPlanner.totalMin(plan), 110);
    });

    test('3 focos de 35 min cabem em 119 min', () {
      final plan = planner.planCustom([35, 35, 35]);
      expect(breaksOf(plan), [7, 7, 0]);
      expect(BlockPlanner.totalMin(plan), 119);
    });

    test('rejeita soma acima de 120 min', () {
      expect(() => planner.planCustom([60, 60]), throwsArgumentError);
    });

    test('rejeita foco acima do máximo, zero ou lista vazia', () {
      expect(() => planner.planCustom([61]), throwsArgumentError);
      expect(() => planner.planCustom([0]), throwsArgumentError);
      expect(() => planner.planCustom([]), throwsArgumentError);
    });
  });

  group('planFromItems (RN04)', () {
    test('um vídeo de 40 min vira um foco de 40 min', () {
      final result = planner.planFromItems([item('v', 40)]);
      expect(focusOf(result.segments), [40]);
      expect(breaksOf(result.segments), [0]);
      expect(result.leftover, isEmpty);
    });

    test('dois vídeos de 40 min têm pausa de 8 min entre eles', () {
      final result = planner.planFromItems([item('a', 40), item('b', 40)]);
      expect(focusOf(result.segments), [40, 40]);
      expect(breaksOf(result.segments), [8, 0]);
      expect(result.marginMin, 32);
    });

    test('vídeo de exatamente 60 min não é cortado', () {
      final result = planner.planFromItems([item('v', 60)]);
      expect(focusOf(result.segments), [60]);
      expect(result.segments.single.items.single.id, 'v');
    });

    test('agrupa itens curtos até 25 a 35 min de foco', () {
      final result = planner.planFromItems([
        item('a', 15),
        item('b', 10),
        item('c', 20),
      ]);
      expect(focusOf(result.segments), [25, 20]);
      expect(breaksOf(result.segments), [5, 0]);
      expect(result.segments.first.items.length, 2);
    });

    test('não junta itens curtos que passariam de 35 min', () {
      final result = planner.planFromItems([item('a', 24), item('b', 24)]);
      expect(focusOf(result.segments), [24, 24]);
    });

    test('divide vídeo acima de 60 min em partes parecidas', () {
      final result = planner.planFromItems([item('v', 70)]);
      expect(focusOf(result.segments), [35, 35]);
      expect(breaksOf(result.segments), [7, 0]);
      expect(result.segments.first.items.single.id, 'v#1');
      expect(
        result.segments.first.items.single.title,
        'Aula v (parte 1/2)',
      );
    });

    test('mistura de itens: 15, 40, 20 e 10 min', () {
      final result = planner.planFromItems([
        item('a', 15),
        item('b', 40),
        item('c', 20),
        item('d', 10),
      ]);
      expect(focusOf(result.segments), [15, 40, 30]);
      expect(breaksOf(result.segments), [5, 8, 0]);
      expect(result.totalMin, 98);
      expect(result.marginMin, 22);
      expect(result.leftover, isEmpty);
    });

    test('quatro itens de 25 min ocupam 115 min', () {
      final result = planner.planFromItems([
        item('a', 25),
        item('b', 25),
        item('c', 25),
        item('d', 25),
      ]);
      expect(result.segments.length, 4);
      expect(result.totalMin, 115);
      expect(result.leftover, isEmpty);
    });

    test('item que não cabe nas 2h vai para a sobra', () {
      final result = planner.planFromItems([
        item('a', 60),
        item('b', 40),
        item('c', 30),
      ]);
      expect(focusOf(result.segments), [60, 40]);
      expect(result.leftover.map((i) => i.id), ['c']);
      expect(result.marginMin, 8);
    });

    test('dois vídeos de 60 min: o segundo fica para o próximo bloco', () {
      final result = planner.planFromItems([item('a', 60), item('b', 60)]);
      expect(result.segments.length, 1);
      expect(result.leftover.map((i) => i.id), ['b']);
      expect(result.marginMin, 60);
    });

    test('rejeita fila vazia', () {
      expect(() => planner.planFromItems([]), throwsArgumentError);
    });

    test('o resultado sempre forma um BlockSession válido', () {
      final result = planner.planFromItems([
        item('a', 15),
        item('b', 40),
        item('c', 70),
      ]);
      final block = BlockSession(
        id: 'b1',
        activityId: 'a1',
        segments: result.segments,
      );
      expect(block.marginMin, result.marginMin);
    });
  });
}
