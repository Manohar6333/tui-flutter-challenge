import '../algorithms/dijkstra.dart';
import '../entities/flight_connection.dart';
import '../entities/route_result.dart';

final class FindCheapestRoute {
  const FindCheapestRoute(this._algorithm);
  final Dijkstra _algorithm;
  RouteResult? call(
    List<FlightConnection> connections,
    String from,
    String to,
  ) => _algorithm.find(connections, from, to);
}
