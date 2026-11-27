import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trip_planner/core/error/failures.dart';
import 'package:trip_planner/domain/usecases/find_cheapest_route.dart';
import 'package:trip_planner/domain/usecases/load_trip_catalog.dart';
import 'package:trip_planner/presentation/trip_planner/bloc/trip_planner_event.dart';
import 'package:trip_planner/presentation/trip_planner/bloc/trip_planner_state.dart';

class TripPlannerBloc extends Bloc<TripPlannerEvent, TripPlannerState> {
  TripPlannerBloc({
    required LoadTripCatalog loadTripCatalog,
    required FindCheapestRoute findCheapestRoute,
  })  : _loadTripCatalog = loadTripCatalog,
        _findCheapestRoute = findCheapestRoute,
        super(const TripPlannerInitial()) {
    on<CatalogRequested>(_onCatalogRequested);
    on<DepartureSelected>(_onDepartureSelected);
    on<DestinationSelected>(_onDestinationSelected);
    on<RouteSearchRequested>(_onRouteSearchRequested);
  }

  final LoadTripCatalog _loadTripCatalog;
  final FindCheapestRoute _findCheapestRoute;

  Future<void> _onCatalogRequested(
    CatalogRequested event,
    Emitter<TripPlannerState> emit,
  ) async {
    final current = state;
    if (current is TripPlannerReady) {
      emit(current.copyWith(isRefreshing: true, clearRefreshMessage: true));
    } else {
      emit(const TripPlannerLoadInProgress());
    }

    final result = await _loadTripCatalog();
    result.fold(
      onError: (failure) {
        if (current is TripPlannerReady) {
          emit(
            current.copyWith(
              isRefreshing: false,
              refreshMessage: failure.message,
            ),
          );
        } else if (failure is EmptyCatalogFailure) {
          emit(const TripPlannerEmptyCatalog());
        } else {
          emit(TripPlannerLoadFailure(failure.message));
        }
      },
      onSuccess: (catalog) {
        if (current is TripPlannerReady) {
          final departureStillValid =
              catalog.cityNamed(current.departure ?? '') != null;
          final destinationStillValid =
              catalog.cityNamed(current.destination ?? '') != null;
          emit(
            TripPlannerReady(
              catalog: catalog,
              departure: departureStillValid ? current.departure : null,
              destination: destinationStillValid ? current.destination : null,
              routeStatus: const RouteIdle(),
            ),
          );
        } else {
          emit(TripPlannerReady(catalog: catalog));
        }
      },
    );
  }

  void _onDepartureSelected(
    DepartureSelected event,
    Emitter<TripPlannerState> emit,
  ) {
    final current = state;
    if (current is! TripPlannerReady) {
      return;
    }
    emit(
      current.copyWith(
        departure: event.cityName,
        routeStatus: const RouteIdle(),
        clearRefreshMessage: true,
      ),
    );
  }

  void _onDestinationSelected(
    DestinationSelected event,
    Emitter<TripPlannerState> emit,
  ) {
    final current = state;
    if (current is! TripPlannerReady) {
      return;
    }
    emit(
      current.copyWith(
        destination: event.cityName,
        routeStatus: const RouteIdle(),
        clearRefreshMessage: true,
      ),
    );
  }

  void _onRouteSearchRequested(
    RouteSearchRequested event,
    Emitter<TripPlannerState> emit,
  ) {
    final current = state;
    if (current is! TripPlannerReady) {
      return;
    }
    final departure = current.departure;
    final destination = current.destination;
    if (departure == null ||
        departure.isEmpty ||
        destination == null ||
        destination.isEmpty) {
      emit(current.copyWith(routeStatus: const RouteInvalidSelection()));
      return;
    }

    final result = _findCheapestRoute(
      catalog: current.catalog,
      from: departure,
      to: destination,
    );
    emit(
      current.copyWith(
        routeStatus: switch (result) {
          RouteFound(:final route) => RouteLookupFound(route),
          RouteNotFound() => const RouteLookupNotFound(),
          RouteSameCity() => const RouteSameCitySelected(),
          RouteInvalidPrices() => const RouteLookupInvalidPrices(),
        },
      ),
    );
  }
}
