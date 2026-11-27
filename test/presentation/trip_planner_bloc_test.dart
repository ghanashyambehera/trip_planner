import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trip_planner/core/error/exceptions.dart';
import 'package:trip_planner/domain/entities/trip_catalog.dart';
import 'package:trip_planner/domain/repositories/trip_catalog_repository.dart';
import 'package:trip_planner/domain/usecases/find_cheapest_route.dart';
import 'package:trip_planner/domain/usecases/load_trip_catalog.dart';
import 'package:trip_planner/presentation/trip_planner/bloc/trip_planner_bloc.dart';
import 'package:trip_planner/presentation/trip_planner/bloc/trip_planner_event.dart';
import 'package:trip_planner/presentation/trip_planner/bloc/trip_planner_state.dart';

import '../helpers/test_data.dart';

class _FakeRepository implements TripCatalogRepository {
  _FakeRepository(this._load);

  final Future<TripCatalog> Function() _load;

  @override
  Future<TripCatalog> loadCatalog() => _load();
}

void main() {
  final catalog = catalogWith([
    edge('London', 'Paris', 79),
    edge('Paris', 'Rome', 110),
    edge('London', 'Rome', 250),
  ], extraCities: ['Reykjavik']);

  TripPlannerBloc buildBloc(TripCatalogRepository repository) {
    return TripPlannerBloc(
      loadTripCatalog: LoadTripCatalog(repository),
      findCheapestRoute: const FindCheapestRoute(),
    );
  }

  blocTest<TripPlannerBloc, TripPlannerState>(
    'loads catalog into ready',
    build: () => buildBloc(_FakeRepository(() async => catalog)),
    act: (bloc) => bloc.add(const CatalogRequested()),
    expect: () => [
      const TripPlannerLoadInProgress(),
      isA<TripPlannerReady>(),
    ],
  );

  blocTest<TripPlannerBloc, TripPlannerState>(
    'emits failure when the API is unreachable',
    build: () => buildBloc(
      _FakeRepository(() async => throw const NetworkException('offline')),
    ),
    act: (bloc) => bloc.add(const CatalogRequested()),
    expect: () => [
      const TripPlannerLoadInProgress(),
      const TripPlannerLoadFailure('offline'),
    ],
  );

  blocTest<TripPlannerBloc, TripPlannerState>(
    'selects destination from the carousel and finds the cheapest route',
    build: () => buildBloc(_FakeRepository(() async => catalog)),
    seed: () => TripPlannerReady(catalog: catalog),
    act: (bloc) {
      bloc
        ..add(const DepartureSelected('London'))
        ..add(const DestinationSelected('Rome'))
        ..add(const RouteSearchRequested());
    },
    expect: () => [
      isA<TripPlannerReady>().having((s) => s.departure, 'departure', 'London'),
      isA<TripPlannerReady>()
          .having((s) => s.destination, 'destination', 'Rome'),
      isA<TripPlannerReady>().having(
        (state) => state.routeStatus,
        'route',
        isA<RouteLookupFound>().having(
          (status) => status.route.totalPrice,
          'total',
          189,
        ),
      ),
    ],
  );

  blocTest<TripPlannerBloc, TripPlannerState>(
    'reports no route for disconnected cities',
    build: () => buildBloc(_FakeRepository(() async => catalog)),
    seed: () => TripPlannerReady(
      catalog: catalog,
      departure: 'London',
      destination: 'Reykjavik',
    ),
    act: (bloc) => bloc.add(const RouteSearchRequested()),
    expect: () => [
      isA<TripPlannerReady>().having(
        (state) => state.routeStatus,
        'route',
        isA<RouteLookupNotFound>(),
      ),
    ],
  );

  blocTest<TripPlannerBloc, TripPlannerState>(
    'retries after a failure',
    build: () {
      var attempts = 0;
      return buildBloc(
        _FakeRepository(() async {
          attempts += 1;
          if (attempts == 1) {
            throw const NetworkException('offline');
          }
          return catalog;
        }),
      );
    },
    act: (bloc) async {
      bloc.add(const CatalogRequested());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const CatalogRequested());
    },
    expect: () => [
      const TripPlannerLoadInProgress(),
      const TripPlannerLoadFailure('offline'),
      const TripPlannerLoadInProgress(),
      isA<TripPlannerReady>(),
    ],
  );
}
