import '../../domain/entities/city.dart';
import '../../domain/entities/flight_connection.dart';
import '../../domain/entities/price.dart';

Map<String, dynamic> objectOf(Object? value, String field) {
  if (value is! Map<String, dynamic>) {
    throw FormatException('$field must be an object');
  }
  return value;
}

List<dynamic> arrayOf(Object? value, String field) {
  if (value is! List<dynamic>) throw FormatException('$field must be an array');
  return value;
}

String textOf(Object? value, String field) {
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('$field must be a non-empty string');
  }
  return value;
}

num numberOf(Object? value, String field) {
  if (value is! num || !value.isFinite) {
    throw FormatException('$field must be a finite number');
  }
  return value;
}

final class ConnectionDto {
  const ConnectionDto({
    required this.from,
    required this.to,
    required this.price,
    required this.fromLat,
    required this.fromLong,
    required this.toLat,
    required this.toLong,
  });
  final String from, to;
  final num price;
  final double fromLat, fromLong, toLat, toLong;

  factory ConnectionDto.fromJson(Object? value) {
    final json = objectOf(value, 'connection');
    final coordinates = objectOf(json['coordinates'], 'coordinates');
    final departure = objectOf(coordinates['from'], 'coordinates.from');
    final arrival = objectOf(coordinates['to'], 'coordinates.to');
    return ConnectionDto(
      from: textOf(json['from'], 'from'),
      to: textOf(json['to'], 'to'),
      price: numberOf(json['price'], 'price'),
      fromLat: numberOf(departure['lat'], 'from.lat').toDouble(),
      fromLong: numberOf(departure['long'], 'from.long').toDouble(),
      toLat: numberOf(arrival['lat'], 'to.lat').toDouble(),
      toLong: numberOf(arrival['long'], 'to.long').toDouble(),
    );
  }

  FlightConnection toEntity() => FlightConnection(
    from: from,
    to: to,
    price: Price.fromNum(price),
    departure: GeoPoint(fromLat, fromLong),
    arrival: GeoPoint(toLat, toLong),
  );
}

final class CityDto {
  const CityDto(this.name, this.imagePath);
  final String name, imagePath;
  factory CityDto.fromJson(Object? value) {
    final json = objectOf(value, 'city');
    return CityDto(
      textOf(json['name'], 'name'),
      textOf(json['imageUrl'], 'imageUrl'),
    );
  }
  City toEntity(Uri baseUrl) {
    final url = baseUrl.resolve(imagePath);
    if (!['http', 'https'].contains(url.scheme) || url.host.isEmpty) {
      throw const FormatException('Invalid city image URL');
    }
    return City(name: name, imageUrl: url);
  }
}
