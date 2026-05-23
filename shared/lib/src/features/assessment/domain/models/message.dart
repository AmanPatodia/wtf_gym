import '../enums/app_enums.dart';

class Message {
  const Message({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.body,
    required this.createdAt,
    required this.status,
  });

  factory Message.fromJson(Map<String, Object?> json) => Message(
    id: json['id'] as String,
    senderId: json['senderId'] as String,
    receiverId: json['receiverId'] as String,
    body: json['body'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    status: MessageStatus.values.byName(json['status'] as String),
  );

  final String id;
  final String senderId;
  final String receiverId;
  final String body;
  final DateTime createdAt;
  final MessageStatus status;

  Message copyWith({MessageStatus? status}) => Message(
    id: id,
    senderId: senderId,
    receiverId: receiverId,
    body: body,
    createdAt: createdAt,
    status: status ?? this.status,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'senderId': senderId,
    'receiverId': receiverId,
    'body': body,
    'createdAt': createdAt.toIso8601String(),
    'status': status.name,
  };
}
