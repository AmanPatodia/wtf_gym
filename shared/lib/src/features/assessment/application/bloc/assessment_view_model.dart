import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/domain.dart';
import '../../utils/date_time_utils.dart';
import 'assessment_event.dart';
import 'assessment_state.dart';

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

  final AssessmentRepository _repository;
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
  Future<void> joinRoom(String requestId, AppFlavor flavor) async {
    add(RoomJoined(requestId, flavor));
  }

  Future<void> _onRoomJoined(
    RoomJoined event,
    Emitter<AssessmentState> emit,
  ) async {
    final now = DateTime.now();
    final isGuru = event.flavor == AppFlavor.guru;
    await _commit(
      state.copyWith(
        activeCallRequestId: event.requestId,
        isReconnecting: false,
        isMemberInCall: isGuru ? true : state.isMemberInCall,
        isTrainerInCall: !isGuru ? true : state.isTrainerInCall,
        callStartedAt: state.callStartedAt ?? now,
      ),
      '[RTC] Joined local 100ms-ready room as ${isGuru ? 'Member' : 'Trainer'}.',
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
  Future<void> endCall(String requestId, AppFlavor flavor) async {
    add(CallEnded(requestId, flavor));
  }

  Future<void> _onCallEnded(
    CallEnded event,
    Emitter<AssessmentState> emit,
  ) async {
    final now = DateTime.now();
    final isGuru = event.flavor == AppFlavor.guru;
    final startedAt = state.callStartedAt ?? now.subtract(const Duration(minutes: 30));
    final session = SessionLog(
      id: 's-${now.microsecondsSinceEpoch}',
      memberId: state.member.id,
      trainerId: state.trainer.id,
      startedAt: startedAt,
      endedAt: now,
      rating: 5,
      notes: '',
    );
    await _commit(
      state.copyWith(
        clearActiveCall: true,
        isMemberInCall: false,
        isTrainerInCall: false,
        clearCallStartedAt: true,
        sessions: [...state.sessions, session],
      ),
      '[RTC] Ended call by ${isGuru ? 'Member' : 'Trainer'} and wrote session log.',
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
