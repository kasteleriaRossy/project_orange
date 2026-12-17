import 'segment.dart';
import 'study_mode.dart';
import 'validation.dart';

enum BlockStatus { planned, running, completed, cancelled }

/// Um bloco de estudo de 2h (RN01) com o modo do dia (RN11).
/// No modo com aula, os focos só são montados depois que a aula termina,
/// então o bloco pode ter [segments] vazio até lá.
class BlockSession {
  BlockSession({
    required this.id,
    required this.activityId,
    required List<Segment> segments,
    this.mode = StudyMode.practiceOnly,
    this.lessonMin = 0,
    this.startedAt,
    this.endedAt,
    this.status = BlockStatus.planned,
    this.extensionsUsed = 0,
  }) : segments = List<Segment>.unmodifiable(segments) {
    ensure(id.isNotEmpty, 'id não pode ser vazio');
    ensure(activityId.isNotEmpty, 'activityId não pode ser vazio');
    ensure(
      mode == StudyMode.withLesson || this.segments.isNotEmpty,
      'o bloco precisa de ao menos um segmento',
    );
    ensure(lessonMin >= 0, 'lessonMin não pode ser negativo');
    ensure(
      lessonMin + segmentsTotalMin <= blockMinutes,
      'a aula ($lessonMin min) e os segmentos ($segmentsTotalMin min) '
          'passam de $blockMinutes min',
    );
    ensure(extensionsUsed >= 0, 'extensionsUsed não pode ser negativo');
  }

  static const int blockMinutes = 120;

  final String id;
  final String activityId;
  final StudyMode mode;

  /// Minutos de aula (0 no modo só prática ou antes de a aula terminar).
  final int lessonMin;
  final List<Segment> segments;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final BlockStatus status;
  final int extensionsUsed;

  /// Soma de focos e pausas planejados.
  int get segmentsTotalMin => segments.fold(0, (sum, s) => sum + s.totalMin);

  /// Soma só dos focos planejados.
  int get focusTotalMin => segments.fold(0, (sum, s) => sum + s.focusMin);

  /// Minutos que sobram das 2h depois da aula e dos focos (a margem).
  int get marginMin => blockMinutes - lessonMin - segmentsTotalMin;

  BlockSession copyWith({
    List<Segment>? segments,
    StudyMode? mode,
    int? lessonMin,
    DateTime? startedAt,
    DateTime? endedAt,
    BlockStatus? status,
    int? extensionsUsed,
  }) {
    return BlockSession(
      id: id,
      activityId: activityId,
      segments: segments ?? this.segments,
      mode: mode ?? this.mode,
      lessonMin: lessonMin ?? this.lessonMin,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      status: status ?? this.status,
      extensionsUsed: extensionsUsed ?? this.extensionsUsed,
    );
  }
}