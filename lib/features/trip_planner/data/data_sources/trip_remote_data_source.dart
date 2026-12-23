import '../../../../core/network/api_client.dart';
import '../models/trip_dtos.dart';

final class TripRemoteDataSource {
  const TripRemoteDataSource(this._api);
  final ApiClient _api;
  Uri get baseUrl => _api.baseUrl;

  Future<List<ConnectionDto>> connections() async {
    final json = await _api.getObject('/connections');
    return arrayOf(
      json['connections'],
      'connections',
    ).map(ConnectionDto.fromJson).toList();
  }

  Future<List<CityDto>> cities() async {
    final json = await _api.getObject('/cities');
    return arrayOf(json['cities'], 'cities').map(CityDto.fromJson).toList();
  }
}
