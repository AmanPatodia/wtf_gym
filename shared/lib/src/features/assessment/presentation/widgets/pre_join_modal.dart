import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../application/bloc/bloc.dart';
import '../../domain/enums/app_enums.dart';

class PreJoinModal extends StatelessWidget {
  const PreJoinModal({
    required this.requestId,
    required this.flavor,
    super.key,
  });

  final String requestId;
  final AppFlavor flavor;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF0F172A),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.all(24),
      child: BlocBuilder<AssessmentViewModel, AssessmentState>(
        builder: (context, state) {
          final viewModel = context.read<AssessmentViewModel>();
          final user = viewModel.currentUser(flavor);
          final themeColor = flavor == AppFlavor.guru
              ? const Color(0xFF1769E0)
              : const Color(0xFFE50914);

          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Pre-join Device Check',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white70),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Make sure your camera and mic are working before entering the coaching session.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white60,
                      ),
                ),
                const SizedBox(height: 20),
                // Camera Preview Block
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white10),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (state.isVideoOn) ...[
                          // Simulated camera feed
                          Positioned.fill(
                            child: AnimatedContainer(
                              duration: const Duration(seconds: 2),
                              color: const Color(0xFF1E293B),
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    CircleAvatar(
                                      radius: 36,
                                      backgroundColor: themeColor.withOpacity(0.2),
                                      child: Text(
                                        user.avatar,
                                        style: TextStyle(
                                          fontSize: 32,
                                          color: themeColor,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Camera active (simulated stream)',
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.8),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          // Premium pulsating live indicator
                          Positioned(
                            top: 12,
                            left: 12,
                            child: Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF22C55E),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Text(
                                  'LIVE PREVIEW',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ] else ...[
                          // Camera is OFF
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(
                                Icons.videocam_off,
                                color: Colors.white38,
                                size: 48,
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
                const SizedBox(height: 20),
                // Device Quick Controls
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _DeviceToggle(
                      isActive: !state.isMuted,
                      activeIcon: Icons.mic,
                      inactiveIcon: Icons.mic_off,
                      label: state.isMuted ? 'Muted' : 'Unmuted',
                      onTap: viewModel.toggleMute,
                    ),
                    const SizedBox(width: 16),
                    _DeviceToggle(
                      isActive: state.isVideoOn,
                      activeIcon: Icons.videocam,
                      inactiveIcon: Icons.videocam_off,
                      label: state.isVideoOn ? 'Cam On' : 'Cam Off',
                      onTap: viewModel.toggleVideo,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Divider(color: Colors.white10),
                const SizedBox(height: 12),
                // Role Mapping
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '100ms Enrolled Role:',
                      style: TextStyle(color: Colors.white60, fontSize: 13),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: themeColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: themeColor.withOpacity(0.3)),
                      ),
                      child: Text(
                        flavor == AppFlavor.guru ? 'member' : 'trainer',
                        style: TextStyle(
                          color: themeColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Join Button
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: themeColor,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                    viewModel.joinRoom(requestId, flavor);
                  },
                  child: const Text(
                    'Join Coaching Room',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DeviceToggle extends StatelessWidget {
  const _DeviceToggle({
    required this.isActive,
    required this.activeIcon,
    required this.inactiveIcon,
    required this.label,
    required this.onTap,
  });

  final bool isActive;
  final IconData activeIcon;
  final IconData inactiveIcon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(100),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isActive ? Colors.white.withOpacity(0.1) : const Color(0xFFEF4444).withOpacity(0.2),
              shape: BoxShape.circle,
              border: Border.all(
                color: isActive ? Colors.white24 : const Color(0xFFEF4444).withOpacity(0.4),
                width: 1.5,
              ),
            ),
            child: Icon(
              isActive ? activeIcon : inactiveIcon,
              color: isActive ? Colors.white : const Color(0xFFEF4444),
              size: 24,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(color: Colors.white60, fontSize: 11),
        ),
      ],
    );
  }
}
