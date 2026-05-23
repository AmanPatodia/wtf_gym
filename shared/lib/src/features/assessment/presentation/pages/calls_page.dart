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
          return _CallRoomPage(requestId: activeId, flavor: flavor);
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
  const _CallRoomPage({
    required this.requestId,
    required this.flavor,
  });

  final String requestId;
  final AppFlavor flavor;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AssessmentViewModel, AssessmentState>(
      builder: (context, state) {
        final viewModel = context.read<AssessmentViewModel>();
        final me = viewModel.currentUser(flavor);
        final other = viewModel.otherUser(flavor);
        
        final isGuru = flavor == AppFlavor.guru;
        final isOtherInCall = isGuru ? state.isTrainerInCall : state.isMemberInCall;

        final themeColor = isGuru ? const Color(0xFF1769E0) : const Color(0xFFE50914);

        return Scaffold(
          backgroundColor: const Color(0xFF0F172A),
          appBar: AppBar(
            backgroundColor: const Color(0xFF0F172A),
            foregroundColor: Colors.white,
            elevation: 0,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '100ms Live Coaching Call',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Color(0xFF22C55E),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isOtherInCall ? 'Connected' : 'Waiting for other user...',
                      style: const TextStyle(color: Colors.white60, fontSize: 11),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.info_outline, color: Colors.white70),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Connected via 100ms Local RTC Adapter.'),
                    ),
                  );
                },
              ),
            ],
          ),
          body: Stack(
            children: [
              // Grid of participant streams
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Remote Participant Tile
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isOtherInCall
                                ? themeColor.withOpacity(0.3)
                                : Colors.white10,
                            width: 1.5,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            if (isOtherInCall) ...[
                              // Remote is online
                              Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    CircleAvatar(
                                      radius: 42,
                                      backgroundColor: themeColor.withOpacity(0.15),
                                      child: Text(
                                        other.avatar,
                                        style: TextStyle(
                                          fontSize: 36,
                                          color: themeColor,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      '${other.name} (Live)',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Positioned(
                                bottom: 12,
                                left: 12,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.5),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.volume_up,
                                        color: Colors.white,
                                        size: 14,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        other.name,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ] else ...[
                              // Remote is offline / waiting
                              Container(
                                color: Colors.black.withOpacity(0.4),
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white30,
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        'Waiting for ${other.name} to join...',
                                        style: const TextStyle(
                                          color: Colors.white60,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    // Local Participant Tile
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.only(top: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: state.isVideoOn
                                ? const Color(0xFF22C55E).withOpacity(0.3)
                                : Colors.white10,
                            width: 1.5,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            if (state.isVideoOn) ...[
                              Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    CircleAvatar(
                                      radius: 42,
                                      backgroundColor: const Color(0xFF22C55E).withOpacity(0.15),
                                      child: Text(
                                        me.avatar,
                                        style: const TextStyle(
                                          fontSize: 36,
                                          color: Color(0xFF22C55E),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    const Text(
                                      'You (Camera Stream)',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Positioned(
                                bottom: 12,
                                left: 12,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.5),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        state.isMuted ? Icons.mic_off : Icons.mic,
                                        color: state.isMuted ? const Color(0xFFEF4444) : Colors.white,
                                        size: 14,
                                      ),
                                      const SizedBox(width: 6),
                                      const Text(
                                        'You',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ] else ...[
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Icon(
                                    Icons.videocam_off,
                                    color: Colors.white38,
                                    size: 44,
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'Camera is turned off',
                                    style: TextStyle(color: Colors.white60),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Reconnecting Overlay Blip Simulation
              if (state.isReconnecting)
                Positioned.fill(
                  child: Container(
                    color: Colors.black87,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          CircularProgressIndicator(color: Colors.white),
                          SizedBox(height: 20),
                          Text(
                            'Simulating 100ms Reconnect...',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Testing connection resilience...',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Container(
              color: const Color(0xFF0F172A),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                   _ControlButton(
                    icon: state.isMuted ? Icons.mic_off : Icons.mic,
                    color: state.isMuted ? const Color(0xFFEF4444) : Colors.white24,
                    iconColor: state.isMuted ? Colors.white : Colors.white.withOpacity(0.87),
                    tooltip: state.isMuted ? 'Unmute' : 'Mute',
                    onPressed: viewModel.toggleMute,
                  ),
                  _ControlButton(
                    icon: state.isVideoOn ? Icons.videocam : Icons.videocam_off,
                    color: state.isVideoOn ? Colors.white24 : const Color(0xFFEF4444),
                    iconColor: state.isVideoOn ? Colors.white : Colors.white.withOpacity(0.87),
                    tooltip: state.isVideoOn ? 'Camera off' : 'Camera on',
                    onPressed: viewModel.toggleVideo,
                  ),
                  _ControlButton(
                    icon: Icons.cameraswitch_outlined,
                    color: Colors.white24,
                    iconColor: Colors.white,
                    tooltip: 'Flip Camera',
                    onPressed: () {
                      viewModel.flipCamera();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Camera orientation flipped.'),
                          duration: Duration(milliseconds: 800),
                        ),
                      );
                    },
                  ),
                  _ControlButton(
                    icon: Icons.sync_outlined,
                    color: Colors.white24,
                    iconColor: Colors.white,
                    tooltip: 'Simulate Network Blip',
                    onPressed: viewModel.simulateReconnect,
                  ),
                  IconButton(
                    iconSize: 32,
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFFEF4444),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(12),
                    ),
                    onPressed: () async {
                      final reqId = requestId;
                      await viewModel.endCall(reqId, flavor);
                    },
                    icon: const Icon(Icons.call_end),
                    tooltip: 'End Coaching Call',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.icon,
    required this.color,
    required this.iconColor,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final Color color;
  final Color iconColor;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(100),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: iconColor,
            size: 24,
          ),
        ),
      ),
    );
  }
}
