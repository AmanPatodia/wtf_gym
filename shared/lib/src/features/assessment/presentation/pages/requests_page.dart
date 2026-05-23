import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../application/bloc/bloc.dart';
import '../widgets/widgets.dart';

class RequestsPage extends StatelessWidget {
  const RequestsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AssessmentViewModel, AssessmentState>(
      builder: (context, state) {
        final requests = context.read<AssessmentViewModel>().sortedRequests;
        if (requests.isEmpty) {
          return const EmptyState(
            icon: Icons.pending_actions_outlined,
            title: 'No call requests yet.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: requests.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) =>
              RequestCard(request: requests[index], trainerMode: true),
        );
      },
    );
  }
}
