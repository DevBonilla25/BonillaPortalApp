class LogisticsEvidence {
  const LogisticsEvidence({
    this.id,
    this.type,
    this.url,
    this.localPath,
    this.receiverName,
    this.receiverIdentification,
    this.observation,
    this.createdAt,
  });

  final String? id;
  final String? type;
  final String? url;
  final String? localPath;
  final String? receiverName;
  final String? receiverIdentification;
  final String? observation;
  final DateTime? createdAt;

  factory LogisticsEvidence.fromJson(Map<String, dynamic> json) {
    return LogisticsEvidence(
      id: _toString(json['id']),
      type: _toString(json['type'] ?? json['tipo']),
      url: _toString(json['url'] ??
          json['photo_url'] ??
          json['fileUrl'] ??
          json['file_url']),
      localPath: _toString(json['localPath'] ?? json['local_path']),
      receiverName: _toString(json['receiverName'] ??
          json['received_by_name'] ??
          json['receiver_name'] ??
          json['received_by'] ??
          json['receptor']),
      receiverIdentification: _toString(json['receiverIdentification'] ??
          json['received_by_identification'] ??
          json['receiver_identification'] ??
          json['identification'] ??
          json['identificacion']),
      observation:
          _toString(json['observation'] ?? json['description']),
      createdAt: _toDate(json['createdAt'] ?? json['created_at']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'url': url,
        'localPath': localPath,
        'receiverName': receiverName,
        'receiverIdentification': receiverIdentification,
        'observation': observation,
        'createdAt': createdAt?.toIso8601String(),
      };

  static String? _toString(dynamic value) {
    if (value == null) return null;
    return value.toString();
  }

  static DateTime? _toDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value.toLocal();
    return DateTime.tryParse(value.toString())?.toLocal();
  }
}
