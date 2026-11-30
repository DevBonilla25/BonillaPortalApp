import 'dart:math';
import 'dart:typed_data';

import 'package:bonilla_portal/features/logistics/data/maintenance_order_photo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;

void main() {
  test('conserva PNG y JPEG que ya cumplen el límite', () {
    final photo = image.Image(width: 8, height: 8);
    final png = image.encodePng(photo);
    final jpg = image.encodeJpg(photo);
    expect(prepareMaintenancePhoto(png), (bytes: png, extension: 'png'));
    expect(prepareMaintenancePhoto(jpg), (bytes: jpg, extension: 'jpg'));
  });

  test('reduce un PNG de más de 3 MiB y genera un JPEG legible', () {
    final random = Random(42);
    final photo = image.Image(width: 1100, height: 1100);
    for (final pixel in photo) {
      pixel.setRgb(
        random.nextInt(256),
        random.nextInt(256),
        random.nextInt(256),
      );
    }
    final source = image.encodePng(photo);
    expect(source.lengthInBytes, greaterThan(maintenancePhotoMaxBytes));

    final result = prepareMaintenancePhoto(source)!;
    expect(result.extension, 'jpg');
    expect(
      result.bytes.lengthInBytes,
      lessThanOrEqualTo(maintenancePhotoMaxBytes),
    );
    expect(image.decodeJpg(result.bytes), isNotNull);
  });

  test('rechaza archivos que no son imágenes compatibles', () {
    expect(prepareMaintenancePhoto(Uint8List.fromList([1, 2, 3, 4])), isNull);
  });
}
