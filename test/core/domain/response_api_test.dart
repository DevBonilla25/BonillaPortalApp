import 'package:bonilla_portal/core/domain/response_api.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('extrae los datos de una respuesta exitosa', () {
    final response = readResponse({
      'success': true,
      'message': 'Reclamo creado con éxito.',
      'data': {'transferenciaId': 34440},
    });

    expect(response.message, 'Reclamo creado con éxito.');
    expect(response.data['transferenciaId'], 34440);
  });

  test('conserva el mensaje y código enviados por el backend', () {
    expect(
      () => readResponse({
        'success': false,
        'message': 'El pallet no está disponible.',
        'code': 'PALLET_NOT_AVAILABLE',
      }),
      throwsA(
        isA<ApiException>()
            .having(
              (error) => error.message,
              'message',
              'El pallet no está disponible.',
            )
            .having((error) => error.code, 'code', 'PALLET_NOT_AVAILABLE'),
      ),
    );
  });

  test('acepta temporalmente una lista directa del backend', () {
    final response = readResponse([
      {'id': 1},
    ]);

    expect(response.success, isTrue);
    expect(response.data, isA<List<dynamic>>());
  });
}
