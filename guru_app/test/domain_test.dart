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
}
