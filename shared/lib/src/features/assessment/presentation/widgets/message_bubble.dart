import 'package:flutter/material.dart';

import '../../domain/enums/app_enums.dart';
import '../../domain/models/app_user.dart';
import '../../domain/models/message.dart';
import '../../utils/date_time_utils.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({required this.message, required this.me, super.key});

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
