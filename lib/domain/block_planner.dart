import 'block_session.dart';
import 'segment.dart';
import 'settings.dart';

/// Monta os focos e pausas de um bloco (RN02 e RN04).
class BlockPlanner {
  BlockPlanner({Settings? settings}) : settings = settings ?? Settings();

  /// Quantidade máxima de focos por bloco (RN02).
  static const int maxFocusesPerBlock = 4;

  final Settings settings;

  /// Soma de focos e pausas de uma divisão.
  static int totalMin(List<Segment> segments) =>
      segments.fold(0, (sum, s) => sum + s.totalMin);

  /// Divisão do bloco inteiro, sem aula (RN02).
  List<Segment> planDefault() => planFor(BlockSession.blockMinutes);

  /// Focos que cabem em [remainingMin] minutos (RN04): focos de 25 min com
  /// pausas de 5 min, até 4 focos. Se o que sobra para o próximo foco tem de
  /// 15 a 24 min, o foco é encurtado e vira o último. Com menos de 15 min não
  /// se cria foco. O último foco não tem pausa.
  List<Segment> planFor(int remainingMin) {
    final segments = <Segment>[];
    var used = 0;

    for (var i = 0; i < maxFocusesPerBlock; i++) {
      final breakBefore = i == 0 ? 0 : settings.defaultBreakMin;
      final available = remainingMin - used - breakBefore;
      if (available < settings.minFocusMin) break;

      final focus = available >= settings.defaultFocusMin
          ? settings.defaultFocusMin
          : available;
      segments.add(
        Segment(focusMin: focus, breakMin: settings.defaultBreakMin),
      );
      used += breakBefore + focus;

      if (focus < settings.defaultFocusMin) break;
    }

    return _closeLast(segments);
  }

  /// Zera a pausa do último segmento (depois dele vem a pausa longa opcional).
  List<Segment> _closeLast(List<Segment> segments) {
    if (segments.isEmpty) return segments;
    return [
      ...segments.sublist(0, segments.length - 1),
      segments.last.copyWith(breakMin: 0),
    ];
  }
}