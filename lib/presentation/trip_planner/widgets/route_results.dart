import 'package:flutter/material.dart';
import 'package:trip_planner/domain/entities/trip_route.dart';
import 'package:trip_planner/presentation/theme/app_theme.dart';
import 'package:trip_planner/presentation/trip_planner/bloc/trip_planner_state.dart';

class RouteResults extends StatelessWidget {
  const RouteResults({
    super.key,
    required this.status,
    required this.departure,
    required this.destination,
  });

  final RouteStatus status;
  final String? departure;
  final String? destination;

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      RouteIdle() => const _InfoCard(
          icon: Icons.explore_outlined,
          title: 'Choose cities to find the cheapest route',
          message: 'Select a departure and destination, then search.',
        ),
      RouteInvalidSelection() => const _InfoCard(
          icon: Icons.info_outline,
          title: 'Choose both cities',
          message: 'Pick a departure and a destination to search.',
        ),
      RouteSameCitySelected() => const _InfoCard(
          icon: Icons.location_city_outlined,
          title: 'Same city selected',
          message: 'Choose a different destination to plan a trip.',
        ),
      RouteLookupNotFound() => _InfoCard(
          icon: Icons.route,
          title: 'No route found',
          message:
              'No direct or connecting flights between ${departure ?? 'this city'} and ${destination ?? 'that city'} in this dataset.',
        ),
      RouteLookupInvalidPrices() => const _InfoCard(
          icon: Icons.error_outline,
          title: 'Invalid prices',
          message: 'A connection has a negative price, so routing cannot run.',
        ),
      RouteLookupFound(:final route) => _FoundCard(route: route),
    };
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.cyan),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.navy,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(message),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FoundCard extends StatelessWidget {
  const _FoundCard({required this.route});

  final TripRoute route;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cheapest route',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              '€${route.totalPrice.toStringAsFixed(0)}',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: AppColors.cyan,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            ...route.legs.asMap().entries.map((entry) {
              final index = entry.key + 1;
              final leg = entry.value;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: AppColors.cyan,
                  foregroundColor: Colors.white,
                  child: Text('$index'),
                ),
                title: Text('${leg.from} → ${leg.to}'),
                trailing: Text(
                  '€${leg.price.toStringAsFixed(0)}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
