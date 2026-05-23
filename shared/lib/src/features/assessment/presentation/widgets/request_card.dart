import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../application/bloc/bloc.dart';
import '../../domain/enums/app_enums.dart';
import '../../domain/models/call_request.dart';
import '../../utils/date_time_utils.dart';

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
            Chip(label: Text(request.status.name)),
            const SizedBox(height: 8),
            if (trainerMode && request.status == CallRequestStatus.pending)
              Row(
                children: [
                  FilledButton.icon(
                    onPressed: () => viewModel.decideRequest(request.id, true),
                    icon: const Icon(Icons.check),
                    label: const Text('Approve'),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: () => viewModel.decideRequest(request.id, false),
                    icon: const Icon(Icons.close),
                    label: const Text('Decline'),
                  ),
                ],
              ),
            if (request.status == CallRequestStatus.approved)
              FilledButton.icon(
                onPressed: () => viewModel.joinRoom(request.id),
                icon: const Icon(Icons.video_call_outlined),
                label: const Text('Pre-join and join'),
              ),
          ],
        ),
      ),
    );
  }
}
