import 'dart:io';

class DeliveryConfirmation {
  const DeliveryConfirmation({
    required this.ticketId,
    required this.type,
    this.photo,
    this.photos = const [],
    this.receiverName,
    this.receiverIdentification,
    this.observation,
    this.noveltyReasonId,
    this.description,
    this.latitude,
    this.longitude,
    this.accuracy,
  });

  final String ticketId;
  final String type;
  final File? photo;
  final List<File> photos;
  final String? receiverName;
  final String? receiverIdentification;
  final String? observation;
  final String? noveltyReasonId;
  final String? description;
  final double? latitude;
  final double? longitude;
  final double? accuracy;

  bool get hasPhoto => photo != null || photos.isNotEmpty;
}
