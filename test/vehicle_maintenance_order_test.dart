import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:bonilla_portal/core/navigation/app_drawer.dart';
import 'package:bonilla_portal/features/logistics/data/vehicle_maintenance_order_repository.dart';
import 'package:bonilla_portal/features/logistics/presentation/vehicle_maintenance_order_page.dart';
import 'package:bonilla_portal/features/logistics/presentation/vehicle_maintenance_orders_page.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MaintenanceOrderAdapter implements HttpClientAdapter {
  int assignedId = 15;
  int optionsStatus = 200;
  final statuses = <int>[];
  final posts = <String>[];
  final contentTypes = <String>[];
  final cursors = <int?>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    expect(options.headers['Authorization'], 'Bearer driver-token');
    expect(options.headers['Accept'], 'application/json');
    final isGet = options.method == 'GET';
    if (isGet && options.path == '/api/v1/driver/maintenance-orders') {
      final cursor = options.queryParameters['before_id'] as int?;
      expect(options.queryParameters, cursor == null ? {} : {'before_id': 20});
      cursors.add(cursor);
      final id = cursor != null ? 10 : (posts.isEmpty ? 20 : 456);
      return ResponseBody.fromString(
        jsonEncode({
          'orders': [
            {
              'id': id,
              'folio': id == 456 ? 'MNT-001' : 'Orden $id',
              'state': 'reported',
              'request_date': '2026-11-30 15:20:00',
              'plate': 'RBA9791',
              'description': 'Mantenimiento preventivo',
            },
          ],
          'next_before_id': cursor == null && posts.isEmpty ? 20 : null,
        }),
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    expect(
      options.path,
      isGet
          ? '/api/v1/driver/maintenance-orders/options'
          : '/api/v1/driver/maintenance-orders',
    );
    if (!isGet) {
      contentTypes.add(options.contentType!);
      posts.add(
        latin1.decode(await requestStream!.expand((bytes) => bytes).toList()),
      );
    }
    final status = isGet ? optionsStatus : statuses.removeAt(0);
    final data = switch (status) {
      200 when isGet => {
        'vehicle': {
          'id': assignedId,
          'code': 'Unidad $assignedId',
          'plate': 'RBA9791',
        },
        'systems': [
          {'id': 19, 'name': 'Llantas'},
        ],
      },
      200 => {'id': 456, 'folio': 'MNT-001', 'state': 'reported'},
      503 => {'code': 'odoo_unavailable', 'message': 'Odoo no disponible'},
      _ when isGet => {'message': 'No hay vínculo con Odoo'},
      _ => {'code': 'assignment_rejected', 'message': 'Asignación rechazada'},
    };
    return ResponseBody.fromString(
      jsonEncode(data),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

VehicleMaintenanceOrderRepository _repository(
  _MaintenanceOrderAdapter adapter,
) {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://test.invalid',
      validateStatus: (_) => true,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer driver-token',
        'Content-Type': 'application/json',
      },
    ),
  )..httpClientAdapter = adapter;
  addTearDown(dio.close);
  return VehicleMaintenanceOrderRepository(dio);
}

String _field(String body, String name) => RegExp(
  'name="${RegExp.escape(name)}"\\r\\n\\r\\n([^\\r\\n]+)',
).firstMatch(body)!.group(1)!;

