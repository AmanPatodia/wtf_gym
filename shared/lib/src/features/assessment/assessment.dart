import 'dart:async';
import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppFlavor { guru, trainer }

enum UserRole { member, trainer }

enum MessageStatus { sent, read, system }

enum CallRequestStatus { pending, approved, declined }

enum SessionFilter { all, last7Days, thisMonth }

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.role,
    required this.avatar,
    this.goal = '',
  });

  factory AppUser.fromJson(Map<String, Object?> json) => AppUser(
    id: json['id'] as String,
    name: json['name'] as String,
    role: UserRole.values.byName(json['role'] as String),
    avatar: json['avatar'] as String,
    goal: json['goal'] as String? ?? '',
  );

  final String id;
  final String name;
  final UserRole role;
  final String avatar;
  final String goal;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'role': role.name,
    'avatar': avatar,
    'goal': goal,
  };
}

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

class SchedulerValidator {
  static String? validate({
    required DateTime scheduledAt,
    required String note,
    required List<CallRequest> existingRequests,
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    if (scheduledAt.isBefore(current)) {
      return 'Choose a future time.';
    }
    if (note.length > 140) {
      return 'Note must be 140 characters or less.';
    }
    final hasConflict = existingRequests.any((request) {
      if (request.status == CallRequestStatus.declined) {
        return false;
      }
      return request.scheduledAt.difference(scheduledAt).inMinutes.abs() < 30;
    });
    if (hasConflict) {
      return 'That slot conflicts with another call.';
    }
    return null;
  }
}

abstract class AuthService {
  AppUser currentUser(AppFlavor flavor);
}

abstract class ChatService {
  Future<void> sendMessage(String senderId, String receiverId, String body);
}

abstract class CallService {
  Future<void> createRequest(DateTime scheduledAt, String note);
  Future<void> decideRequest(String requestId, bool approve);
  Future<void> joinRoom(String requestId);
  Future<void> endCall(String requestId);
}

abstract class LogService {
  Future<void> updateSession(String id, int rating, String notes);
}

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
    );
  }

  factory AssessmentState.fromJson(Map<String, Object?> json) =>
      AssessmentState(
        users: _decodeList(json['users'], AppUser.fromJson),
        messages: _decodeList(json['messages'], Message.fromJson),
        requests: _decodeList(json['requests'], CallRequest.fromJson),
        sessions: _decodeList(json['sessions'], SessionLog.fromJson),
        logs: (json['logs'] as List? ?? const []).cast<String>(),
        typingUserId: json['typingUserId'] as String?,
        activeCallRequestId: json['activeCallRequestId'] as String?,
        isMuted: json['isMuted'] as bool? ?? false,
        isVideoOn: json['isVideoOn'] as bool? ?? true,
        isReconnecting: json['isReconnecting'] as bool? ?? false,
        sessionFilter: SessionFilter.values.byName(
          json['sessionFilter'] as String? ?? SessionFilter.all.name,
        ),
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
  };
}

List<T> _decodeList<T>(
  Object? value,
  T Function(Map<String, Object?> json) fromJson,
) => (value as List? ?? const [])
    .map((item) => fromJson((item as Map).cast<String, Object?>()))
    .toList();

class LocalAssessmentRepository {
  LocalAssessmentRepository(this._prefs);

  static const _key = 'wtf_flutter_test_state_v1';
  final SharedPreferences _prefs;
  final _events = StreamController<AssessmentState>.broadcast();

  Stream<AssessmentState> get events => _events.stream;

  AssessmentState load() {
    final raw = _prefs.getString(_key);
    if (raw == null) {
      return AssessmentState.seed();
    }
    return AssessmentState.fromJson(jsonDecode(raw) as Map<String, Object?>);
  }

  Future<void> save(AssessmentState state) async {
    await _prefs.setString(_key, jsonEncode(state.toJson()));
    _events.add(state);
  }
}

final getIt = GetIt.instance;

class AssessmentServiceLocator {
  const AssessmentServiceLocator._();

  static Future<void> configure() async {
    if (!getIt.isRegistered<SharedPreferences>()) {
      final preferences = await SharedPreferences.getInstance();
      getIt.registerSingleton<SharedPreferences>(preferences);
    }
    if (!getIt.isRegistered<LocalAssessmentRepository>()) {
      getIt.registerLazySingleton<LocalAssessmentRepository>(
        () => LocalAssessmentRepository(getIt<SharedPreferences>()),
      );
    }
    if (!getIt.isRegistered<AssessmentViewModel>()) {
      getIt.registerFactory<AssessmentViewModel>(
        () => AssessmentViewModel(getIt<LocalAssessmentRepository>()),
      );
    }
  }
}

sealed class AssessmentEvent {
  const AssessmentEvent();
}

