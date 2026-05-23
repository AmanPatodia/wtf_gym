import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../application/bloc/bloc.dart';
import '../../domain/enums/app_enums.dart';
import '../../domain/models/call_request.dart';
import '../../utils/date_time_utils.dart';
import 'pre_join_modal.dart';

class RequestCard extends StatelessWidget {
  const RequestCard({
    required this.request,
    required this.trainerMode,
    super.key,
  });

  final CallRequest request;
  final bool trainerMode;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<AssessmentViewModel>();
    final color = switch (request.status) {
      CallRequestStatus.approved => const Color(0xFF12B76A),
      CallRequestStatus.pending => const Color(0xFFF79009),
      CallRequestStatus.declined => const Color(0xFFD92D20),
    };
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
            Chip(
              side: BorderSide(color: color),
              label: Text(request.status.name),
              labelStyle: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            if (trainerMode && request.status == CallRequestStatus.pending)
              Row(
                children: [
                  FilledButton.icon(
                    onPressed: () {
                      viewModel.decideRequest(request.id, true);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Call approved for ${formatDateTime(request.scheduledAt)}.',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.check),
                    label: const Text('Approve'),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: () => _decline(context, viewModel),
                    icon: const Icon(Icons.close),
                    label: const Text('Decline'),
                  ),
                ],
              ),
            if (request.status == CallRequestStatus.approved) ...[
              Builder(
                builder: (context) {
                  final now = DateTime.now();
                  final joinableTime = request.scheduledAt.subtract(const Duration(minutes: 10));
                  final isJoinable = now.isAfter(joinableTime);
                  if (isJoinable) {
                    return FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => showDialog<void>(
                        context: context,
                        builder: (context) => PreJoinModal(
                          requestId: request.id,
                          flavor: trainerMode ? AppFlavor.trainer : AppFlavor.guru,
                        ),
                      ),
                      icon: const Icon(Icons.video_call),
                      label: const Text('Join Call'),
                    );
                  } else {
                    final diff = joinableTime.difference(now);
                    final mins = diff.inMinutes;
                    return OutlinedButton.icon(
                      onPressed: null,
                      icon: const Icon(Icons.lock_clock_outlined),
                      label: Text(
                        mins > 60
                            ? 'Join Call (Starts soon)'
                            : 'Join Call (Starts in ${mins + 1}m)',
                      ),
                    );
                  }
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _decline(
    BuildContext context,
    AssessmentViewModel viewModel,
  ) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => const _DeclineDialog(),
    );
    if (reason == null) {
      return;
    }
    viewModel.decideRequest(request.id, false);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Call request declined. Reason: $reason.')),
      );
    }
  }
}

class _DeclineDialog extends StatefulWidget {
  const _DeclineDialog();

  @override
  State<_DeclineDialog> createState() => _DeclineDialogState();
}

class _DeclineDialogState extends State<_DeclineDialog> {
  final _reason = TextEditingController(text: 'Slot unavailable');

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Decline request'),
      content: TextField(
        controller: _reason,
        decoration: const InputDecoration(labelText: 'Reason'),
      ),
      actions: [
        TextButton(
          onPressed: Navigator.of(context).pop,
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_reason.text.trim()),
          child: const Text('Decline'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }
}
