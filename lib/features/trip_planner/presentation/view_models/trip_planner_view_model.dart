import 'package:flutter/foundation.dart';

import '../../domain/entities/city.dart';
import '../../domain/entities/route_result.dart';
import '../../domain/entities/trip_data.dart';
import '../../domain/use_cases/find_cheapest_route.dart';
import '../../domain/use_cases/load_trip_data.dart';

enum TripStatus { initial, loading, ready, empty, error }

final class TripPlannerViewModel extends ChangeNotifier {
  TripPlannerViewModel(this._loadData, this._findRoute);
  final LoadTripData _loadData;
  final FindCheapestRoute _findRoute;

  TripStatus _status = TripStatus.initial;
  TripData? _data;
  List<String> _cities = const [];
  String? _departure, _destination, _error;
  RouteResult? _result;
  bool _searched = false, _disposed = false;
  int _generation = 0;

  TripStatus get status => _status;
  List<String> get cities => _cities;
  List<City> get destinations => _data?.cities ?? const [];
  String? get departure => _departure;
  String? get destination => _destination;
  String? get error => _error;
  RouteResult? get result => _result;
  bool get noRoute => _searched && _result == null;
  bool get canSearch =>
      _status == TripStatus.ready && _departure != null && _destination != null;

  Future<void> load() async {
    if (_disposed) return;
    final generation = ++_generation;
    _status = TripStatus.loading;
    _error = null;
    _departure = null;
    _destination = null;
    _invalidateRoute();
    notifyListeners();
    try {
      final data = await _loadData();
      if (_disposed || generation != _generation) return;
      _data = data;
      _cities = List.unmodifiable(data.selectableCities);
      _status = _cities.isEmpty ? TripStatus.empty : TripStatus.ready;
    } catch (_) {
      if (_disposed || generation != _generation) return;
      _error = 'Unable to load trip data. Check the API server and try again.';
      _status = TripStatus.error;
    }
    if (!_disposed && generation == _generation) notifyListeners();
  }

  void selectDeparture(String? value) {
    if (_disposed ||
        _status != TripStatus.ready ||
        (value != null && !_cities.contains(value)) ||
        _departure == value) {
      return;
    }
    _departure = value;
    _invalidateRoute();
    notifyListeners();
  }

  void selectDestination(String? value) {
    if (_disposed ||
        _status != TripStatus.ready ||
        (value != null && !_cities.contains(value)) ||
        _destination == value) {
      return;
    }
    _destination = value;
    _invalidateRoute();
    notifyListeners();
  }

  void search() {
    if (_disposed || !canSearch) return;
    _result = _findRoute(_data!.connections, _departure!, _destination!);
    _searched = true;
    notifyListeners();
  }

  void _invalidateRoute() {
    _result = null;
    _searched = false;
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    super.dispose();
  }
}
