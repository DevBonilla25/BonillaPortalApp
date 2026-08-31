import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bonilla_portal/features/logistics/data/delivery_routes_repository.dart';
import 'package:bonilla_portal/features/logistics/data/pickup_orders_repository.dart';
import 'package:bonilla_portal/features/logistics/domain/delivery_route.dart';
import 'package:bonilla_portal/features/logistics/domain/pickup_order.dart';

void main() {
  group('rutas con tareas mixtas', () {
    test('ordena entregas y retiros por sequence y calcula progreso', () {
      final route = DeliveryRoute.fromJson({
        'id': 7,
        'status': 'in_progress',
        'tasks': [
          {
            'id': 'p1',
            'type': 'pickup',
            'sequence': 2,
            'pickup': {
              'id': 20,
              'status': 'assigned',
              'customer_name': 'Proveedor',
            },
          },
          {
            'id': 'd1',
            'type': 'delivery',
            'sequence': 1,
            'ticket': {
              'id': 10,
              'status': 'delivered',
              'customer_name': 'Cliente',
            },
          },
        ],
      });
      expect(route.tasks.map((e) => e.sequence), [1, 2]);
      expect(route.deliveryCount, 1);
      expect(route.pickupCount, 1);
      expect(route.completedTasks, 1);
      expect(route.nextPendingTask?.id, 'p1');
      expect(route.nextAction, DeliveryRouteAction.startReturn);
    });
    test('mantiene compatibilidad con tickets heredados', () {
      final route = DeliveryRoute.fromJson({
        'id': 1,
        'status': 'planned',
        'tickets': [
          {
            'sequence': 1,
            'ticket': {'id': 10, 'status': 'dispatched'},
          },
        ],
      });
      expect(route.tasks.single.type, DeliveryRouteTaskType.delivery);
      expect(route.nextPendingTask?.ticket?.id, '10');
    });
  });
  test('entregas returning permiten iniciar retorno', () {
    final route = DeliveryRoute.fromJson({
      'id': 8,
      'status': 'in_progress',
      'tasks': [
        {
          'id': 'd1',
          'type': 'delivery',
          'sequence': 1,
          'ticket': {'id': 10, 'status': 'returning'},
        },
      ],
    });
    expect(route.nextPendingTask, isNull);
    expect(route.nextAction, DeliveryRouteAction.startReturn);
  });
  group('acciones de ruta', () {
    test('inicio no forma parte de eventos ordinarios', () {
      expect(actionForRouteStatus(DeliveryRouteStatus.planned), isNull);
      expect(
        actionForRouteStatus(DeliveryRouteStatus.inProgress),
        DeliveryRouteAction.startReturn,
      );
      expect(
        actionForRouteStatus(DeliveryRouteStatus.returningToWarehouse),
        DeliveryRouteAction.arriveWarehouse,
      );
      expect(
        actionForRouteStatus(DeliveryRouteStatus.atWarehouse),
        DeliveryRouteAction.complete,
      );
    });
  });
  group('inicio idempotente', () {
    test('usa driver/routes/start y acepta la ruta activa devuelta', () async {
      String? path;
      final dio = Dio(
        BaseOptions(baseUrl: 'https://test.local', validateStatus: (_) => true),
      );
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            path = options.path;
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'data': {'id': 9, 'status': 'in_progress'},
                },
              ),
            );
          },
        ),
      );
      final route = await DeliveryRoutesRepository(dio: dio).startRoute();
      expect(path, '/api/v1/driver/routes/start');
      expect(route.id, '9');
      expect(route.status, DeliveryRouteStatus.inProgress);
    });
  });
  group('flujo de retiro', () {
    test('calcula la siguiente accion', () {
      expect(
        PickupOrder.fromJson({'id': 1, 'status': 'assigned'}).nextAction,
        'start_trip',
      );
      expect(
        PickupOrder.fromJson({'id': 1, 'status': 'en_route'}).nextAction,
        'arrive_pickup',
      );
      expect(
        PickupOrder.fromJson({'id': 1, 'status': 'loading'}).nextAction,
        'complete_pickup',
      );
      expect(
        PickupOrder.fromJson({
          'id': 1,
          'status': 'transporting_to_warehouse',
        }).isCompleted,
        isTrue,
      );
    });
    test('envia evento multipart con action y local_event_id', () async {
      FormData? sent;
      final dio = Dio(
        BaseOptions(baseUrl: 'https://test.local', validateStatus: (_) => true),
      );
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            sent = options.data as FormData;
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'data': {
                    'pickup_order': {'id': 1, 'status': 'en_route'},
                  },
                },
              ),
            );
          },
        ),
      );
      final updated = await PickupOrdersRepository(
        dio: dio,
      ).registerEvent(pickupId: '1', action: 'start_trip');
      expect(updated.status, 'en_route');
      expect(updated.nextAction, 'arrive_pickup');
      final fields = {for (final field in sent!.fields) field.key: field.value};
      expect(fields['action'], 'start_trip');
      expect(fields['local_event_id'], isNotEmpty);
    });
  });
}
