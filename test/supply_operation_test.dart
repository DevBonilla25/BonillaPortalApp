import 'package:flutter_test/flutter_test.dart';

import 'package:bonilla_portal/features/supply/domain/supply_operation.dart';

void main() {
  group('SupplyOperation', () {
    test('mapea operación y detecta la guía obligatoria', () {
      final operation = SupplyOperation.fromJson({
        'id': 14,
        'code': 'ABS-014',
        'status': 'loaded',
        'origin': {'name': 'Bodega Central'},
        'plant': {
          'name': 'Holcim',
          'address': 'Panamericana Sur',
        },
        'attachments': [
          {
            'id': 8,
            'file_name': 'guia.jpg',
            'collection_name': 'plant_exit_document',
          },
        ],
      });

      expect(operation.id, '14');
      expect(operation.code, 'ABS-014');
      expect(operation.origin, 'Bodega Central');
      expect(operation.plantName, 'Holcim');
      expect(operation.destination, 'Panamericana Sur');
      expect(operation.hasPlantExitDocument, isTrue);
      expect(operation.nextAction?.key, 'start_return');
    });

    test('una operación cargada sin guía mantiene el requisito pendiente', () {
      final operation = SupplyOperation.fromJson({
        'id': 2,
        'status': 'loaded',
        'attachments': [],
      });

      expect(operation.hasPlantExitDocument, isFalse);
      expect(operation.nextAction?.label, 'Iniciar retorno');
    });

    test('completada y cancelada no tienen una siguiente acción', () {
      for (final status in ['completed', 'cancelled']) {
        final operation =
            SupplyOperation.fromJson({'id': status, 'status': status});
        expect(operation.isFinished, isTrue);
        expect(operation.nextAction, isNull);
      }
    });
  });

  test('las transiciones usan las acciones definidas por Laravel', () {
    const expected = {
      'planned': 'start_trip',
      'traveling_to_plant': 'arrive_plant',
      'arrived_at_plant': 'start_queue',
      'in_queue': 'enter_plant',
      'entered_plant': 'start_loading',
      'loading': 'finish_loading',
      'loaded': 'start_return',
      'returning_to_origin': 'arrive_origin',
      'arrived_at_origin': 'start_unloading',
      'unloading': 'finish_unloading',
    };

    for (final entry in expected.entries) {
      expect(SupplyAction.forStatus(entry.key)?.key, entry.value);
    }
  });
}
