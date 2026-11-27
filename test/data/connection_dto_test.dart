import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:trip_planner/core/config/api_config.dart';
import 'package:trip_planner/core/error/exceptions.dart';
import 'package:trip_planner/data/mappers/trip_mappers.dart';
import 'package:trip_planner/data/models/city_dto.dart';
import 'package:trip_planner/data/models/connection_dto.dart';
import 'package:trip_planner/data/models/json_readers.dart';

void main() {
  test('parses wrapped connections fixture and ignores extra fields', () {
    final raw = jsonDecode(
      File('test/fixtures/connections.json').readAsStringSync(),
    );
    final list = extractList(raw, const ['connections']);
    list[0]['unexpected'] = 'ok';
    final dto = ConnectionDto.fromJson(
      asJsonMap(list.first, context: 'connection'),
    );
    expect(dto.from, 'London');
    expect(dto.to, 'Paris');
    expect(dto.price, 79);
    expect(dto.fromCoordinates.latitude, 51.5074);
  });

  test('accepts origin/destination aliases', () {
    final dto = ConnectionDto.fromJson({
      'origin': 'Berlin',
      'destination': 'Prague',
      'price': '55',
      'departureCoordinates': {'latitude': 52.52, 'longitude': 13.405},
      'destinationCoordinates': {'lat': 50.07, 'lon': 14.43},
    });
    expect(dto.from, 'Berlin');
    expect(dto.to, 'Prague');
    expect(dto.price, 55);
  });

  test('throws when required fields are missing', () {
    expect(
      () => ConnectionDto.fromJson({'from': 'A', 'price': 1}),
      throwsA(isA<ParseException>()),
    );
  });

  test('resolves relative city image URLs against the API base', () {
    final raw = jsonDecode(
      File('test/fixtures/cities.json').readAsStringSync(),
    );
    final list = extractList(raw, const ['cities']);
    final cities = list
        .map((item) => CityDto.fromJson(asJsonMap(item, context: 'city')))
        .toList();
    final connections = [
      ConnectionDto.fromJson({
        'from': 'London',
        'to': 'Paris',
        'price': 1,
        'fromCoordinates': {'lat': 1, 'lng': 1},
        'toCoordinates': {'lat': 2, 'lng': 2},
      }),
    ];
    const config = ApiConfig(baseUrl: 'http://localhost:8000');
    final catalog = TripMappers(config).toCatalog(
      cities: cities,
      connections: connections,
    );
    expect(
      catalog.cityNamed('London')?.imageUrl,
      'http://localhost:8000/assets/cities/london.svg',
    );
  });
}
