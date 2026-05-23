import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../application/bloc/bloc.dart';
import '../../domain/domain.dart';
import '../../utils/date_time_utils.dart';
import '../widgets/widgets.dart';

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
            Builder(
              builder: (context) {
                final now = DateTime.now();
                final joinableCall = viewModel.upcomingCalls.cast<CallRequest?>().firstWhere(
                  (req) => req != null && now.isAfter(req.scheduledAt.subtract(const Duration(minutes: 10))),
                  orElse: () => null,
                );

                return Card(
                  margin: const EdgeInsets.all(16),
                  child: ListTile(
                    leading: CircleAvatar(child: Text(other.avatar)),
                    title: Text(other.name),
                    subtitle: Text(
                      messages.isEmpty
                          ? 'No messages yet. Start the conversation.'
                          : '${messages.last.body} • ${relativeTime(messages.last.createdAt)}',
                    ),
                    trailing: joinableCall != null
                        ? Badge(
                            backgroundColor: const Color(0xFFEF4444),
                            child: IconButton(
                              tooltip: 'Join live coaching call',
                              icon: const Icon(Icons.videocam, color: Color(0xFF10B981)),
                              onPressed: () => showDialog<void>(
                                context: context,
                                builder: (context) => PreJoinModal(
                                  requestId: joinableCall.id,
                                  flavor: widget.flavor,
                                ),
                              ),
                            ),
                          )
                        : const IconButton(
                            tooltip: 'No active call',
                            onPressed: null,
                            icon: Icon(Icons.videocam_outlined),
                          ),
                  ),
                );
              },
            ),
            Expanded(
              child: messages.isEmpty
                  ? EmptyState(
                      icon: Icons.chat_bubble_outline,
                      title: 'No messages yet. Start the conversation.',
                      action: FilledButton.icon(
                        onPressed: () => _send('Hi Coach 👋'),
                        icon: const Icon(Icons.waving_hand_outlined),
                        label: const Text('Say hi'),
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
                        return MessageBubble(message: messages[index], me: me);
                      },
                    ),
            ),
            Wrap(
              spacing: 8,
              children: [
                for (final reply in [
                  'Got it 👍',
                  'Can we talk at 6?',
                  'Share plan?',
                ])
                  ActionChip(label: Text(reply), onPressed: () => _send(reply)),
              ],
            ),
            Container(
              color: Theme.of(context).colorScheme.surface,
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _text,
                      decoration: const InputDecoration(hintText: 'Message'),
                      minLines: 1,
                      maxLines: 4,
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
    final viewModel = context.read<AssessmentViewModel>();
    final me = viewModel.currentUser(widget.flavor);
    final other = viewModel.otherUser(widget.flavor);
    viewModel.sendMessage(me.id, other.id, body);
    _text.clear();
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }
}
