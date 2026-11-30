import 'dart:typed_data';

import 'package:image/image.dart' as image;

const maintenancePhotoMaxBytes = 3 * 1024 * 1024;

typedef MaintenancePhoto = ({Uint8List bytes, String extension});

/// Runs outside the UI isolate when called from the draft store.
MaintenancePhoto? prepareMaintenancePhoto(Uint8List source) {
  if (source.lengthInBytes < 8) return null;
  final image.Decoder? decoder;
  final image.Image? decoded;
  try {
    decoder = image.findDecoderForData(source);
    decoded = decoder?.decode(source, frame: 0);
  } catch (_) {
    return null;
  }
  if (decoded == null) return null;

  if (source.lengthInBytes <= maintenancePhotoMaxBytes) {
    if (decoder is image.JpegDecoder) return (bytes: source, extension: 'jpg');
    if (decoder is image.PngDecoder) return (bytes: source, extension: 'png');
  }

  var photo = image.bakeOrientation(decoded);
  int longestSide() => photo.width > photo.height ? photo.width : photo.height;
  void resize(int limit) {
    photo = image.copyResize(
      photo,
      width: photo.width >= photo.height ? limit : null,
      height: photo.height > photo.width ? limit : null,
      interpolation: image.Interpolation.average,
    );
  }

  if (longestSide() > 2400) resize(2400);
  while (true) {
    for (final quality in [88, 75, 60]) {
      final bytes = image.encodeJpg(photo, quality: quality);
      if (bytes.lengthInBytes <= maintenancePhotoMaxBytes) {
        return (bytes: bytes, extension: 'jpg');
      }
    }
    final limit = longestSide() * 3 ~/ 4;
    if (limit < 1) return null;
    resize(limit);
  }
}
