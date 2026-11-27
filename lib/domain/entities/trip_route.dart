import 'package:equatable/equatable.dart';
import 'package:trip_planner/domain/entities/route_leg.dart';

class TripRoute extends Equatable {
  const TripRoute({
    required this.legs,
    required this.totalPrice,
  });

  final List<RouteLeg> legs;
  final double totalPrice;

  List<String> get citySequence {
    if (legs.isEmpty) {
      return const [];
    }
    return [legs.first.from, ...legs.map((leg) => leg.to)];
  }

  @override
  List<Object?> get props => [legs, totalPrice];
}
