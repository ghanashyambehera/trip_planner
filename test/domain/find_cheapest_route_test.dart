import 'package:flutter_test/flutter_test.dart';
import 'package:trip_planner/domain/usecases/find_cheapest_route.dart';

import '../helpers/test_data.dart';

void main() {
  const useCase = FindCheapestRoute();

  test('uses the direct flight when it is cheapest', () {
    final catalog = catalogWith([
      edge('London', 'Paris', 50),
      edge('London', 'Amsterdam', 10),
      edge('Amsterdam', 'Paris', 80),
    ]);

    final result = useCase(catalog: catalog, from: 'London', to: 'Paris');

    expect(result, isA<RouteFound>());
    final route = (result as RouteFound).route;
    expect(route.totalPrice, 50);
    expect(route.legs, hasLength(1));
    expect(route.citySequence, ['London', 'Paris']);
  });

  test('prefers an indirect route when it is cheaper than direct', () {
    final catalog = catalogWith([
      edge('London', 'Rome', 250),
      edge('London', 'Paris', 79),
      edge('Paris', 'Rome', 110),
    ]);

    final result = useCase(catalog: catalog, from: 'London', to: 'Rome');

    final route = (result as RouteFound).route;
    expect(route.totalPrice, 189);
    expect(route.citySequence, ['London', 'Paris', 'Rome']);
  });

  test('finds a multi-leg route when no direct flight exists', () {
    final catalog = catalogWith([
      edge('Paris', 'Barcelona', 90),
      edge('Barcelona', 'Lisbon', 70),
    ]);

    final result = useCase(catalog: catalog, from: 'Paris', to: 'Lisbon');

    final route = (result as RouteFound).route;
    expect(route.totalPrice, 160);
    expect(route.legs, hasLength(2));
  });

  test('returns not found for disconnected cities', () {
    final catalog = catalogWith(
      [edge('London', 'Paris', 79)],
      extraCities: ['Reykjavik'],
    );

    final result = useCase(catalog: catalog, from: 'London', to: 'Reykjavik');

    expect(result, isA<RouteNotFound>());
  });

  test('returns same city without inventing a zero-price trip', () {
    final catalog = catalogWith([edge('Munich', 'Rome', 95)]);

    final result = useCase(catalog: catalog, from: 'Munich', to: 'Munich');

    expect(result, isA<RouteSameCity>());
  });

  test('uses the cheapest duplicate edge', () {
    final catalog = catalogWith([
      edge('A', 'B', 40),
      edge('A', 'B', 10),
      edge('B', 'C', 5),
    ]);

    final result = useCase(catalog: catalog, from: 'A', to: 'C');

    expect((result as RouteFound).route.totalPrice, 15);
  });

  test('chooses three hops when that path is cheaper than two', () {
    final catalog = catalogWith([
      edge('A', 'D', 100),
      edge('A', 'B', 10),
      edge('B', 'D', 80),
      edge('B', 'C', 10),
      edge('C', 'D', 10),
    ]);

    final result = useCase(catalog: catalog, from: 'A', to: 'D');

    final route = (result as RouteFound).route;
    expect(route.totalPrice, 30);
    expect(route.citySequence, ['A', 'B', 'C', 'D']);
  });

  test('works with unseen city names from the catalog', () {
    final catalog = catalogWith([
      edge('Zedtown', 'Qarth', 12),
      edge('Qarth', 'Winterfell', 8),
    ]);

    final result = useCase(
      catalog: catalog,
      from: 'Zedtown',
      to: 'Winterfell',
    );

    expect((result as RouteFound).route.totalPrice, 20);
  });

  test('breaks equal totals by fewer legs', () {
    final catalog = catalogWith([
      edge('A', 'C', 20),
      edge('A', 'B', 10),
      edge('B', 'C', 10),
    ]);

    final result = useCase(catalog: catalog, from: 'A', to: 'C');

    final route = (result as RouteFound).route;
    expect(route.totalPrice, 20);
    expect(route.legs, hasLength(1));
  });

  test('rejects negative prices', () {
    final catalog = catalogWith([edge('A', 'B', -1)]);

    final result = useCase(catalog: catalog, from: 'A', to: 'B');

    expect(result, isA<RouteInvalidPrices>());
  });

  test('treats flights as directed', () {
    final catalog = catalogWith([edge('Paris', 'Rome', 110)]);

    final result = useCase(catalog: catalog, from: 'Rome', to: 'Paris');

    expect(result, isA<RouteNotFound>());
  });
}
