class SessionLog {
  const SessionLog({
    required this.id,
    required this.memberId,
    required this.trainerId,
    required this.startedAt,
    required this.endedAt,
    required this.rating,
    required this.notes,
  });

  factory SessionLog.fromJson(Map<String, Object?> json) => SessionLog(
    id: json['id'] as String,
    memberId: json['memberId'] as String,
    trainerId: json['trainerId'] as String,
    startedAt: DateTime.parse(json['startedAt'] as String),
    endedAt: DateTime.parse(json['endedAt'] as String),
    rating: json['rating'] as int,
    notes: json['notes'] as String,
  );

  final String id;
  final String memberId;
  final String trainerId;
  final DateTime startedAt;
  final DateTime endedAt;
  final int rating;
  final String notes;

  int get durationMinutes => endedAt.difference(startedAt).inMinutes;

  SessionLog copyWith({int? rating, String? notes}) => SessionLog(
    id: id,
    memberId: memberId,
    trainerId: trainerId,
    startedAt: startedAt,
    endedAt: endedAt,
    rating: rating ?? this.rating,
    notes: notes ?? this.notes,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'memberId': memberId,
    'trainerId': trainerId,
    'startedAt': startedAt.toIso8601String(),
    'endedAt': endedAt.toIso8601String(),
    'rating': rating,
    'notes': notes,
  };
}
