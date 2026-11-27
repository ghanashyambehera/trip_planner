import 'package:trip_planner/core/error/exceptions.dart';
import 'package:trip_planner/core/network/dio_client.dart';
import 'package:trip_planner/data/models/city_dto.dart';
import 'package:trip_planner/data/models/connection_dto.dart';
import 'package:trip_planner/data/models/json_readers.dart';

abstract class TripRemoteDataSource {
  Future<List<ConnectionDto>> fetchConnections();

  Future<List<CityDto>> fetchCities();

  Future<void> fetchHealth();
}

class TripRemoteDataSourceImpl implements TripRemoteDataSource {
  TripRemoteDataSourceImpl(this._client);

  final DioClient _client;

  @override
  Future<List<ConnectionDto>> fetchConnections() async {
    final response = await _client.getConnections();
    try {
      final items = extractList(response.data, const ['connections']);
      return items
          .map(
            (item) => ConnectionDto.fromJson(
              asJsonMap(item, context: 'connection'),
            ),
          )
          .toList();
    } on AppException {
      rethrow;
    } catch (error) {
      throw ParseException('Could not parse /connections: $error');
    }
  }

  @override
  Future<List<CityDto>> fetchCities() async {
    final response = await _client.getCities();
    try {
      final items = extractList(response.data, const ['cities']);
      return items
          .map((item) => CityDto.fromJson(asJsonMap(item, context: 'city')))
          .toList();
    } on AppException {
      rethrow;
    } catch (error) {
      throw ParseException('Could not parse /cities: $error');
    }
  }

  @override
  Future<void> fetchHealth() async {
    await _client.getHealth();
  }
}
