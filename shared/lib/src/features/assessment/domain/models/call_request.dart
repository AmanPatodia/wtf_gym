import '../enums/app_enums.dart';
import 'room_meta.dart';

class CallRequest {
  const CallRequest({
    required this.id,
    required this.memberId,
    required this.trainerId,
    required this.scheduledAt,
    required this.note,
    required this.status,
    this.room,
  });

  factory CallRequest.fromJson(Map<String, Object?> json) => CallRequest(
    id: json['id'] as String,
    memberId: json['memberId'] as String,
    trainerId: json['trainerId'] as String,
    scheduledAt: DateTime.parse(json['scheduledAt'] as String),
    note: json['note'] as String,
    status: CallRequestStatus.values.byName(json['status'] as String),
    room: json['room'] == null
        ? null
        : RoomMeta.fromJson((json['room'] as Map).cast<String, Object?>()),
  );

  final String id;
  final String memberId;
  final String trainerId;
  final DateTime scheduledAt;
  final String note;
  final CallRequestStatus status;
  final RoomMeta? room;

  CallRequest copyWith({CallRequestStatus? status, RoomMeta? room}) =>
      CallRequest(
        id: id,
        memberId: memberId,
        trainerId: trainerId,
        scheduledAt: scheduledAt,
        note: note,
        status: status ?? this.status,
        room: room ?? this.room,
      );

  Map<String, Object?> toJson() => {
    'id': id,
    'memberId': memberId,
    'trainerId': trainerId,
    'scheduledAt': scheduledAt.toIso8601String(),
    'note': note,
    'status': status.name,
    'room': room?.toJson(),
  };
}