class AssessmentExternalStateArrived extends AssessmentEvent {
  const AssessmentExternalStateArrived(this.nextState);
  final AssessmentState nextState;
}

class MessagesMarkedRead extends AssessmentEvent {
  const MessagesMarkedRead(this.flavor);
  final AppFlavor flavor;
}

class MessageSent extends AssessmentEvent {
  const MessageSent({
    required this.senderId,
    required this.receiverId,
    required this.body,
  });
  final String senderId;
  final String receiverId;
  final String body;
}

class TypingCleared extends AssessmentEvent {
  const TypingCleared();
}

class CallRequested extends AssessmentEvent {
  const CallRequested({required this.scheduledAt, required this.note});
  final DateTime scheduledAt;
  final String note;
}

class RequestDecided extends AssessmentEvent {
  const RequestDecided({required this.requestId, required this.approve});
  final String requestId;
  final bool approve;
}

class RoomJoined extends AssessmentEvent {
  const RoomJoined(this.requestId);
  final String requestId;
}

class MuteToggled extends AssessmentEvent {
  const MuteToggled();
}

class VideoToggled extends AssessmentEvent {
  const VideoToggled();
}

class CameraFlipped extends AssessmentEvent {
  const CameraFlipped();
}

class ReconnectStarted extends AssessmentEvent {
  const ReconnectStarted();
}

class ReconnectCompleted extends AssessmentEvent {
  const ReconnectCompleted();
}

class CallEnded extends AssessmentEvent {
  const CallEnded(this.requestId);
  final String requestId;
}

class SessionUpdated extends AssessmentEvent {
  const SessionUpdated({
    required this.id,
    required this.rating,
    required this.notes,
  });
  final String id;
  final int rating;
  final String notes;
}

class SessionFilterChanged extends AssessmentEvent {
  const SessionFilterChanged(this.filter);
  final SessionFilter filter;
}

