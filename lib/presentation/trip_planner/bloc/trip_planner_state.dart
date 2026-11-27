import 'package:equatable/equatable.dart';
import 'package:trip_planner/domain/entities/trip_catalog.dart';
import 'package:trip_planner/domain/entities/trip_route.dart';

sealed class TripPlannerState extends Equatable {
  const TripPlannerState();

  @override
  List<Object?> get props => [];
}

class TripPlannerInitial extends TripPlannerState {
  const TripPlannerInitial();
}

class TripPlannerLoadInProgress extends TripPlannerState {
  const TripPlannerLoadInProgress();
}

class TripPlannerLoadFailure extends TripPlannerState {
  const TripPlannerLoadFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class TripPlannerEmptyCatalog extends TripPlannerState {
  const TripPlannerEmptyCatalog();
}

sealed class RouteStatus extends Equatable {
  const RouteStatus();

  @override
  List<Object?> get props => [];
}

class RouteIdle extends RouteStatus {
  const RouteIdle();
}

class RouteInvalidSelection extends RouteStatus {
  const RouteInvalidSelection();
}

class RouteSameCitySelected extends RouteStatus {
  const RouteSameCitySelected();
}

class RouteLookupNotFound extends RouteStatus {
  const RouteLookupNotFound();
}

class RouteLookupFound extends RouteStatus {
  const RouteLookupFound(this.route);

  final TripRoute route;

  @override
  List<Object?> get props => [route];
}

class RouteLookupInvalidPrices extends RouteStatus {
  const RouteLookupInvalidPrices();
}

class TripPlannerReady extends TripPlannerState {
  const TripPlannerReady({
    required this.catalog,
    this.departure,
    this.destination,
    this.isRefreshing = false,
    this.refreshMessage,
    this.routeStatus = const RouteIdle(),
  });

  final TripCatalog catalog;
  final String? departure;
  final String? destination;
  final bool isRefreshing;
  final String? refreshMessage;
  final RouteStatus routeStatus;

  TripPlannerReady copyWith({
    TripCatalog? catalog,
    String? departure,
    String? destination,
    bool? isRefreshing,
    String? refreshMessage,
    RouteStatus? routeStatus,
    bool clearDeparture = false,
    bool clearDestination = false,
    bool clearRefreshMessage = false,
  }) {
    return TripPlannerReady(
      catalog: catalog ?? this.catalog,
      departure: clearDeparture ? null : departure ?? this.departure,
      destination: clearDestination ? null : destination ?? this.destination,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      refreshMessage:
          clearRefreshMessage ? null : refreshMessage ?? this.refreshMessage,
      routeStatus: routeStatus ?? this.routeStatus,
    );
  }

  @override
  List<Object?> get props => [
        catalog,
        departure,
        destination,
        isRefreshing,
        refreshMessage,
        routeStatus,
      ];
}
