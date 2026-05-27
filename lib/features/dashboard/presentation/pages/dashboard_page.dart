// lib/features/dashboard/presentation/pages/dashboard_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:twilio_feature_app/config/router/app_routes.dart';
import 'package:twilio_feature_app/core/extensions/context_extensions.dart';
import 'package:twilio_feature_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:twilio_feature_app/shared/widgets/avatar_widget.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final user = authState.valueOrNull?.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Twilio Feature App'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRoutes.settings),
          ),
          const Gap(8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User greeting
              Row(
                children: [
                  AvatarWidget(
                    name: user?.name ?? 'User',
                    imageUrl: user?.avatarUrl,
                    size: 56,
                    showOnlineIndicator: true,
                    isOnline: true,
                  ),
                  const Gap(16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello, ${user?.name ?? 'User'}!',
                          style: context.textTheme.titleLarge,
                        ),
                        Text(
                          user?.email ?? '',
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: context.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Gap(32),
              Text('Quick Actions', style: context.textTheme.titleMedium),
              const Gap(16),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.2,
                children: [
                  _ActionCard(
                    icon: Icons.videocam_outlined,
                    label: 'Video Call',
                    color: context.colorScheme.primaryContainer,
                    onTap: () => context.push(
                      '${AppRoutes.videoCall}?roomName=test-room&token=',
                    ),
                  ),
                  _ActionCard(
                    icon: Icons.call_outlined,
                    label: 'Voice Call',
                    color: context.colorScheme.secondaryContainer,
                    onTap: () => context.push(
                      '${AppRoutes.voiceCall}?to=+1234567890',
                    ),
                  ),
                  _ActionCard(
                    icon: Icons.history,
                    label: 'Call History',
                    color: context.colorScheme.tertiaryContainer,
                    onTap: () {},
                  ),
                  _ActionCard(
                    icon: Icons.group_outlined,
                    label: 'Group Call',
                    color: context.colorScheme.errorContainer,
                    onTap: () {},
                  ),
                ],
              ),
              const Gap(32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Recent Calls', style: context.textTheme.titleMedium),
                  TextButton(onPressed: () {}, child: const Text('See All')),
                ],
              ),
              const Gap(8),
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text('No recent calls'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 36, color: Theme.of(context).colorScheme.onSurface),
              const Gap(8),
              Text(
                label,
                style: Theme.of(context).textTheme.titleSmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

