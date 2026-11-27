import 'package:equatable/equatable.dart';

sealed class TripPlannerEvent extends Equatable {
  const TripPlannerEvent();

  @override
  List<Object?> get props => [];
}

class CatalogRequested extends TripPlannerEvent {
  const CatalogRequested();
}

class DepartureSelected extends TripPlannerEvent {
  const DepartureSelected(this.cityName);

  final String cityName;

  @override
  List<Object?> get props => [cityName];
}

class DestinationSelected extends TripPlannerEvent {
  const DestinationSelected(this.cityName);

  final String cityName;

  @override
  List<Object?> get props => [cityName];
}

class RouteSearchRequested extends TripPlannerEvent {
  const RouteSearchRequested();
}
