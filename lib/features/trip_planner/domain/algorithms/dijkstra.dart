import 'package:collection/collection.dart';

import '../entities/flight_connection.dart';
import '../entities/price.dart';
import '../entities/route_result.dart';

final class Dijkstra {
  const Dijkstra();

  /// Returns null for unknown/unreachable cities; a known same-city trip costs zero.
  RouteResult? find(
    List<FlightConnection> connections,
    String source,
    String destination,
  ) {
    final graph = <String, List<FlightConnection>>{};
    for (final flight in connections) {
      graph.putIfAbsent(flight.from, () => []).add(flight);
      graph.putIfAbsent(flight.to, () => []);
    }
    if (!graph.containsKey(source) || !graph.containsKey(destination)) {
      return null;
    }

    // Sorting makes equal-cost choices reproducible across shuffled datasets.
    for (final flights in graph.values) {
      flights.sort((a, b) {
        final byCity = a.to.compareTo(b.to);
        if (byCity != 0) return byCity;
        final byPrice = a.price.compareTo(b.price);
        if (byPrice != 0) return byPrice;
        final aPoints = [
          a.departure.latitude,
          a.departure.longitude,
          a.arrival.latitude,
          a.arrival.longitude,
        ];
        final bPoints = [
          b.departure.latitude,
          b.departure.longitude,
          b.arrival.latitude,
          b.arrival.longitude,
        ];
        for (var i = 0; i < aPoints.length; i++) {
          final order = aPoints[i].compareTo(bPoints[i]);
          if (order != 0) return order;
        }
        return 0;
      });
    }
    final distances = <String, Price>{source: Price.zero};
    final predecessor = <String, FlightConnection>{};
    final queue = HeapPriorityQueue<({String city, Price cost})>((a, b) {
      final byCost = a.cost.compareTo(b.cost);
      return byCost != 0 ? byCost : a.city.compareTo(b.city);
    });
    queue.add((city: source, cost: Price.zero));
    while (queue.isNotEmpty) {
      final current = queue.removeFirst();
      if (current.cost != distances[current.city]) continue;
      if (current.city == destination) {
        final reversed = <FlightConnection>[];
        var city = destination;
        while (city != source) {
          final leg = predecessor[city]!;
          reversed.add(leg);
          city = leg.from;
        }
        return RouteResult(
          departure: source,
          destination: destination,
          legs: reversed.reversed,
          totalPrice: current.cost,
        );
      }
      for (final flight in graph[current.city]!) {
        final candidate = current.cost + flight.price;
        final known = distances[flight.to];
        if (known == null || candidate.compareTo(known) < 0) {
          distances[flight.to] = candidate;
          predecessor[flight.to] = flight;
          queue.add((city: flight.to, cost: candidate));
        }
      }
    }
    return null;
  }
}
