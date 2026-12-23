/// Exact decimal arithmetic for non-negative API prices, with no assumed currency.
final class Price implements Comparable<Price> {
  Price._(this._units, this._scale);
  final BigInt _units;
  final int _scale;

  static final zero = Price._(BigInt.zero, 0);

  factory Price.fromNum(num value) {
    if (!value.isFinite || value < 0) {
      throw ArgumentError.value(
        value,
        'price',
        'Must be finite and non-negative',
      );
    }
    final parts = value.toString().toLowerCase().split('e');
    final mantissa = parts.first.replaceFirst('-', '');
    final decimal = mantissa.split('.');
    final exponent = parts.length == 2 ? int.parse(parts.last) : 0;
    final scale = (decimal.length == 2 ? decimal.last.length : 0) - exponent;
    return _normalize(BigInt.parse(decimal.join()), scale);
  }

  static Price _normalize(BigInt units, int scale) {
    final ten = BigInt.from(10);
    if (scale < 0) {
      units *= ten.pow(-scale);
      scale = 0;
    }
    if (units == BigInt.zero) return zero;
    while (scale > 0 && units.remainder(ten) == BigInt.zero) {
      units ~/= ten;
      scale--;
    }
    return Price._(units, scale);
  }

  BigInt _atScale(int scale) => _units * BigInt.from(10).pow(scale - _scale);

  Price operator +(Price other) {
    final scale = _scale > other._scale ? _scale : other._scale;
    return _normalize(_atScale(scale) + other._atScale(scale), scale);
  }

  @override
  int compareTo(Price other) {
    final scale = _scale > other._scale ? _scale : other._scale;
    return _atScale(scale).compareTo(other._atScale(scale));
  }

  @override
  bool operator ==(Object other) =>
      other is Price && _units == other._units && _scale == other._scale;

  @override
  int get hashCode => Object.hash(_units, _scale);

  @override
  String toString() {
    final digits = _units.toString().padLeft(_scale + 1, '0');
    if (_scale == 0) return digits;
    final split = digits.length - _scale;
    return '${digits.substring(0, split)}.${digits.substring(split)}';
  }
}
