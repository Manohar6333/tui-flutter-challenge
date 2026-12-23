import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;

import '../features/trip_planner/presentation/view_models/trip_planner_view_model.dart';
import '../features/trip_planner/presentation/views/trip_planner_view.dart';
import 'dependencies.dart';

class TripPlannerApp extends StatelessWidget {
  const TripPlannerApp({super.key});

  @override
  Widget build(BuildContext context) => Provider<http.Client>(
    create: (_) => http.Client(),
    dispose: (_, client) => client.close(),
    child: ChangeNotifierProvider<TripPlannerViewModel>(
      create: (context) =>
          createTripPlanner(context.read<http.Client>())..load(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Trip Planner',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0076A8)),
          scaffoldBackgroundColor: const Color(0xFFF5F8FA),
          inputDecorationTheme: const InputDecorationTheme(
            border: OutlineInputBorder(),
          ),
        ),
        home: const TripPlannerView(),
      ),
    ),
  );
}
