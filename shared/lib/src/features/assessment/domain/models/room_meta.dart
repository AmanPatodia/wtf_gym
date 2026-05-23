class RoomMeta {
  const RoomMeta({
    required this.roomId,
    required this.roomName,
    required this.memberRole,
    required this.trainerRole,
    required this.tokenUrl,
  });

  factory RoomMeta.fromJson(Map<String, Object?> json) => RoomMeta(
    roomId: json['roomId'] as String,
    roomName: json['roomName'] as String,
    memberRole: json['memberRole'] as String,
    trainerRole: json['trainerRole'] as String,
    tokenUrl: json['tokenUrl'] as String,
  );

  final String roomId;
  final String roomName;
  final String memberRole;
  final String trainerRole;
  final String tokenUrl;

  Map<String, Object?> toJson() => {
    'roomId': roomId,
    'roomName': roomName,
    'memberRole': memberRole,
    'trainerRole': trainerRole,
    'tokenUrl': tokenUrl,
  };
}