class AssessmentViewModel extends Bloc<AssessmentEvent, AssessmentState>
    implements AuthService, ChatService, CallService, LogService {
  AssessmentViewModel(this._repository) : super(_repository.load()) {
    on<AssessmentExternalStateArrived>((event, emit) => emit(event.nextState));
    on<MessagesMarkedRead>(_onMessagesMarkedRead);
    on<MessageSent>(_onMessageSent);
    on<TypingCleared>(_onTypingCleared);
    on<CallRequested>(_onCallRequested);
    on<RequestDecided>(_onRequestDecided);
    on<RoomJoined>(_onRoomJoined);
    on<MuteToggled>(_onMuteToggled);
    on<VideoToggled>(_onVideoToggled);
    on<CameraFlipped>(_onCameraFlipped);
    on<ReconnectStarted>(_onReconnectStarted);
    on<ReconnectCompleted>(_onReconnectCompleted);
    on<CallEnded>(_onCallEnded);
    on<SessionUpdated>(_onSessionUpdated);
    on<SessionFilterChanged>(_onSessionFilterChanged);
    _subscription = _repository.events.listen((state) {
      add(AssessmentExternalStateArrived(state));
    });
  }

  final LocalAssessmentRepository _repository;
  late final StreamSubscription<AssessmentState> _subscription;

  @override
  AppUser currentUser(AppFlavor flavor) =>
      flavor == AppFlavor.guru ? state.member : state.trainer;

  AppUser otherUser(AppFlavor flavor) =>
      flavor == AppFlavor.guru ? state.trainer : state.member;

  List<Message> get chatMessages =>
      [...state.messages]
        ..sort((left, right) => left.createdAt.compareTo(right.createdAt));

  List<Message> unreadFor(AppFlavor flavor) {
    final user = currentUser(flavor);
    return state.messages
        .where(
          (message) =>
              message.receiverId == user.id &&
              message.status == MessageStatus.sent,
        )
        .toList();
  }

  List<CallRequest> get sortedRequests =>
      [...state.requests]
        ..sort((left, right) => right.scheduledAt.compareTo(left.scheduledAt));

  List<CallRequest> get upcomingCalls =>
      state.requests
          .where((request) => request.status == CallRequestStatus.approved)
          .toList()
        ..sort((left, right) => left.scheduledAt.compareTo(right.scheduledAt));

  List<SessionLog> get filteredSessions {
    final now = DateTime.now();
    final sessions = state.sessions.where((session) {
      return switch (state.sessionFilter) {
        SessionFilter.all => true,
        SessionFilter.last7Days => session.startedAt.isAfter(
          now.subtract(const Duration(days: 7)),
        ),
        SessionFilter.thisMonth =>
          session.startedAt.year == now.year &&
              session.startedAt.month == now.month,
      };
    }).toList();
    return sessions
      ..sort((left, right) => right.startedAt.compareTo(left.startedAt));
  }

  Future<void> markRead(AppFlavor flavor) async {
    add(MessagesMarkedRead(flavor));
  }

  Future<void> _onMessagesMarkedRead(
    MessagesMarkedRead event,
    Emitter<AssessmentState> emit,
  ) async {
    final user = currentUser(event.flavor);
    final messages = state.messages.map((message) {
      if (message.receiverId == user.id &&
          message.status == MessageStatus.sent) {
        return message.copyWith(status: MessageStatus.read);
      }
      return message;
    }).toList();
    await _commit(
      state.copyWith(messages: messages),
      '[CHAT] Marked messages read.',
      emit,
    );
  }

  @override
  Future<void> sendMessage(
    String senderId,
    String receiverId,
    String body,
  ) async {
    add(MessageSent(senderId: senderId, receiverId: receiverId, body: body));
  }

  Future<void> _onMessageSent(
    MessageSent event,
    Emitter<AssessmentState> emit,
  ) async {
    final trimmed = event.body.trim();
    if (trimmed.isEmpty) {
      return;
    }
    final message = Message(
      id: 'm-${DateTime.now().microsecondsSinceEpoch}',
      senderId: event.senderId,
      receiverId: event.receiverId,
      body: trimmed,
      createdAt: DateTime.now(),
      status: MessageStatus.sent,
    );
    await _commit(
      state.copyWith(messages: [...state.messages, message]),
      '[CHAT] ${event.senderId} sent message to ${event.receiverId}.',
      emit,
    );
    emit(state.copyWith(typingUserId: event.receiverId));
    unawaited(
      Future<void>.delayed(const Duration(milliseconds: 900), () {
        if (!isClosed) {
          add(const TypingCleared());
        }
      }),
    );
  }

  Future<void> _onTypingCleared(
    TypingCleared event,
    Emitter<AssessmentState> emit,
  ) async {
    await _commit(
      state.copyWith(clearTyping: true),
      '[CHAT] Typing cleared.',
      emit,
    );
  }

  @override
  Future<void> createRequest(DateTime scheduledAt, String note) async {
    add(CallRequested(scheduledAt: scheduledAt, note: note));
  }

  Future<void> _onCallRequested(
    CallRequested event,
    Emitter<AssessmentState> emit,
  ) async {
    final error = SchedulerValidator.validate(
      scheduledAt: event.scheduledAt,
      note: event.note,
      existingRequests: state.requests,
    );
    if (error != null) {
      return;
    }
    final request = CallRequest(
      id: 'r-${DateTime.now().microsecondsSinceEpoch}',
      memberId: state.member.id,
      trainerId: state.trainer.id,
      scheduledAt: event.scheduledAt,
      note: event.note,
      status: CallRequestStatus.pending,
    );
    final system = _systemMessage(
      'Call requested for ${formatDateTime(event.scheduledAt)}.',
    );
    await _commit(
      state.copyWith(
        requests: [...state.requests, request],
        messages: [...state.messages, system],
      ),
      '[SCHEDULE] Created call request.',
      emit,
    );
  }

  @override
  Future<void> decideRequest(String requestId, bool approve) async {
    add(RequestDecided(requestId: requestId, approve: approve));
  }

  Future<void> _onRequestDecided(
    RequestDecided event,
    Emitter<AssessmentState> emit,
  ) async {
    final room = event.approve
        ? RoomMeta(
            roomId: 'room-${event.requestId}',
            roomName: 'DK x Aarav Coaching',
            memberRole: 'member',
            trainerRole: 'trainer',
            tokenUrl: 'http://localhost:8080/token',
          )
        : null;
    final requests = state.requests.map((request) {
      if (request.id != event.requestId) {
        return request;
      }
      return request.copyWith(
        status: event.approve
            ? CallRequestStatus.approved
            : CallRequestStatus.declined,
        room: room,
      );
    }).toList();
    final system = _systemMessage(
      event.approve ? 'Aarav approved the call.' : 'Aarav declined the call.',
    );
    await _commit(
      state.copyWith(requests: requests, messages: [...state.messages, system]),
      event.approve
          ? '[SCHEDULE] Approved request.'
          : '[SCHEDULE] Declined request.',
      emit,
    );
  }

  @override
  Future<void> joinRoom(String requestId) async {
    add(RoomJoined(requestId));
  }

  Future<void> _onRoomJoined(
    RoomJoined event,
    Emitter<AssessmentState> emit,
  ) async {
    await _commit(
      state.copyWith(
        activeCallRequestId: event.requestId,
        isReconnecting: false,
      ),
      '[RTC] Joined local 100ms-ready room.',
      emit,
    );
  }

  Future<void> toggleMute() async {
    add(const MuteToggled());
  }

  Future<void> _onMuteToggled(
    MuteToggled event,
    Emitter<AssessmentState> emit,
  ) async {
    await _commit(
      state.copyWith(isMuted: !state.isMuted),
      '[RTC] Toggled mute.',
      emit,
    );
  }

  Future<void> toggleVideo() async {
    add(const VideoToggled());
  }

  Future<void> _onVideoToggled(
    VideoToggled event,
    Emitter<AssessmentState> emit,
  ) async {
    await _commit(
      state.copyWith(isVideoOn: !state.isVideoOn),
      '[RTC] Toggled video.',
      emit,
    );
  }

  Future<void> flipCamera() async {
    add(const CameraFlipped());
  }

  Future<void> _onCameraFlipped(
    CameraFlipped event,
    Emitter<AssessmentState> emit,
  ) async {
    await _commit(state, '[RTC] Flip camera requested.', emit);
  }

  Future<void> simulateReconnect() async {
    add(const ReconnectStarted());
  }

  Future<void> _onReconnectStarted(
    ReconnectStarted event,
    Emitter<AssessmentState> emit,
  ) async {
    await _commit(
      state.copyWith(isReconnecting: true),
      '[RTC] Reconnecting.',
      emit,
    );
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!isClosed) {
      add(const ReconnectCompleted());
    }
  }

  Future<void> _onReconnectCompleted(
    ReconnectCompleted event,
    Emitter<AssessmentState> emit,
  ) async {
    await _commit(
      state.copyWith(isReconnecting: false),
      '[RTC] Reconnected.',
      emit,
    );
  }

  @override
  Future<void> endCall(String requestId) async {
    add(CallEnded(requestId));
  }

  Future<void> _onCallEnded(
    CallEnded event,
    Emitter<AssessmentState> emit,
  ) async {
    final now = DateTime.now();
    final session = SessionLog(
      id: 's-${now.microsecondsSinceEpoch}',
      memberId: state.member.id,
      trainerId: state.trainer.id,
      startedAt: now.subtract(const Duration(minutes: 32)),
      endedAt: now,
      rating: 5,
      notes: 'Good session. Follow up with mobility work.',
    );
    await _commit(
      state.copyWith(
        clearActiveCall: true,
        sessions: [...state.sessions, session],
      ),
      '[RTC] Ended call and wrote session log.',
      emit,
    );
  }

  @override
  Future<void> updateSession(String id, int rating, String notes) async {
    add(SessionUpdated(id: id, rating: rating, notes: notes));
  }

  Future<void> _onSessionUpdated(
    SessionUpdated event,
    Emitter<AssessmentState> emit,
  ) async {
    final sessions = state.sessions
        .map(
          (session) => session.id == event.id
              ? session.copyWith(rating: event.rating, notes: event.notes)
              : session,
        )
        .toList();
    await _commit(
      state.copyWith(sessions: sessions),
      '[SCHEDULE] Updated session log.',
      emit,
    );
  }

  Future<void> setSessionFilter(SessionFilter filter) async {
    add(SessionFilterChanged(filter));
  }

  Future<void> _onSessionFilterChanged(
    SessionFilterChanged event,
    Emitter<AssessmentState> emit,
  ) async {
    await _commit(
      state.copyWith(sessionFilter: event.filter),
      '[SCHEDULE] Changed session filter.',
      emit,
    );
  }

  Future<void> _commit(
    AssessmentState nextState,
    String log,
    Emitter<AssessmentState> emit,
  ) async {
    final logs = [...nextState.logs, log];
    final next = nextState.copyWith(
      logs: logs.length > 20 ? logs.sublist(logs.length - 20) : logs,
    );
    emit(next);
    await _repository.save(next);
  }

  Message _systemMessage(String body) => Message(
    id: 'sys-${DateTime.now().microsecondsSinceEpoch}',
    senderId: 'system',
    receiverId: 'all',
    body: body,
    createdAt: DateTime.now(),
    status: MessageStatus.system,
  );

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}

