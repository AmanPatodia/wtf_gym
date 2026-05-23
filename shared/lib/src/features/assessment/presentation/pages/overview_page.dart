import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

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
            _ProfileHeader(user: user, other: other, flavor: flavor),
            const SizedBox(height: 16),
            if (flavor == AppFlavor.guru) ...[
              _ActionCard(
                title: 'Chat with Trainer',
                subtitle: 'Message Aarav and review quick replies.',
                icon: Icons.chat_bubble_outline,
                path: '/chat',
              ),
              _ActionCard(
                title: 'Schedule Call',
                subtitle: 'Pick a 30-minute slot in the next 3 days.',
                icon: Icons.event_available_outlined,
                path: '/schedule',
              ),
              _ActionCard(
                title: 'My Sessions',
                subtitle: 'See ratings, duration, and notes.',
                icon: Icons.receipt_long_outlined,
                path: '/sessions',
              ),
            ] else ...[
              _ActionCard(
                title: 'Members',
                subtitle: 'Open DK profile and CRM notes.',
                icon: Icons.groups_outlined,
                path: '/members',
              ),
              _ActionCard(
                title: 'Chats',
                subtitle: 'Reply to unread member messages.',
                icon: Icons.mark_chat_unread_outlined,
                path: '/chat',
              ),
              _ActionCard(
                title: 'Requests',
                subtitle: 'Approve or decline pending calls.',
                icon: Icons.pending_actions_outlined,
                path: '/requests',
              ),
              _ActionCard(
                title: 'Sessions',
                subtitle: 'Complete notes after calls.',
                icon: Icons.receipt_long_outlined,
                path: '/sessions',
              ),
            ],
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

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.user,
    required this.other,
    required this.flavor,
  });

  final AppUser user;
  final AppUser other;
  final AppFlavor flavor;

  @override
  Widget build(BuildContext context) {
    return Card(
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
                  : 'Logged in as Aarav (Lead Trainer)',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            Text(user.name, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(user.goal),
            const Divider(height: 24),
            Text('Assigned ${other.role.name}: ${other.name}'),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.path,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String path;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: ListTile(
          leading: Icon(icon),
          title: Text(title),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.go(path),
        ),
      ),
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
