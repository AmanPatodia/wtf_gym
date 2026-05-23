import '../../domain/domain.dart';
import 'assessment_state.dart';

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
  const RoomJoined(this.requestId, this.flavor);
  final String requestId;
  final AppFlavor flavor;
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
  const CallEnded(this.requestId, this.flavor);
  final String requestId;
  final AppFlavor flavor;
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