class WtfAssessmentApp extends StatelessWidget {
  const WtfAssessmentApp({required this.flavor, super.key});

  final AppFlavor flavor;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: AssessmentServiceLocator.configure(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const MaterialApp(
            home: Scaffold(body: Center(child: CircularProgressIndicator())),
          );
        }
        return BlocProvider(
          create: (_) => getIt<AssessmentViewModel>(),
          child: _AssessmentMaterialApp(flavor: flavor),
        );
      },
    );
  }
}

class _AssessmentMaterialApp extends StatelessWidget {
  const _AssessmentMaterialApp({required this.flavor});

  final AppFlavor flavor;

  @override
  Widget build(BuildContext context) {
    final seed = flavor == AppFlavor.guru
        ? const Color(0xFF1769E0)
        : const Color(0xFFE50914);
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: flavor == AppFlavor.guru ? 'Guru App' : 'Trainer App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          primary: seed,
          secondary: const Color(0xFF16A34A),
          error: const Color(0xFFDC2626),
        ),
        useMaterial3: true,
        cardTheme: const CardThemeData(margin: EdgeInsets.zero),
      ),
      routerConfig: _routerFor(flavor),
    );
  }
}

GoRouter _routerFor(AppFlavor flavor) {
  final branches = _branchesFor(flavor);
  return GoRouter(
    initialLocation: branches.first.path,
    routes: [
      for (final branch in branches)
        GoRoute(
          path: branch.path,
          builder: (context, state) =>
              _HomeShell(flavor: flavor, branch: branch),
        ),
    ],
  );
}

