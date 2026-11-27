import 'package:equatable/equatable.dart';
import 'package:trip_planner/domain/entities/geo_point.dart';

class Connection extends Equatable {
  const Connection({
    required this.from,
    required this.to,
    required this.price,
    required this.fromPoint,
    required this.toPoint,
  });

  final String from;
  final String to;
  final double price;
  final GeoPoint fromPoint;
  final GeoPoint toPoint;

  @override
  List<Object?> get props => [from, to, price, fromPoint, toPoint];
}
