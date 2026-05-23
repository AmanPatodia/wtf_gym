import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../application/bloc/bloc.dart';
import '../../data/di/assessment_service_locator.dart';
import '../../domain/enums/app_enums.dart';
import '../pages/calls_page.dart';
import '../pages/chat_page.dart';
import '../pages/dev_panel_page.dart';
import '../pages/members_page.dart';
import '../pages/onboarding_page.dart';
import '../pages/overview_page.dart';
import '../pages/requests_page.dart';
import '../pages/scheduler_page.dart';
import '../pages/sessions_page.dart';
import '../widgets/widgets.dart';

class AssessmentRouter {
  const AssessmentRouter._();

  static GoRouter build(AppFlavor flavor) {
    final branches = _branchesFor(flavor);
    final seen =
        getIt<SharedPreferences>().getBool('assessment_seen_${flavor.name}') ??
        false;
    return GoRouter(
      initialLocation: seen ? branches.first.path : '/start',
      routes: [
        GoRoute(
          path: '/start',
          builder: (context, state) => OnboardingPage(flavor: flavor),
        ),
        for (final branch in branches)
          GoRoute(
            path: branch.path,
            builder: (context, state) =>
                _HomeShell(flavor: flavor, branch: branch, branches: branches),
          ),
      ],
    );
  }

  static List<_NavBranch> _branchesFor(AppFlavor flavor) {
    if (flavor == AppFlavor.guru) {
      return [
        _NavBranch('/home', 'Home', OverviewPage(flavor: flavor)),
        _NavBranch('/chat', 'Chat', ChatPage(flavor: flavor)),
        _NavBranch('/schedule', 'Schedule', const SchedulerPage()),
        _NavBranch('/calls', 'Calls', CallsPage(flavor: flavor)),
        _NavBranch('/sessions', 'Sessions', const SessionsPage()),
        const _NavBranch('/dev', 'Dev', DevPanelPage()),
      ];
    }
    return [
      _NavBranch('/home', 'Home', OverviewPage(flavor: flavor)),
      const _NavBranch('/members', 'Members', MembersPage()),
      _NavBranch('/chat', 'Chat', ChatPage(flavor: flavor)),
      const _NavBranch('/requests', 'Requests', RequestsPage()),
      const _NavBranch('/sessions', 'Sessions', SessionsPage()),
      const _NavBranch('/dev', 'Dev', DevPanelPage()),
    ];
  }
}

class _NavBranch {
  const _NavBranch(this.path, this.label, this.page);

  final String path;
  final String label;
  final Widget page;
}

class _HomeShell extends StatelessWidget {
  const _HomeShell({
    required this.flavor,
    required this.branch,
    required this.branches,
  });

  final AppFlavor flavor;
  final _NavBranch branch;
  final List<_NavBranch> branches;

  @override
  Widget build(BuildContext context) {
    final selectedIndex = branches.indexWhere(
      (item) => item.path == branch.path,
    );
    return BlocListener<AssessmentViewModel, AssessmentState>(
      listenWhen: (previous, current) =>
          previous.activeCallRequestId != null && current.activeCallRequestId == null,
      listener: (context, state) {
        if (state.sessions.isNotEmpty && context.mounted) {
          final latestSession = state.sessions.last;
          showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            builder: (context) => PostCallSheet(
              session: latestSession,
              flavor: flavor,
            ),
          );
        }
      },
      child: BlocBuilder<AssessmentViewModel, AssessmentState>(
        builder: (context, state) {
          if (state.activeCallRequestId != null) {
            return CallsPage(flavor: flavor);
          }
          final viewModel = context.read<AssessmentViewModel>();
          final user = viewModel.currentUser(flavor);
          final unread = viewModel.unreadFor(flavor).length;
          return Scaffold(
            floatingActionButton: branch.label == 'Chat'
                ? null
                : FloatingActionButton.small(
                    onPressed: () => showModalBottomSheet<void>(
                      context: context,
                      builder: (context) => const _DevSheet(),
                    ),
                    child: const Icon(Icons.more_vert),
                  ),
            appBar: AppBar(
              title: Row(
                children: [
                  CircleAvatar(radius: 16, child: Text(user.avatar)),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      flavor == AppFlavor.guru
                          ? 'Member • ${user.name}'
                          : 'Trainer • ${user.name}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              actions: [
                if (unread > 0)
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: Badge(
                      label: Text('$unread'),
                      child: const Icon(Icons.mark_chat_unread_outlined),
                    ),
                  ),
              ],
            ),
            body: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: branch.page,
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: selectedIndex,
              onDestinationSelected: (value) => context.go(branches[value].path),
              destinations: [
                for (final item in branches)
                  NavigationDestination(
                    icon: Icon(_iconFor(item.label)),
                    label: item.label,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DevSheet extends StatelessWidget {
  const _DevSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Dev tools', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                context.go('/dev');
              },
              icon: const Icon(Icons.developer_mode_outlined),
              label: const Text('Open DevPanel'),
            ),
          ],
        ),
      ),
    );
  }
}

IconData _iconFor(String tab) => switch (tab) {
  'Home' => Icons.home_outlined,
  'Chat' => Icons.chat_bubble_outline,
  'Schedule' => Icons.event_available_outlined,
  'Calls' => Icons.video_call_outlined,
  'Sessions' => Icons.receipt_long_outlined,
  'Dev' => Icons.developer_mode_outlined,
  'Members' => Icons.groups_outlined,
  'Requests' => Icons.pending_actions_outlined,
  _ => Icons.circle_outlined,
};
