import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bonilla_portal/core/location/logistics_location_service.dart';
import 'package:bonilla_portal/features/logistics/data/delivery_routes_repository.dart';
import 'package:bonilla_portal/features/logistics/data/pickup_orders_repository.dart';
import 'package:bonilla_portal/features/logistics/domain/delivery_route.dart';
import 'package:bonilla_portal/features/logistics/domain/pickup_order.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_providers.dart';

final deliveryRoutesRepositoryProvider=Provider<DeliveryRoutesRepository>((ref)=>DeliveryRoutesRepository(dio:ref.watch(logisticsDioProvider)));
final pickupOrdersRepositoryProvider=Provider<PickupOrdersRepository>((ref)=>PickupOrdersRepository(dio:ref.watch(logisticsDioProvider)));
final logisticsLocationServiceProvider=Provider<LogisticsLocationService>((ref)=>const LogisticsLocationService());
final deliveryRoutesRefreshProvider=StateProvider<int>((ref)=>0);
final deliveryRoutesProvider=FutureProvider.autoDispose<List<DeliveryRoute>>((ref){ref.watch(deliveryRoutesRefreshProvider);return ref.watch(deliveryRoutesRepositoryProvider).getRoutes();});
final deliveryRouteProvider=FutureProvider.autoDispose.family<DeliveryRoute,String>((ref,id){ref.watch(deliveryRoutesRefreshProvider);return ref.watch(deliveryRoutesRepositoryProvider).getRoute(id);});
final pickupOrdersProvider=FutureProvider.autoDispose<List<PickupOrder>>((ref){ref.watch(deliveryRoutesRefreshProvider);return ref.watch(pickupOrdersRepositoryProvider).getOrders();});
final pickupOrderProvider=FutureProvider.autoDispose.family<PickupOrder,String>((ref,id){ref.watch(deliveryRoutesRefreshProvider);return ref.watch(pickupOrdersRepositoryProvider).getOrder(id);});
final deliveryRouteSubmittingProvider=StateProvider.autoDispose.family<bool,String>((ref,id)=>false);
