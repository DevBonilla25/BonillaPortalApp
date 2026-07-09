class LogisticsNoveltyReason {
  const LogisticsNoveltyReason({
    required this.id,
    required this.name,
    this.requiresPhoto = false,
  });

  final String id;
  final String name;
  final bool requiresPhoto;

  factory LogisticsNoveltyReason.fromJson(Map<String, dynamic> json) {
    final id = json['id'] ?? json['value'] ?? json['novelty_reason_id'];
    final name = json['name'] ?? json['descripcion'];
    return LogisticsNoveltyReason(
      id: id?.toString() ?? '',
      name: name?.toString() ?? '',
      requiresPhoto: _toBool(json['requires_photo'] ?? json['requiresPhoto']),
    );
  }

  static bool _toBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    final text = value?.toString().toLowerCase();
    return text == 'true' || text == '1' || text == 'yes';
  }
}
