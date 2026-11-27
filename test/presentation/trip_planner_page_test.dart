import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trip_planner/core/error/exceptions.dart';
import 'package:trip_planner/domain/entities/trip_catalog.dart';
import 'package:trip_planner/domain/entities/trip_route.dart';
import 'package:trip_planner/domain/repositories/trip_catalog_repository.dart';
import 'package:trip_planner/domain/usecases/find_cheapest_route.dart';
import 'package:trip_planner/domain/usecases/load_trip_catalog.dart';
import 'package:trip_planner/presentation/trip_planner/bloc/trip_planner_bloc.dart';
import 'package:trip_planner/presentation/trip_planner/bloc/trip_planner_event.dart';
import 'package:trip_planner/presentation/trip_planner/bloc/trip_planner_state.dart';
import 'package:trip_planner/presentation/trip_planner/pages/trip_planner_page.dart';
import 'package:trip_planner/presentation/trip_planner/widgets/city_carousel.dart';
import 'package:trip_planner/presentation/trip_planner/widgets/route_results.dart';

import '../helpers/test_data.dart';

class _Repo implements TripCatalogRepository {
  _Repo(this.loader);

  final Future<TripCatalog> Function() loader;

  @override
  Future<TripCatalog> loadCatalog() => loader();
}

Widget wrap(TripCatalogRepository repository) {
  return MaterialApp(
    home: BlocProvider(
      create: (_) => TripPlannerBloc(
        loadTripCatalog: LoadTripCatalog(repository),
        findCheapestRoute: const FindCheapestRoute(),
      )..add(const CatalogRequested()),
      child: const TripPlannerPage(),
    ),
  );
}

void main() {
  testWidgets('shows retry on error', (tester) async {
    await tester.pumpWidget(
      wrap(_Repo(() async => throw const NetworkException('down'))),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('Could not load connections'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('shows destination carousel once the catalog loads',
      (tester) async {
    final catalog = catalogWith([edge('London', 'Paris', 42)]);
    await tester.pumpWidget(wrap(_Repo(() async => catalog)));
    await tester.pump();
    await tester.pump();
    expect(find.byType(CityCarousel), findsOneWidget);
    expect(find.text('Search cheapest route'), findsOneWidget);
  });

  testWidgets('renders cheapest route copy', (tester) async {
    final route = TripRoute(legs: [leg('London', 'Paris', 42)], totalPrice: 42);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RouteResults(
            status: RouteLookupFound(route),
            departure: 'London',
            destination: 'Paris',
          ),
        ),
      ),
    );
    expect(find.text('Cheapest route'), findsOneWidget);
    expect(find.textContaining('€42'), findsWidgets);
  });

  testWidgets('shows no-route copy', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: RouteResults(
            status: RouteLookupNotFound(),
            departure: 'London',
            destination: 'Reykjavik',
          ),
        ),
      ),
    );
    expect(find.text('No route found'), findsOneWidget);
  });
}
