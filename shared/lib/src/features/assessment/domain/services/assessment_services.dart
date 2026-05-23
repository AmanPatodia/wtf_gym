import '../enums/app_enums.dart';
import '../models/app_user.dart';

abstract class AuthService {
  AppUser currentUser(AppFlavor flavor);
}

abstract class ChatService {
  Future<void> sendMessage(String senderId, String receiverId, String body);
}

abstract class CallService {
  Future<void> createRequest(DateTime scheduledAt, String note);
  Future<void> decideRequest(String requestId, bool approve);
  Future<void> joinRoom(String requestId, AppFlavor flavor);
  Future<void> endCall(String requestId, AppFlavor flavor);
}

abstract class LogService {
  Future<void> updateSession(String id, int rating, String notes);
}
