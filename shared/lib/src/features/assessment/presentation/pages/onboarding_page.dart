import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/di/assessment_service_locator.dart';
import '../../domain/enums/app_enums.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({required this.flavor, super.key});

  final AppFlavor flavor;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _controller = PageController();
  int _page = 0;

  bool get _isGuru => widget.flavor == AppFlavor.guru;

  @override
  Widget build(BuildContext context) {
    final slides = _isGuru
        ? const [
            _SlideData(
              icon: Icons.person_add_alt_1_outlined,
              title: 'Create DK profile',
              body: 'Name is prefilled as DK. Aarav is ready as your trainer.',
            ),
            _SlideData(
              icon: Icons.video_call_outlined,
              title: 'Chat, schedule, join',
              body:
                  'Message your trainer, request a call, and keep session logs.',
            ),
          ]
        : const [
            _SlideData(
              icon: Icons.verified_user_outlined,
              title: 'Login as Aarav',
              body: 'Mock trainer login for Aarav, Lead Trainer.',
            ),
            _SlideData(
              icon: Icons.groups_outlined,
              title: 'Manage members',
              body: 'Review chats, approve requests, and complete sessions.',
            ),
          ];
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: _RoleBadge(
                  label: _isGuru ? 'Member • DK' : 'Trainer • Aarav',
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  onPageChanged: (value) => setState(() => _page = value),
                  itemCount: slides.length,
                  itemBuilder: (context, index) =>
                      _OnboardingSlide(data: slides[index]),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < slides.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: i == _page ? 24 : 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: i == _page
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () async {
                  if (_page < slides.length - 1) {
                    await _controller.nextPage(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOut,
                    );
                    return;
                  }
                  await getIt<SharedPreferences>().setBool(
                    'assessment_seen_${widget.flavor.name}',
                    true,
                  );
                  if (context.mounted) {
                    context.go('/home');
                  }
                },
                icon: Icon(_isGuru ? Icons.arrow_forward : Icons.login),
                label: Text(
                  _page < slides.length - 1
                      ? 'Continue'
                      : _isGuru
                      ? 'Create DK profile'
                      : 'Login',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({required this.data});

  final _SlideData data;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 128,
          height: 128,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            data.icon,
            size: 64,
            color: Theme.of(context).colorScheme.onPrimaryContainer,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          data.title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 12),
        Text(
          data.body,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ],
    );
  }
}

class _RoleBadge extends StatelessWidget {
  const _RoleBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(avatar: const Icon(Icons.circle, size: 10), label: Text(label));
  }
}

class _SlideData {
  const _SlideData({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;
}
