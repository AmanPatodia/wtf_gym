import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../application/bloc/bloc.dart';
import '../../domain/enums/app_enums.dart';
import '../pages/calls_page.dart';
import '../pages/chat_page.dart';
import '../pages/dev_panel_page.dart';
import '../pages/members_page.dart';
import '../pages/overview_page.dart';
import '../pages/requests_page.dart';
import '../pages/scheduler_page.dart';
import '../pages/sessions_page.dart';

class AssessmentRouter {
  const AssessmentRouter._();

  static GoRouter build(AppFlavor flavor) {
    final branches = _branchesFor(flavor);
    return GoRouter(
      initialLocation: branches.first.path,
      routes: [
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
    return BlocBuilder<AssessmentViewModel, AssessmentState>(
      builder: (context, state) {
        final viewModel = context.read<AssessmentViewModel>();
        final user = viewModel.currentUser(flavor);
        final unread = viewModel.unreadFor(flavor).length;
        return Scaffold(
          appBar: AppBar(
            title: Text(
              '${user.name} ${flavor == AppFlavor.guru ? 'Member' : 'Trainer'}',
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
