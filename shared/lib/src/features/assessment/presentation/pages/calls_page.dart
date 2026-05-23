import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../application/bloc/bloc.dart';
import '../../domain/enums/app_enums.dart';
import '../widgets/widgets.dart';

class CallsPage extends StatelessWidget {
  const CallsPage({required this.flavor, super.key});

  final AppFlavor flavor;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AssessmentViewModel, AssessmentState>(
      builder: (context, state) {
        final activeId = state.activeCallRequestId;
        if (activeId != null) {
          return _CallRoomPage(requestId: activeId);
        }
        final calls = context.read<AssessmentViewModel>().upcomingCalls;
        if (calls.isEmpty) {
          return const EmptyState(
            icon: Icons.video_call_outlined,
            title: 'Ready to join? Check mic and camera.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: calls.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) =>
              RequestCard(request: calls[index], trainerMode: false),
        );
      },
    );
  }
}

class _CallRoomPage extends StatelessWidget {
  const _CallRoomPage({required this.requestId});

  final String requestId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AssessmentViewModel, AssessmentState>(
      builder: (context, state) {
        final viewModel = context.read<AssessmentViewModel>();
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xFF111827),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          state.isVideoOn ? Icons.videocam : Icons.videocam_off,
                          color: Colors.white,
                          size: 64,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          state.isReconnecting
                              ? 'Reconnecting...'
                              : '100ms room connected',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Pre-join checks passed',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  FilledButton.tonalIcon(
                    onPressed: viewModel.toggleMute,
                    icon: Icon(state.isMuted ? Icons.mic_off : Icons.mic),
                    label: Text(state.isMuted ? 'Unmute' : 'Mute'),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: viewModel.toggleVideo,
                    icon: Icon(
                      state.isVideoOn ? Icons.videocam : Icons.videocam_off,
                    ),
                    label: Text(state.isVideoOn ? 'Video off' : 'Video on'),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: viewModel.flipCamera,
                    icon: const Icon(Icons.cameraswitch_outlined),
                    label: const Text('Flip'),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: viewModel.simulateReconnect,
                    icon: const Icon(Icons.sync_outlined),
                    label: const Text('Reconnect'),
                  ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.error,
                    ),
                    onPressed: () => viewModel.endCall(requestId),
                    icon: const Icon(Icons.call_end),
                    label: const Text('End'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
