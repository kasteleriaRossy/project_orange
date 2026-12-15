import 'segment.dart';
import 'validation.dart';

enum BlockStatus { planned, running, completed, cancelled }

/// Um bloco de estudo de 2h (RN01) dividido em segmentos.
class BlockSession {
  BlockSession({
    required this.id,
    required this.activityId,
    required List<Segment> segments,
    this.startedAt,
    this.endedAt,
    this.status = BlockStatus.planned,
    this.extensionsUsed = 0,
  }) : segments = List<Segment>.unmodifiable(segments) {
    ensure(id.isNotEmpty, 'id não pode ser vazio');
    ensure(activityId.isNotEmpty, 'activityId não pode ser vazio');
    ensure(this.segments.isNotEmpty, 'o bloco precisa de ao menos um segmento');
    ensure(
      segmentsTotalMin <= blockMinutes,
      'a soma dos segmentos ($segmentsTotalMin min) passa de $blockMinutes min',
    );
    ensure(extensionsUsed >= 0, 'extensionsUsed não pode ser negativo');
  }

  static const int blockMinutes = 120;

  final String id;
  final String activityId;
  final List<Segment> segments;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final BlockStatus status;
  final int extensionsUsed;

  /// Soma de focos e pausas planejados.
  int get segmentsTotalMin => segments.fold(0, (sum, s) => sum + s.totalMin);

  /// Soma só dos focos planejados.
  int get focusTotalMin => segments.fold(0, (sum, s) => sum + s.focusMin);

  /// Minutos que sobram das 2h (a margem da RN02).
  int get marginMin => blockMinutes - segmentsTotalMin;

  BlockSession copyWith({
    List<Segment>? segments,
    DateTime? startedAt,
    DateTime? endedAt,
    BlockStatus? status,
    int? extensionsUsed,
  }) {
    return BlockSession(
      id: id,
      activityId: activityId,
      segments: segments ?? this.segments,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      status: status ?? this.status,
      extensionsUsed: extensionsUsed ?? this.extensionsUsed,
    );
  }
}
