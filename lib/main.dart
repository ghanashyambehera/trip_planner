import 'package:flutter/material.dart';
import 'package:trip_planner/app.dart';
import 'package:trip_planner/injection.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(TripPlannerApp(dependencies: AppDependencies()));
}
