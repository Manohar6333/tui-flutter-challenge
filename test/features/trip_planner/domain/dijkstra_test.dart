import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/algorithms/dijkstra.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/flight_connection.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/price.dart';

FlightConnection edge(String from, String to, num price) => FlightConnection(
  from: from,
  to: to,
  price: Price.fromNum(price),
  departure: GeoPoint(12, 34),
  arrival: GeoPoint(23, 45),
);

void main() {
  const algorithm = Dijkstra();
  test('indirect route beats direct and preserves exact ordered legs', () {
    final first = edge('A', 'X', 0.1);
    final second = edge('X', 'B', 0.2);
    final result = algorithm.find(
      [edge('A', 'B', 0.31), first, second],
      'A',
      'B',
    )!;
    expect(result.legs, [first, second]);
    expect(result.totalPrice.toString(), '0.3');
  });
  test('direct route beats indirect', () {
    final direct = edge('Home', 'Island', 5);
    expect(
      algorithm
          .find(
            [direct, edge('Home', 'Hub', 4), edge('Hub', 'Island', 6)],
            'Home',
            'Island',
          )!
          .legs,
      [direct],
    );
  });
  test('handles cycles, parallel edges, zero prices and multiple stops', () {
    final cheap = edge('A', 'B', 1);
    final free = edge('B', 'C', 0);
    final last = edge('C', 'D', 2);
    final result = algorithm.find(
      [
        edge('A', 'B', 9),
        cheap,
        free,
        edge('C', 'B', 0),
        last,
        edge('A', 'D', 10),
      ],
      'A',
      'D',
    )!;
    expect(result.legs, [cheap, free, last]);
    expect(result.totalPrice.toString(), '3');
  });
  test('does not invent reverse connections or connect isolated cities', () {
    final edges = [edge('A', 'B', 1), edge('C', 'D', 2)];
    expect(algorithm.find(edges, 'B', 'A'), isNull);
    expect(algorithm.find(edges, 'A', 'D'), isNull);
    expect(algorithm.find(edges, 'Missing', 'A'), isNull);
    expect(algorithm.find([], 'A', 'A'), isNull);
    expect(algorithm.find(edges, 'B', 'B')!.legs, isEmpty);
    expect(algorithm.find(edges, 'B', 'B')!.totalPrice.toString(), '0');
  });
  test('equal-cost results are deterministic', () {
    final data = [
      edge('A', 'C', 1),
      edge('C', 'D', 1),
      edge('A', 'B', 1),
      edge('B', 'D', 1),
    ];
    expect(algorithm.find(data, 'A', 'D')!.legs.first.to, 'B');
    expect(
      algorithm.find(data.reversed.toList(), 'A', 'D')!.legs.first.to,
      'B',
    );
  });
  test('price and coordinate invariants', () {
    expect(() => Price.fromNum(-1), throwsArgumentError);
    expect(() => Price.fromNum(double.infinity), throwsArgumentError);
    expect(() => GeoPoint(91, 0), throwsArgumentError);
    expect((Price.fromNum(0.001) + Price.fromNum(0.009)).toString(), '0.01');
    expect(Price.fromNum(1e-7).toString(), '0.0000001');
  });
  test('large linear graph uses all dynamically supplied cities', () {
    final data = List.generate(
      1500,
      (i) => edge('Node $i', 'Node ${i + 1}', 1),
    );
    final result = algorithm.find(data, 'Node 0', 'Node 1500')!;
    expect(result.legs.length, 1500);
    expect(result.totalPrice.toString(), '1500');
  });
  test('random graphs match an independent all-pairs shortest-path oracle', () {
    final random = Random(19);
    const unreachable = 100000;
    for (var trial = 0; trial < 200; trial++) {
      final size = 2 + random.nextInt(12);
      final names = List.generate(size, (i) => 'City $i');
      final edges = <FlightConnection>[];
      final costs = List.generate(
        size,
        (i) => List.generate(size, (j) => i == j ? 0 : unreachable),
      );
      for (var i = 0; i < size; i++) {
        edges.add(edge(names[i], names[i], 0));
        for (var j = 0; j < size; j++) {
          if (random.nextBool() && random.nextBool()) {
            final price = random.nextInt(100);
            edges.add(edge(names[i], names[j], price));
            costs[i][j] = min(costs[i][j], price);
          }
        }
      }
      // Floyd-Warshall is an independent reference algorithm for small graphs.
      for (var k = 0; k < size; k++) {
        for (var i = 0; i < size; i++) {
          for (var j = 0; j < size; j++) {
            costs[i][j] = min(costs[i][j], costs[i][k] + costs[k][j]);
          }
        }
      }
      for (var i = 0; i < size; i++) {
        for (var j = 0; j < size; j++) {
          final result = algorithm.find(edges, names[i], names[j]);
          expect(
            result?.totalPrice.toString(),
            costs[i][j] == unreachable ? isNull : costs[i][j].toString(),
            reason: 'dataset $trial, ${names[i]} to ${names[j]}',
          );
          if (result != null) {
            var city = names[i];
            var total = Price.zero;
            for (final leg in result.legs) {
              expect(leg.from, city);
              city = leg.to;
              total += leg.price;
            }
            expect(city, names[j]);
            expect(total, result.totalPrice);
          }
        }
      }
    }
  });
}