class _HomeShell extends StatelessWidget {
  const _HomeShell({required this.flavor, required this.branch});

  final AppFlavor flavor;
  final _NavBranch branch;

  @override
  Widget build(BuildContext context) {
    final branches = _branchesFor(flavor);
    final selectedIndex = branches.indexWhere(
      (item) => item.path == branch.path,
    );
    return BlocBuilder<AssessmentViewModel, AssessmentState>(
      builder: (context, state) {
        final viewModel = context.read<AssessmentViewModel>();
        final user = viewModel.currentUser(flavor);
        final unread = viewModel.unreadFor(flavor).length;
        return Scaffold(
          appBar: AppBar(
            title: Text(
              '${user.name} ${flavor == AppFlavor.guru ? 'Member' : 'Trainer'}',
            ),
            actions: [
              if (unread > 0)
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Badge(
                    label: Text('$unread'),
                    child: const Icon(Icons.mark_chat_unread_outlined),
                  ),
                ),
            ],
          ),
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: branch.page,
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: selectedIndex,
            onDestinationSelected: (value) => context.go(branches[value].path),
            destinations: [
              for (final item in branches)
                NavigationDestination(
                  icon: Icon(_iconFor(item.label)),
                  label: item.label,
                ),
            ],
          ),
        );
      },
    );
  }
}

class _NavBranch {
  const _NavBranch({
    required this.path,
    required this.label,
    required this.page,
  });

  final String path;
  final String label;
  final Widget page;
}

List<_NavBranch> _branchesFor(AppFlavor flavor) {
  if (flavor == AppFlavor.guru) {
    return [
      _NavBranch(
        path: '/home',
        label: 'Home',
        page: OverviewPage(flavor: flavor),
      ),
      _NavBranch(
        path: '/chat',
        label: 'Chat',
        page: ChatPage(flavor: flavor),
      ),
      _NavBranch(
        path: '/schedule',
        label: 'Schedule',
        page: SchedulerPage(flavor: flavor),
      ),
      _NavBranch(
        path: '/calls',
        label: 'Calls',
        page: CallsPage(flavor: flavor),
      ),
      _NavBranch(
        path: '/sessions',
        label: 'Sessions',
        page: SessionsPage(flavor: flavor),
      ),
      const _NavBranch(path: '/dev', label: 'Dev', page: DevPanelPage()),
    ];
  }
  return [
    _NavBranch(
      path: '/home',
      label: 'Home',
      page: OverviewPage(flavor: flavor),
    ),
    _NavBranch(
      path: '/members',
      label: 'Members',
      page: MembersPage(flavor: flavor),
    ),
    _NavBranch(
      path: '/chat',
      label: 'Chat',
      page: ChatPage(flavor: flavor),
    ),
    _NavBranch(
      path: '/requests',
      label: 'Requests',
      page: RequestsPage(flavor: flavor),
    ),
    _NavBranch(
      path: '/sessions',
      label: 'Sessions',
      page: SessionsPage(flavor: flavor),
    ),
    const _NavBranch(path: '/dev', label: 'Dev', page: DevPanelPage()),
  ];
}

IconData _iconFor(String tab) => switch (tab) {
  'Home' => Icons.home_outlined,
  'Chat' => Icons.chat_bubble_outline,
  'Schedule' => Icons.event_available_outlined,
  'Calls' => Icons.video_call_outlined,
  'Sessions' => Icons.receipt_long_outlined,
  'Dev' => Icons.developer_mode_outlined,
  'Members' => Icons.groups_outlined,
  'Requests' => Icons.pending_actions_outlined,
  _ => Icons.circle_outlined,
};

class OverviewPage extends StatelessWidget {
  const OverviewPage({required this.flavor, super.key});

