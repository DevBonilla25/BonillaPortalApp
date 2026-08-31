import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/features/logistics/presentation/logistics_providers.dart';
import 'package:bonilla_portal/features/supply/data/supply_repository.dart';
import 'package:bonilla_portal/features/supply/domain/supply_operation.dart';

final supplyRepositoryProvider = Provider<SupplyRepository>((ref) =>
    SupplyRepository(dio: ref.watch(logisticsDioProvider)));

final supplyRefreshProvider = StateProvider<int>((ref) => 0);

final supplyOperationsProvider = FutureProvider<List<SupplyOperation>>((ref) {
  ref.watch(supplyRefreshProvider);
  return ref.watch(supplyRepositoryProvider).getOperations();
});

final supplyOperationProvider =
    FutureProvider.family<SupplyOperation, String>((ref, id) {
  ref.watch(supplyRefreshProvider);
  return ref.watch(supplyRepositoryProvider).getOperation(id);
});
