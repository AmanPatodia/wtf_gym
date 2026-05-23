import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../application/bloc/bloc.dart';
import '../../domain/enums/app_enums.dart';
import '../widgets/widgets.dart';

class SessionsPage extends StatelessWidget {
  const SessionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AssessmentViewModel, AssessmentState>(
      builder: (context, state) {
        final viewModel = context.read<AssessmentViewModel>();
        final sessions = viewModel.filteredSessions;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<SessionFilter>(
              segments: const [
                ButtonSegment(value: SessionFilter.all, label: Text('All')),
                ButtonSegment(
                  value: SessionFilter.last7Days,
                  label: Text('Last 7 days'),
                ),
                ButtonSegment(
                  value: SessionFilter.thisMonth,
                  label: Text('This Month'),
                ),
              ],
              selected: {state.sessionFilter},
              onSelectionChanged: (value) =>
                  viewModel.setSessionFilter(value.first),
            ),
            const SizedBox(height: 16),
            if (sessions.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text('No session logs yet.'),
                ),
              ),
            for (final session in sessions) SessionTile(session: session),
          ],
        );
      },
    );
  }
}