  final AppFlavor flavor;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AssessmentViewModel, AssessmentState>(
      builder: (context, state) {
        final viewModel = context.read<AssessmentViewModel>();
        final user = viewModel.currentUser(flavor);
        final other = viewModel.otherUser(flavor);
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _HeroProfile(user: user, other: other, flavor: flavor),
            const SizedBox(height: 16),
            _InfoGrid(
              items: [
                _InfoItem(
                  'Unread',
                  '${viewModel.unreadFor(flavor).length}',
                  Icons.mark_chat_unread_outlined,
                ),
                _InfoItem(
                  'Requests',
                  '${viewModel.sortedRequests.length}',
                  Icons.pending_actions_outlined,
                ),
                _InfoItem(
                  'Upcoming',
                  '${viewModel.upcomingCalls.length}',
                  Icons.video_call_outlined,
                ),
                _InfoItem(
                  'Sessions',
                  '${state.sessions.length}',
                  Icons.receipt_long_outlined,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class MembersPage extends StatelessWidget {
  const MembersPage({required this.flavor, super.key});

  final AppFlavor flavor;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AssessmentViewModel, AssessmentState>(
      builder: (context, state) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionTitle('CRM members'),
          _PersonCard(user: state.member, subtitle: state.member.goal),
        ],
      ),
    );
  }
}

class ChatPage extends StatefulWidget {
  const ChatPage({required this.flavor, super.key});

  final AppFlavor flavor;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _text = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AssessmentViewModel>().markRead(widget.flavor);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AssessmentViewModel, AssessmentState>(
      builder: (context, state) {
        final viewModel = context.read<AssessmentViewModel>();
        final me = viewModel.currentUser(widget.flavor);
        final other = viewModel.otherUser(widget.flavor);
        final messages = viewModel.chatMessages;
        return Column(
          children: [
            ListTile(
              leading: CircleAvatar(child: Text(other.avatar)),
              title: Text(other.name),
              subtitle: Text(
                messages.isEmpty
                    ? 'No messages yet. Start with a quick training check-in.'
                    : '${messages.last.body} • ${relativeTime(messages.last.createdAt)}',
              ),
            ),
            Expanded(
              child: messages.isEmpty
                  ? const Center(
                      child: Text(
                        'No messages yet. Start with a quick training check-in.',
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount:
                          messages.length +
                          (state.typingUserId == other.id ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index >= messages.length) {
                          return const Align(
                            alignment: Alignment.centerLeft,
                            child: Chip(label: Text('typing...')),
                          );
                        }
                        return _MessageBubble(message: messages[index], me: me);
                      },
                    ),
            ),
            Wrap(
              spacing: 8,
              children: [
                for (final reply in [
                  'I can do tomorrow',
                  'Need help with form',
                  'Great session',
                ])
                  ActionChip(label: Text(reply), onPressed: () => _send(reply)),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _text,
                      decoration: const InputDecoration(
                        hintText: 'Message',
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: _send,
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: () => _send(_text.text),
                    icon: const Icon(Icons.send),
                    label: const Text('Send'),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  void _send(String body) {
    final controller = context.read<AssessmentViewModel>();
    final me = controller.currentUser(widget.flavor);
    final other = controller.otherUser(widget.flavor);
    controller.sendMessage(me.id, other.id, body);
    _text.clear();
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }
}

class SchedulerPage extends StatefulWidget {
  const SchedulerPage({required this.flavor, super.key});

  final AppFlavor flavor;

  @override
  State<SchedulerPage> createState() => _SchedulerPageState();
}

class _SchedulerPageState extends State<SchedulerPage> {
  late DateTime _selected = _nextSlot();
  final _note = TextEditingController();
  String? _error;

  @override
  Widget build(BuildContext context) {
    final slots = nextSlots();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SectionTitle('Schedule with Aarav'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final slot in slots)
              ChoiceChip(
                label: Text(formatDateTime(slot)),
                selected: slot == _selected,
                onSelected: (_) => setState(() => _selected = slot),
              ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _note,
          maxLength: 140,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            labelText: 'Note',
            hintText: 'Focus area or constraint',
          ),
        ),
        if (_error != null)
          Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: () async {
            final viewModel = context.read<AssessmentViewModel>();
            final error = SchedulerValidator.validate(
              scheduledAt: _selected,
              note: _note.text,
              existingRequests: viewModel.state.requests,
            );
            if (error != null) {
              setState(() => _error = error);
              return;
            }
            await viewModel.createRequest(_selected, _note.text);
            _note.clear();
            setState(() => _error = null);
          },
          icon: const Icon(Icons.event_available_outlined),
          label: const Text('Request call'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }
}

class RequestsPage extends StatelessWidget {
  const RequestsPage({required this.flavor, super.key});

  final AppFlavor flavor;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AssessmentViewModel, AssessmentState>(
      builder: (context, state) {
        final requests = context.read<AssessmentViewModel>().sortedRequests;
        if (requests.isEmpty) {
          return const Center(child: Text('No call requests yet.'));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: requests.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) =>
              _RequestCard(request: requests[index], trainerMode: true),
        );
      },
    );
  }
}

class CallsPage extends StatelessWidget {
  const CallsPage({required this.flavor, super.key});

  final AppFlavor flavor;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AssessmentViewModel, AssessmentState>(
      builder: (context, state) {
        final activeId = state.activeCallRequestId;
        if (activeId != null) {
          return CallRoomPage(flavor: flavor, requestId: activeId);
        }
        final calls = context.read<AssessmentViewModel>().upcomingCalls;
        if (calls.isEmpty) {
          return const Center(child: Text('No upcoming approved calls.'));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: calls.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) =>
              _RequestCard(request: calls[index], trainerMode: false),
        );
      },
    );
  }
}

class CallRoomPage extends StatelessWidget {
  const CallRoomPage({
    required this.flavor,
    required this.requestId,
    super.key,
  });

  final AppFlavor flavor;
  final String requestId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AssessmentViewModel, AssessmentState>(
      builder: (context, state) {
        final viewModel = context.read<AssessmentViewModel>();
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xFF111827),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          state.isVideoOn ? Icons.videocam : Icons.videocam_off,
                          color: Colors.white,
                          size: 64,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          state.isReconnecting
                              ? 'Reconnecting...'
                              : '100ms room connected',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Pre-join checks passed',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  FilledButton.tonalIcon(
                    onPressed: viewModel.toggleMute,
                    icon: Icon(state.isMuted ? Icons.mic_off : Icons.mic),
                    label: Text(state.isMuted ? 'Unmute' : 'Mute'),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: viewModel.toggleVideo,
                    icon: Icon(
                      state.isVideoOn ? Icons.videocam : Icons.videocam_off,
                    ),
                    label: Text(state.isVideoOn ? 'Video off' : 'Video on'),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: viewModel.flipCamera,
                    icon: const Icon(Icons.cameraswitch_outlined),
                    label: const Text('Flip'),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: viewModel.simulateReconnect,
                    icon: const Icon(Icons.sync_outlined),
                    label: const Text('Reconnect'),
                  ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.error,
                    ),
                    onPressed: () => viewModel.endCall(requestId),
                    icon: const Icon(Icons.call_end),
                    label: const Text('End'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class SessionsPage extends StatelessWidget {
  const SessionsPage({required this.flavor, super.key});

  final AppFlavor flavor;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AssessmentViewModel, AssessmentState>(
      builder: (context, state) {
        final viewModel = context.read<AssessmentViewModel>();
        final sessions = viewModel.filteredSessions;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<SessionFilter>(
              segments: const [
                ButtonSegment(value: SessionFilter.all, label: Text('All')),
                ButtonSegment(
                  value: SessionFilter.last7Days,
                  label: Text('Last 7 days'),
                ),
                ButtonSegment(
                  value: SessionFilter.thisMonth,
                  label: Text('This Month'),
                ),
              ],
              selected: {state.sessionFilter},
              onSelectionChanged: (value) =>
                  viewModel.setSessionFilter(value.first),
            ),
            const SizedBox(height: 16),
            if (sessions.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text('No session logs yet.'),
                ),
              ),
            for (final session in sessions) _SessionTile(session: session),
          ],
        );
      },
    );
  }
}

class DevPanelPage extends StatelessWidget {
  const DevPanelPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AssessmentViewModel, AssessmentState>(
      builder: (context, state) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionTitle('Build info'),
          const ListTile(
            title: Text('Flutter'),
            subtitle: Text('3.41.7 stable'),
          ),
          const ListTile(
            title: Text('100ms token server'),
            subtitle: Text('http://localhost:8080/token'),
          ),
          const ListTile(
            title: Text('HMS_APP_SECRET'),
            subtitle: Text('********'),
          ),
          _SectionTitle('Structured logs'),
          for (final log in state.logs.reversed)
            ListTile(dense: true, title: Text(log)),
        ],
      ),
    );
  }
}

class _HeroProfile extends StatelessWidget {
  const _HeroProfile({
    required this.user,
    required this.other,
    required this.flavor,
  });

