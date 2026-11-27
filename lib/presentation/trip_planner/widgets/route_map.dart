import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_planner/domain/entities/trip_route.dart';
import 'package:trip_planner/presentation/theme/app_theme.dart';

class RouteMap extends StatefulWidget {
  const RouteMap({super.key, required this.route});

  final TripRoute? route;

  @override
  State<RouteMap> createState() => _RouteMapState();
}

class _RouteMapState extends State<RouteMap> {
  final MapController _controller = MapController();

  @override
  void didUpdateWidget(covariant RouteMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) => _fitToRoute());
  }

  void _fitToRoute() {
    final points = _points;
    if (!mounted || points.length < 2) {
      return;
    }
    try {
      _controller.fitCamera(
        CameraFit.coordinates(
          coordinates: points,
          padding: const EdgeInsets.all(36),
        ),
      );
    } catch (_) {
      // The controller is not ready in some widget tests.
    }
  }

  List<LatLng> get _points {
    final route = widget.route;
    if (route == null || route.legs.isEmpty) {
      return const [];
    }
    return [
      LatLng(route.legs.first.fromPoint.latitude, route.legs.first.fromPoint.longitude),
      ...route.legs.map(
        (leg) => LatLng(leg.toPoint.latitude, leg.toPoint.longitude),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final points = _points;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 240,
        child: FlutterMap(
          mapController: _controller,
          options: MapOptions(
            initialCenter: points.isEmpty
                ? const LatLng(48.8566, 2.3522)
                : points.first,
            initialZoom: 4,
            onMapReady: _fitToRoute,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.tui.mobility.trip_planner',
            ),
            if (points.length >= 2)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: points,
                    color: AppColors.cyan,
                    strokeWidth: 4,
                  ),
                ],
              ),
            if (points.isNotEmpty)
              MarkerLayer(
                markers: [
                  for (final point in points)
                    Marker(
                      point: point,
                      width: 28,
                      height: 28,
                      child: const Icon(
                        Icons.location_on,
                        color: AppColors.navy,
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
