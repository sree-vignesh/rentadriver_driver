/// Utility to safely convert dynamic values to double
double toDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) {
    return double.tryParse(value) ?? 0.0;
  }
  return 0.0;
}

/// Utility to safely convert dynamic values to String with a fallback
String toStringSafe(dynamic value, [String fallback = '']) {
  if (value == null) return fallback;
  return value.toString();
}

/// Utility to safely convert dynamic values to DateTime
DateTime toDateTime(dynamic value) {
  if (value == null) return DateTime.fromMillisecondsSinceEpoch(0);
  if (value is DateTime) return value;
  if (value is String) {
    return DateTime.tryParse(value) ?? DateTime.fromMillisecondsSinceEpoch(0);
  }
  return DateTime.fromMillisecondsSinceEpoch(0);
}
