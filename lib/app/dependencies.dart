import 'package:http/http.dart' as http;

import '../core/config/api_config.dart';
import '../core/network/api_client.dart';
import '../features/trip_planner/data/data_sources/trip_remote_data_source.dart';
import '../features/trip_planner/data/repositories/trip_repository_impl.dart';
import '../features/trip_planner/domain/algorithms/dijkstra.dart';
import '../features/trip_planner/domain/use_cases/find_cheapest_route.dart';
import '../features/trip_planner/domain/use_cases/load_trip_data.dart';
import '../features/trip_planner/presentation/view_models/trip_planner_view_model.dart';

TripPlannerViewModel createTripPlanner(http.Client client) =>
    TripPlannerViewModel(
      LoadTripData(
        TripRepositoryImpl(
          TripRemoteDataSource(ApiClient(client, ApiConfig.baseUrl)),
        ),
      ),
      const FindCheapestRoute(Dijkstra()),
    );
