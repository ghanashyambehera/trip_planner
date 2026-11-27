import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trip_planner/injection.dart';
import 'package:trip_planner/presentation/theme/app_theme.dart';
import 'package:trip_planner/presentation/trip_planner/bloc/trip_planner_event.dart';
import 'package:trip_planner/presentation/trip_planner/pages/trip_planner_page.dart';

class TripPlannerApp extends StatelessWidget {
  const TripPlannerApp({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Trip Planner',
      theme: buildAppTheme(),
      home: BlocProvider(
        create: (_) =>
            dependencies.createTripPlannerBloc()..add(const CatalogRequested()),
        child: const TripPlannerPage(),
      ),
    );
  }
}
