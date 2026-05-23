import '../../domain/domain.dart';
import '../../utils/json_utils.dart';

class AssessmentState {
  const AssessmentState({
    required this.users,
    required this.messages,
    required this.requests,
    required this.sessions,
    required this.logs,
    required this.typingUserId,
    required this.activeCallRequestId,
    required this.isMuted,
    required this.isVideoOn,
    required this.isReconnecting,
    required this.sessionFilter,
    required this.isMemberInCall,
    required this.isTrainerInCall,
    required this.callStartedAt,
  });

  factory AssessmentState.seed() {
    final now = DateTime.now();
    return AssessmentState(
      users: const [
        AppUser(
          id: 'dk',
          name: 'DK',
          role: UserRole.member,
          avatar: 'D',
          goal: 'Build strength, consistency, and calmer habits.',
        ),
        AppUser(
          id: 'aarav',
          name: 'Aarav',
          role: UserRole.trainer,
          avatar: 'A',
          goal: 'Strength coach and accountability partner.',
        ),
      ],
      messages: [
        Message(
          id: 'm-seed-1',
          senderId: 'aarav',
          receiverId: 'dk',
          body: 'Welcome DK. Send me your preferred training window.',
          createdAt: now.subtract(const Duration(minutes: 12)),
          status: MessageStatus.read,
        ),
      ],
      requests: const [],
      sessions: const [],
      logs: const ['[AUTH] Seeded DK and Aarav mock profiles.'],
      typingUserId: null,
      activeCallRequestId: null,
      isMuted: false,
      isVideoOn: true,
      isReconnecting: false,
      sessionFilter: SessionFilter.all,
      isMemberInCall: false,
      isTrainerInCall: false,
      callStartedAt: null,
    );
  }

  factory AssessmentState.fromJson(Map<String, Object?> json) =>
      AssessmentState(
        users: decodeList(json['users'], AppUser.fromJson),
        messages: decodeList(json['messages'], Message.fromJson),
        requests: decodeList(json['requests'], CallRequest.fromJson),
        sessions: decodeList(json['sessions'], SessionLog.fromJson),
        logs: (json['logs'] as List? ?? const []).cast<String>(),
        typingUserId: json['typingUserId'] as String?,
        activeCallRequestId: json['activeCallRequestId'] as String?,
        isMuted: json['isMuted'] as bool? ?? false,
        isVideoOn: json['isVideoOn'] as bool? ?? true,
        isReconnecting: json['isReconnecting'] as bool? ?? false,
        sessionFilter: SessionFilter.values.byName(
          json['sessionFilter'] as String? ?? SessionFilter.all.name,
        ),
        isMemberInCall: json['isMemberInCall'] as bool? ?? false,
        isTrainerInCall: json['isTrainerInCall'] as bool? ?? false,
        callStartedAt: json['callStartedAt'] != null
            ? DateTime.parse(json['callStartedAt'] as String)
            : null,
      );

  final List<AppUser> users;
  final List<Message> messages;
  final List<CallRequest> requests;
  final List<SessionLog> sessions;
  final List<String> logs;
  final String? typingUserId;
  final String? activeCallRequestId;
  final bool isMuted;
  final bool isVideoOn;
  final bool isReconnecting;
  final SessionFilter sessionFilter;
  final bool isMemberInCall;
  final bool isTrainerInCall;
  final DateTime? callStartedAt;

  AppUser get member =>
      users.firstWhere((user) => user.role == UserRole.member);
  AppUser get trainer =>
      users.firstWhere((user) => user.role == UserRole.trainer);

  AssessmentState copyWith({
    List<Message>? messages,
    List<CallRequest>? requests,
    List<SessionLog>? sessions,
    List<String>? logs,
    String? typingUserId,
    bool clearTyping = false,
    String? activeCallRequestId,
    bool clearActiveCall = false,
    bool? isMuted,
    bool? isVideoOn,
    bool? isReconnecting,
    SessionFilter? sessionFilter,
    bool? isMemberInCall,
    bool? isTrainerInCall,
    DateTime? callStartedAt,
    bool clearCallStartedAt = false,
  }) => AssessmentState(
    users: users,
    messages: messages ?? this.messages,
    requests: requests ?? this.requests,
    sessions: sessions ?? this.sessions,
    logs: logs ?? this.logs,
    typingUserId: clearTyping ? null : typingUserId ?? this.typingUserId,
    activeCallRequestId: clearActiveCall
        ? null
        : activeCallRequestId ?? this.activeCallRequestId,
    isMuted: isMuted ?? this.isMuted,
    isVideoOn: isVideoOn ?? this.isVideoOn,
    isReconnecting: isReconnecting ?? this.isReconnecting,
    sessionFilter: sessionFilter ?? this.sessionFilter,
    isMemberInCall: isMemberInCall ?? this.isMemberInCall,
    isTrainerInCall: isTrainerInCall ?? this.isTrainerInCall,
    callStartedAt: clearCallStartedAt ? null : callStartedAt ?? this.callStartedAt,
  );

  Map<String, Object?> toJson() => {
    'users': users.map((user) => user.toJson()).toList(),
    'messages': messages.map((message) => message.toJson()).toList(),
    'requests': requests.map((request) => request.toJson()).toList(),
    'sessions': sessions.map((session) => session.toJson()).toList(),
    'logs': logs,
    'typingUserId': typingUserId,
    'activeCallRequestId': activeCallRequestId,
    'isMuted': isMuted,
    'isVideoOn': isVideoOn,
    'isReconnecting': isReconnecting,
    'sessionFilter': sessionFilter.name,
    'isMemberInCall': isMemberInCall,
    'isTrainerInCall': isTrainerInCall,
    'callStartedAt': callStartedAt?.toIso8601String(),
  };
}
