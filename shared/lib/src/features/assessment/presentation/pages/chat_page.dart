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
                        return MessageBubble(message: messages[index], me: me);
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
