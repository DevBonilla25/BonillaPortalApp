class LogisticsLocation {
  const LogisticsLocation({
    this.latitude,
    this.longitude,
    this.accuracy,
    this.capturedAt,
  });

  final double? latitude;
  final double? longitude;
  final double? accuracy;
  final DateTime? capturedAt;

  factory LogisticsLocation.fromJson(Map<String, dynamic> json) {
    return LogisticsLocation(
      latitude: _toDouble(json['latitude'] ?? json['lat']),
      longitude: _toDouble(json['longitude'] ?? json['lng']),
      accuracy: _toDouble(json['accuracy']),
      capturedAt: _toDate(json['capturedAt'] ?? json['captured_at']),
    );
  }

  Map<String, dynamic> toJson() => {
        'latitude': latitude,
        'longitude': longitude,
        'accuracy': accuracy,
        'capturedAt': capturedAt?.toIso8601String(),
      };

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  static DateTime? _toDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value.toLocal();
    return DateTime.tryParse(value.toString())?.toLocal();
  }
}