  final AppUser user;
  final AppUser other;
  final AppFlavor flavor;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(radius: 28, child: Text(user.avatar)),
            const SizedBox(height: 12),
            Text(
              flavor == AppFlavor.guru
                  ? 'Onboarding complete'
                  : 'Mock login active',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            Text(user.name, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(user.goal),
            const Divider(height: 24),
            Text('Assigned ${other.role.name}: ${other.name}'),
          ],
        ),
      ),
    );
  }
}

class _InfoGrid extends StatelessWidget {
  const _InfoGrid({required this.items});

  final List<_InfoItem> items;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      children: [
        for (final item in items)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(item.icon),
                  Text(
                    item.value,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  Text(item.label),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _InfoItem {
  const _InfoItem(this.label, this.value, this.icon);
  final String label;
  final String value;
  final IconData icon;
}

class _PersonCard extends StatelessWidget {
  const _PersonCard({required this.user, required this.subtitle});

  final AppUser user;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Text(user.avatar)),
        title: Text(user.name),
        subtitle: Text(subtitle),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message, required this.me});

  final Message message;
  final AppUser me;

  @override
  Widget build(BuildContext context) {
    if (message.status == MessageStatus.system) {
      return Center(child: Chip(label: Text(message.body)));
    }
    final mine = message.senderId == me.id;
    final color = message.senderId == 'dk'
        ? const Color(0xFF1769E0)
        : const Color(0xFFE50914);
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 320),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: mine
              ? color
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.body,
              style: TextStyle(color: mine ? Colors.white : null),
            ),
            const SizedBox(height: 4),
            Text(
              '${relativeTime(message.createdAt)} ${message.status == MessageStatus.read ? '✓✓' : '✓'}',
              style: TextStyle(
                color: mine ? Colors.white70 : Theme.of(context).hintColor,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.request, required this.trainerMode});

  final CallRequest request;
  final bool trainerMode;

  @override
  Widget build(BuildContext context) {
    final controller = context.read<AssessmentViewModel>();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              formatDateTime(request.scheduledAt),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(request.note.isEmpty ? 'No note added.' : request.note),
            const SizedBox(height: 8),
            Chip(label: Text(request.status.name)),
            const SizedBox(height: 8),
            if (trainerMode && request.status == CallRequestStatus.pending)
              Row(
                children: [
                  FilledButton.icon(
                    onPressed: () => controller.decideRequest(request.id, true),
                    icon: const Icon(Icons.check),
                    label: const Text('Approve'),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: () =>
                        controller.decideRequest(request.id, false),
                    icon: const Icon(Icons.close),
                    label: const Text('Decline'),
                  ),
                ],
              ),
            if (request.status == CallRequestStatus.approved)
              FilledButton.icon(
                onPressed: () => controller.joinRoom(request.id),
                icon: const Icon(Icons.video_call_outlined),
                label: const Text('Pre-join and join'),
              ),
          ],
        ),
      ),
    );
  }
}

