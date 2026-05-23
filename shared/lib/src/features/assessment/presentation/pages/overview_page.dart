import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../application/bloc/bloc.dart';
import '../../domain/domain.dart';

class OverviewPage extends StatelessWidget {
  const OverviewPage({required this.flavor, super.key});

  final AppFlavor flavor;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AssessmentViewModel, AssessmentState>(
      builder: (context, state) {
        final viewModel = context.read<AssessmentViewModel>();
        final user = viewModel.currentUser(flavor);
        final other = viewModel.otherUser(flavor);
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(radius: 28, child: Text(user.avatar)),
                    const SizedBox(height: 12),
                    Text(
                      flavor == AppFlavor.guru
                          ? 'Onboarding complete'
                          : 'Mock login active',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    Text(
                      user.name,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(user.goal),
                    const Divider(height: 24),
                    Text('Assigned ${other.role.name}: ${other.name}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: [
                _InfoCard(
                  'Unread',
                  '${viewModel.unreadFor(flavor).length}',
                  Icons.mark_chat_unread_outlined,
                ),
                _InfoCard(
                  'Requests',
                  '${viewModel.sortedRequests.length}',
                  Icons.pending_actions_outlined,
                ),
                _InfoCard(
                  'Upcoming',
                  '${viewModel.upcomingCalls.length}',
                  Icons.video_call_outlined,
                ),
                _InfoCard(
                  'Sessions',
                  '${state.sessions.length}',
                  Icons.receipt_long_outlined,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard(this.label, this.value, this.icon);

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon),
            Text(value, style: Theme.of(context).textTheme.headlineSmall),
            Text(label),
          ],
        ),
      ),
    );
  }
}
