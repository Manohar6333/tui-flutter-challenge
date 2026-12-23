import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tui_trip_planner/core/network/api_client.dart';
import 'package:tui_trip_planner/features/trip_planner/data/data_sources/trip_remote_data_source.dart';
import 'package:tui_trip_planner/features/trip_planner/data/repositories/trip_repository_impl.dart';

const connection = {
  'from': 'Alpha',
  'to': 'Beta',
  'price': 12.35,
  'coordinates': {
    'from': {'lat': 1, 'long': 2},
    'to': {'lat': 3, 'long': 4},
  },
};
const cities = {
  'cities': [
    {'name': 'Alpha', 'imageUrl': '/assets/cities/default.svg'},
    {'name': 'Beta', 'imageUrl': '/assets/cities/beta.svg'},
  ],
};
TripRepositoryImpl repository(
  http.Client client, {
  Duration timeout = const Duration(seconds: 1),
}) => TripRepositoryImpl(
  TripRemoteDataSource(
    ApiClient(client, Uri.parse('http://example.test:8000'), timeout: timeout),
  ),
);

void main() {
  test('parses independent data and resolves image URLs', () async {
    final repo = repository(
      MockClient(
        (request) async => http.Response(
          jsonEncode(
            request.url.path == '/connections'
                ? {
                    'connections': [connection],
                  }
                : cities,
          ),
          200,
        ),
      ),
    );
    final result = await repo.load();
    expect(result.selectableCities, ['Alpha', 'Beta']);
    expect(result.connections.single.price.toString(), '12.35');
    expect(result.connections.single.arrival.longitude, 4);
    expect(
      result.cities.first.imageUrl.toString(),
      'http://example.test:8000/assets/cities/default.svg',
    );
  });
  test('rejects malformed JSON, missing fields, negative prices, invalid coordinates', () async {
    for (final invalid in [
      'bad json',
      '{"connections":[{}]}',
      jsonEncode({
        'connections': [
          {...connection, 'price': -1},
        ],
      }),
      jsonEncode({
        'connections': [
          {
            ...connection,
            'coordinates': {
              'from': {'lat': 200, 'long': 0},
              'to': {'lat': 0, 'long': 0},
            },
          },
        ],
      }),
    ]) {
      final repo = repository(
        MockClient(
          (request) async => http.Response(
            request.url.path == '/connections' ? invalid : jsonEncode(cities),
            200,
          ),
        ),
      );
      await expectLater(repo.load(), throwsA(isA<Exception>()));
    }
  });
  test('rejects non-success response', () async {
    final repo = repository(
      MockClient((_) async => http.Response('down', 503)),
    );
    await expectLater(repo.load(), throwsA(isA<ApiException>()));
  });
  test('network timeout produces an API error', () async {
    final repo = repository(
      MockClient((_) => Completer<http.Response>().future),
      timeout: const Duration(milliseconds: 10),
    );
    await expectLater(repo.load(), throwsA(isA<ApiException>()));
  });
  test('empty API arrays are valid', () async {
    final repo = repository(
      MockClient(
        (request) async => http.Response(
          request.url.path == '/connections'
              ? '{"connections":[]}'
              : '{"cities":[]}',
          200,
        ),
      ),
    );
    expect((await repo.load()).selectableCities, isEmpty);
  });
}
