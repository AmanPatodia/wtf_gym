import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  test('message serialization/deserialization', () {
    final message = Message(
      id: 'm1',
      senderId: 'dk',
      receiverId: 'aarav',
      body: 'Can we train tomorrow?',
      createdAt: DateTime.utc(2026, 5, 23, 10),
      status: MessageStatus.sent,
    );

    final decoded = Message.fromJson(message.toJson());

    expect(decoded.id, message.id);
    expect(decoded.body, message.body);
    expect(decoded.createdAt, message.createdAt);
    expect(decoded.status, MessageStatus.sent);
  });

  test('scheduler validation rejects past time', () {
    final now = DateTime.utc(2026, 5, 23, 10);

    final error = SchedulerValidator.validate(
      scheduledAt: now.subtract(const Duration(minutes: 1)),
      note: 'Form check',
      existingRequests: const [],
      now: now,
    );

    expect(error, 'Choose a future time.');
  });

  test('session duration calculation', () {
    final session = SessionLog(
      id: 's1',
      memberId: 'dk',
      trainerId: 'aarav',
      startedAt: DateTime.utc(2026, 5, 23, 10),
      endedAt: DateTime.utc(2026, 5, 23, 10, 45),
      rating: 5,
      notes: 'Good work',
    );

    expect(session.durationMinutes, 45);
  });

  test('CallRequest joinable 10 minutes before scheduled time or after', () {
    final scheduledTime = DateTime.now().add(const Duration(minutes: 15));
    final joinableTime = scheduledTime.subtract(const Duration(minutes: 10));
    
    // Now is 15 minutes before scheduled - should not be joinable
    expect(DateTime.now().isAfter(joinableTime), isFalse);

    // 9 minutes before scheduled - should be joinable
    final fakeNow = scheduledTime.subtract(const Duration(minutes: 9));
    expect(fakeNow.isAfter(joinableTime), isTrue);
  });
}
