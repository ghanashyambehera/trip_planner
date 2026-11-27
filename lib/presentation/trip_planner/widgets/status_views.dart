import 'package:flutter/material.dart';
import 'package:trip_planner/presentation/theme/app_theme.dart';

class StatusView extends StatelessWidget {
  const StatusView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  factory StatusView.loading() {
    return const StatusView(
      icon: Icons.flight_takeoff,
      title: 'Loading destinations',
      message: 'Fetching connections from the local API.',
    );
  }

  factory StatusView.error({
    required String message,
    required VoidCallback onRetry,
  }) {
    return StatusView(
      icon: Icons.cloud_off_outlined,
      title: 'Could not load connections',
      message: message,
      actionLabel: 'Retry',
      onAction: onRetry,
    );
  }

  factory StatusView.empty({required VoidCallback onRefresh}) {
    return StatusView(
      icon: Icons.luggage_outlined,
      title: 'No destinations yet',
      message: 'The API returned no cities or connections.',
      actionLabel: 'Refresh',
      onAction: onRefresh,
    );
  }

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: AppColors.cyan),
            const SizedBox(height: 16),
            if (title == 'Loading destinations')
              const Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: CircularProgressIndicator(),
              ),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
