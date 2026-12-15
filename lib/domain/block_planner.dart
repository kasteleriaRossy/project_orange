import 'dart:math';

import 'block_session.dart';
import 'segment.dart';
import 'settings.dart';
import 'study_item.dart';
import 'validation.dart';

/// Resultado do planejamento a partir de uma fila de itens (RN04).
class PlanResult {
  PlanResult({
    required List<Segment> segments,
    List<StudyItem> leftover = const [],
  })  : segments = List<Segment>.unmodifiable(segments),
        leftover = List<StudyItem>.unmodifiable(leftover);

  /// Segmentos que cabem nas 2h.
  final List<Segment> segments;

  /// Itens que não couberam e ficam para o próximo bloco.
  final List<StudyItem> leftover;

  int get totalMin => BlockPlanner.totalMin(segments);

  /// Minutos que sobram das 2h.
  int get marginMin => BlockSession.blockMinutes - totalMin;
}

/// Monta a divisão de um bloco de 2h em focos e pausas.
class BlockPlanner {
  BlockPlanner({Settings? settings}) : settings = settings ?? Settings();

  /// Quantidade de pomodoros da divisão padrão (RN02).
  static const int pomodorosPerBlock = 4;

  final Settings settings;

  /// Soma de focos e pausas de uma divisão.
  static int totalMin(List<Segment> segments) =>
      segments.fold(0, (sum, s) => sum + s.totalMin);

  /// Pausa proporcional ao foco: 1/5, arredondado, com mínimo configurado.
  int breakFor(int focusMin) {
    final proportional = (focusMin + 2) ~/ 5;
    return proportional < settings.defaultBreakMin
        ? settings.defaultBreakMin
        : proportional;
  }

  /// Divisão padrão (RN02): 4 focos de 25 min com pausas de 5 min.
  List<Segment> planDefault() {
    final segments = <Segment>[];
    var used = 0;
    for (var i = 0; i < pomodorosPerBlock; i++) {
      final cost =
          settings.defaultFocusMin + (i == 0 ? 0 : settings.defaultBreakMin);
      if (used + cost > BlockSession.blockMinutes) break;
      used += cost;
      segments.add(
        Segment(
          focusMin: settings.defaultFocusMin,
          breakMin: settings.defaultBreakMin,
        ),
      );
    }
    return _closeLast(segments);
  }

  /// Divisão personalizada (RN03): o usuário informa a duração de cada foco.
  /// Lança [ArgumentError] se algum foco passa do máximo ou se a soma passa
  /// de 120 min.
  List<Segment> planCustom(List<int> focusMinutes) {
    ensure(focusMinutes.isNotEmpty, 'informe ao menos um foco');
    final segments = _closeLast([
      for (final f in focusMinutes)
        Segment(focusMin: f, breakMin: breakFor(f)),
    ]);
    ensure(
      validate(segments),
      'divisão inválida: cada foco deve ter até ${settings.maxFocusMin} min '
          'e a soma deve caber em ${BlockSession.blockMinutes} min',
    );
    return segments;
  }

  /// Vale como divisão de um bloco? Foco máximo respeitado e cabe nas 2h.
  bool validate(List<Segment> segments) {
    if (segments.isEmpty) return false;
    if (segments.any((s) => s.focusMin > settings.maxFocusMin)) return false;
    return totalMin(segments) <= BlockSession.blockMinutes;
  }

  /// Encaixa uma fila de itens nos focos (RN04).
  PlanResult planFromItems(List<StudyItem> items) {
    ensure(items.isNotEmpty, 'a fila de itens não pode ser vazia');
    final chunks = _buildChunks(items);

    final segments = <Segment>[];
    var used = 0;
    var fitted = 0;
    for (final chunk in chunks) {
      final previousBreak = segments.isEmpty ? 0 : segments.last.breakMin;
      final cost = chunk.focusMin + previousBreak;
      if (used + cost > BlockSession.blockMinutes) break;
      used += cost;
      segments.add(
        Segment(
          focusMin: chunk.focusMin,
          breakMin: breakFor(chunk.focusMin),
          items: chunk.items,
        ),
      );
      fitted++;
    }

    final leftover = [for (final c in chunks.skip(fitted)) ...c.items];
    return PlanResult(segments: _closeLast(segments), leftover: leftover);
  }

  /// Transforma a fila em focos: itens longos são divididos, itens médios
  /// viram um foco só e itens curtos são agrupados.
  List<_Chunk> _buildChunks(List<StudyItem> items) {
    final chunks = <_Chunk>[];
    var open = <StudyItem>[];
    var openMin = 0;
    final groupMax = min(settings.defaultFocusMin + 10, settings.maxFocusMin);

    void flush() {
      if (open.isEmpty) return;
      chunks.add(_Chunk(openMin, open));
      open = <StudyItem>[];
      openMin = 0;
    }

    for (final item in items) {
      final d = item.durationMin;
      if (d > settings.maxFocusMin) {
        flush();
        chunks.addAll(_splitLong(item));
      } else if (d >= settings.defaultFocusMin) {
        flush();
        chunks.add(_Chunk(d, [item]));
      } else {
        if (open.isNotEmpty && openMin + d > groupMax) flush();
        open.add(item);
        openMin += d;
        if (openMin >= settings.defaultFocusMin) flush();
      }
    }
    flush();
    return chunks;
  }

  /// Divide um item acima do foco máximo em partes de tamanho parecido.
  List<_Chunk> _splitLong(StudyItem item) {
    final parts = (item.durationMin + settings.maxFocusMin - 1) ~/
        settings.maxFocusMin;
    final base = item.durationMin ~/ parts;
    final extra = item.durationMin % parts;

    final chunks = <_Chunk>[];
    for (var i = 0; i < parts; i++) {
      final minutes = base + (i < extra ? 1 : 0);
      chunks.add(
        _Chunk(minutes, [
          StudyItem(
            id: '${item.id}#${i + 1}',
            title: '${item.title} (parte ${i + 1}/$parts)',
            durationMin: minutes,
          ),
        ]),
      );
    }
    return chunks;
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

class _Chunk {
  _Chunk(this.focusMin, this.items);

  final int focusMin;
  final List<StudyItem> items;
}
