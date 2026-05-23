import '../enums/app_enums.dart';
import '../models/call_request.dart';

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