class _SessionTile extends StatelessWidget {
  const _SessionTile({required this.session});

  final SessionLog session;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text('${session.durationMinutes} min session'),
        subtitle: Text(
          '${formatDateTime(session.startedAt)} • ${session.notes}',
        ),
        trailing: Text('${session.rating}/5'),
        onTap: () => showDialog<void>(
          context: context,
          builder: (context) => _SessionDialog(session: session),
        ),
      ),
    );
  }
}

class _SessionDialog extends StatefulWidget {
  const _SessionDialog({required this.session});

  final SessionLog session;

  @override
  State<_SessionDialog> createState() => _SessionDialogState();
}

class _SessionDialogState extends State<_SessionDialog> {
  late double _rating = widget.session.rating.toDouble();
  late final TextEditingController _notes = TextEditingController(
    text: widget.session.notes,
  );

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Session detail'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('${widget.session.durationMinutes} minutes'),
          Slider(
            value: _rating,
            min: 1,
            max: 5,
            divisions: 4,
            label: _rating.round().toString(),
            onChanged: (value) => setState(() => _rating = value),
          ),
          TextField(
            controller: _notes,
            decoration: const InputDecoration(labelText: 'Notes'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: Navigator.of(context).pop,
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            context.read<AssessmentViewModel>().updateSession(
              widget.session.id,
              _rating.round(),
              _notes.text,
            );
            Navigator.of(context).pop();
          },
          child: const Text('Save'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(text, style: Theme.of(context).textTheme.titleLarge),
  );
}

DateTime _nextSlot() {
  final now = DateTime.now().add(const Duration(minutes: 30));
  final minute = now.minute < 30 ? 30 : 60;
  return DateTime(
    now.year,
    now.month,
    now.day,
    now.hour,
    minute == 60 ? 0 : 30,
  ).add(Duration(hours: minute == 60 ? 1 : 0));
}

List<DateTime> nextSlots() {
  final start = _nextSlot();
  return List.generate(
    3 * 8,
    (index) => start.add(Duration(minutes: index * 30)),
  ).where((slot) => slot.difference(start).inDays < 3).toList();
}

String formatDateTime(DateTime value) {
  final hour = value.hour.toString().padLeft(2, '0');
  final minute = value.minute.toString().padLeft(2, '0');
  return '${value.month}/${value.day} $hour:$minute';
}

String relativeTime(DateTime value) {
  final diff = DateTime.now().difference(value);
  if (diff.inMinutes < 1) {
    return 'now';
  }
  if (diff.inHours < 1) {
    return '${diff.inMinutes}m';
  }
  if (diff.inDays < 1) {
    return '${diff.inHours}h';
  }
  return '${diff.inDays}d';
}
