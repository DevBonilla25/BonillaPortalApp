import 'package:bonilla_portal/features/logistics/data/delivery_routes_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('obtiene tasks desde el detalle oficial de la ruta', () async {
    String? requestedPath;
    final dio = Dio(BaseOptions(
      baseUrl: 'https://test.local',
      validateStatus: (_) => true,
    ));
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        requestedPath = options.path;
        handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: {
            'data': {
              'id': 7,
              'status': 'in_progress',
              'tasks': [
                {
                  'id': 'p1',
                  'type': 'pickup',
                  'sequence': 1,
                  'pickup_order': {'id': 20, 'status': 'assigned'},
                },
              ],
            },
          },
        ));
      },
    ));

    final route = await DeliveryRoutesRepository(dio: dio).getRoute('7');

    expect(requestedPath, '/api/v1/delivery-routes/7');
    expect(route.tasks.single.pickup?.id, '20');
  });
}