void main() {
  testWidgets('abre Mis órdenes desde el menú, pagina y refresca al crear', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'logistics_user': jsonEncode({'id': 31}),
    });
    tester.view.physicalSize = const Size(1200, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final adapter = _MaintenanceOrderAdapter()..statuses.add(200);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          vehicleMaintenanceOrderRepositoryProvider.overrideWithValue(
            _repository(adapter),
          ),
        ],
        child: MaterialApp(
          home: Scaffold(
            appBar: AppBar(),
            drawer: AppDrawer(user: null, onLogout: () {}),
          ),
          routes: {
            VehicleMaintenanceOrdersPage.routeName: (_) =>
                const VehicleMaintenanceOrdersPage(),
          },
        ),
      ),
    );
    Future<void> tap(Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tap(find.byIcon(Icons.menu));
    await tap(find.text('Órdenes de mantenimiento'));
    expect(find.text('Mis órdenes'), findsOneWidget);
    expect(find.byType(VehicleMaintenanceOrderPage), findsNothing);
    expect(find.text('Orden 20'), findsOneWidget);
    expect(find.text('Estado: Reportada'), findsOneWidget);
    await tap(find.text('Cargar más'));
    expect(adapter.cursors, [null, 20]);
    expect(find.text('Orden 10'), findsOneWidget);
    expect(find.text('Cargar más'), findsNothing);

    await tap(find.text('Generar'));
    expect(find.byType(VehicleMaintenanceOrderPage), findsOneWidget);
    expect(find.text('Descripción del mantenimiento'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Revisión');
    await tester.enterText(find.byType(TextFormField).last, '0');
    await tap(find.text('Confirmo que esta es la unidad de la orden'));
    await tap(find.text('Enviar orden'));
    expect(find.text('Folio: MNT-001'), findsOneWidget);
    expect(adapter.cursors, [null, 20]);
    await tap(find.byType(BackButton));
    expect(adapter.cursors, [null, 20, null]);
    expect(find.text('Mis órdenes'), findsOneWidget);
    expect(find.text('MNT-001'), findsOneWidget);
  });

  test('carga opciones y conserva el mensaje si no hay vínculo', () async {
    final adapter = _MaintenanceOrderAdapter();
    final repository = _repository(adapter);
    final options = await repository.options();
    expect(options['vehicle']['id'], 15);
    expect(options['systems'].single['name'], 'Llantas');
    adapter.optionsStatus = 422;
    await expectLater(
      repository.options(),
      throwsA(
        isA<VehicleMaintenanceOrderError>().having(
          (error) => error.message,
          'message',
          'No hay vínculo con Odoo',
        ),
      ),
    );
  });

  test('envía multipart con boundary, índices y tipo de cada foto', () async {
    final adapter = _MaintenanceOrderAdapter()..statuses.add(200);
    final repository = _repository(adapter);
    final directory = await Directory.systemTemp.createTemp();
    addTearDown(() => directory.delete(recursive: true));
    final photo = await File(
      '${directory.path}/foto.png',
    ).writeAsBytes([137, 80, 78, 71]);
    expect(
      await repository.submit({
        'uuid': 'test-uuid',
        'vehicle': {'id': 15},
        'description': 'Ruido',
        'odometer': '12.5',
        'systems': [19, 15],
        'photos': [photo.path],
      }),
      'MNT-001',
    );
    final body = adapter.posts.single;
    final boundary = adapter.contentTypes.single.split('boundary=').last;
    expect(body, contains('--$boundary'));
    expect(_field(body, 'system_ids[0]'), '19');
    expect(_field(body, 'system_ids[1]'), '15');
    expect(body, contains('name="photos[0]"; filename="foto.png"'));
    expect(body.toLowerCase(), contains('content-type: image/png'));
    expect(_field(body, 'odometer'), '12.5');
  });

  testWidgets('valida, restaura el envío original y cambia UUID tras rechazo', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'logistics_user': jsonEncode({'id': 31}),
    });
    tester.view.physicalSize = const Size(1200, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final adapter = _MaintenanceOrderAdapter()
      ..statuses.addAll([503, 422, 200]);
    final repository = _repository(adapter);
    Future<void> open() async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            vehicleMaintenanceOrderRepositoryProvider.overrideWithValue(
              repository,
            ),
          ],
          child: const MaterialApp(home: VehicleMaintenanceOrderPage()),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tap(String label) async {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    const confirmation = 'Confirmo que esta es la unidad de la orden';
    await open();
    expect(find.text('Unidad 15 · RBA9791'), findsOneWidget);
    await tap(confirmation);
    await tap('Enviar orden');
    expect(find.text('Ingresa una descripción.'), findsOneWidget);
    expect(
      find.text('Ingresa un odómetro entre 0 y 1 000 000 000.'),
      findsOneWidget,
    );
    expect(adapter.posts, isEmpty);
    await tester.enterText(find.byType(TextFormField).first, '  Ruido  ');
    await tester.enterText(find.byType(TextFormField).last, '0');
    await tap('Llantas');
    await tap('Enviar orden');
    expect(find.text('Odoo no disponible'), findsOneWidget);
    final first = adapter.posts.single;
    final uuid = _field(first, 'report_uuid');
    expect(
      uuid,
      matches(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ),
      ),
    );
    expect(_field(first, 'odometer'), '0');
    expect(_field(first, 'description'), 'Ruido');
    expect(first, isNot(contains('photos[')));

    await tester.pumpWidget(const SizedBox.shrink());
    adapter.assignedId = 20;
    await open();
    expect(find.text('Unidad 15 · RBA9791'), findsOneWidget);
    await tap(confirmation);
    await tap('Reintentar envío');
    final retry = adapter.posts[1];
    for (final name in [
      'report_uuid',
      'vehicle_id',
      'odometer',
      'description',
      'system_ids[0]',
    ]) {
      expect(_field(retry, name), _field(first, name));
    }
    expect(find.textContaining('Asignación rechazada'), findsOneWidget);
    await tap('Recargar');
    expect(find.text('Unidad 20 · RBA9791'), findsOneWidget);
    await tap(confirmation);
    await tap('Enviar orden');
    expect(_field(adapter.posts.last, 'vehicle_id'), '20');
    expect(_field(adapter.posts.last, 'report_uuid'), isNot(uuid));
    expect(find.text('Orden registrada'), findsOneWidget);
    expect(find.text('Folio: MNT-001'), findsOneWidget);
    expect(await VehicleMaintenanceOrderDraftStore('31').read(), isNull);
    await tap('Iniciar otra orden');
    expect(find.text('Unidad 20 · RBA9791'), findsOneWidget);
  });
}
