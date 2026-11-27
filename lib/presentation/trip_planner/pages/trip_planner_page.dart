import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trip_planner/presentation/trip_planner/bloc/trip_planner_bloc.dart';
import 'package:trip_planner/presentation/trip_planner/bloc/trip_planner_event.dart';
import 'package:trip_planner/presentation/trip_planner/bloc/trip_planner_state.dart';
import 'package:trip_planner/presentation/trip_planner/widgets/city_carousel.dart';
import 'package:trip_planner/presentation/trip_planner/widgets/city_selector.dart';
import 'package:trip_planner/presentation/trip_planner/widgets/route_map.dart';
import 'package:trip_planner/presentation/trip_planner/widgets/route_results.dart';
import 'package:trip_planner/presentation/trip_planner/widgets/status_views.dart';

class TripPlannerPage extends StatelessWidget {
  const TripPlannerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Trip Planner')),
      body: BlocBuilder<TripPlannerBloc, TripPlannerState>(
        builder: (context, state) {
          return switch (state) {
            TripPlannerInitial() ||
            TripPlannerLoadInProgress() =>
              StatusView.loading(),
            TripPlannerLoadFailure(:final message) => StatusView.error(
                message: message,
                onRetry: () => context
                    .read<TripPlannerBloc>()
                    .add(const CatalogRequested()),
              ),
            TripPlannerEmptyCatalog() => StatusView.empty(
                onRefresh: () => context
                    .read<TripPlannerBloc>()
                    .add(const CatalogRequested()),
              ),
            TripPlannerReady() => _ReadyBody(state: state),
          };
        },
      ),
    );
  }
}

class _ReadyBody extends StatelessWidget {
  const _ReadyBody({required this.state});

  final TripPlannerReady state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TripPlannerBloc>();
    final found = state.routeStatus;
    return RefreshIndicator(
      onRefresh: () async {
        bloc.add(const CatalogRequested());
        await bloc.stream.firstWhere((next) {
          return next is TripPlannerReady && !next.isRefreshing;
        });
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          CityCarousel(
            cities: state.catalog.cities,
            selectedCity: state.destination,
            onSelected: (city) => bloc.add(DestinationSelected(city)),
          ),
          const SizedBox(height: 16),
          CitySelector(
            label: 'Departure',
            value: state.departure,
            cities: state.catalog.cities,
            onSelected: (city) => bloc.add(DepartureSelected(city)),
          ),
          const SizedBox(height: 12),
          CitySelector(
            label: 'Destination',
            value: state.destination,
            cities: state.catalog.cities,
            onSelected: (city) => bloc.add(DestinationSelected(city)),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => bloc.add(const RouteSearchRequested()),
            icon: const Icon(Icons.search),
            label: const Text('Search cheapest route'),
          ),
          if (state.refreshMessage != null) ...[
            const SizedBox(height: 12),
            Text(
              state.refreshMessage!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 16),
          RouteResults(
            status: state.routeStatus,
            departure: state.departure,
            destination: state.destination,
          ),
          const SizedBox(height: 12),
          RouteMap(
            route: found is RouteLookupFound ? found.route : null,
          ),
        ],
      ),
    );
  }
}
