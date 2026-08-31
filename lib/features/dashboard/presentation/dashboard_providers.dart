import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bonilla_portal/core/domain/user.dart';
import 'package:bonilla_portal/features/logistics/domain/delivery_route.dart';
import 'package:bonilla_portal/features/logistics/domain/logistics_ticket.dart';
import 'package:bonilla_portal/features/logistics/domain/pickup_order.dart';
import 'package:bonilla_portal/features/logistics/presentation/delivery_routes_providers.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_providers.dart';

class DashboardJourneyData {
  const DashboardJourneyData({required this.tickets,required this.routes,required this.pickupOrders});
  final List<LogisticsTicket> tickets; final List<DeliveryRoute> routes; final List<PickupOrder> pickupOrders;
  DeliveryRoute? get currentRoute {for(final route in routes){if(route.status==DeliveryRouteStatus.inProgress||route.status==DeliveryRouteStatus.returningToWarehouse||route.status==DeliveryRouteStatus.atWarehouse)return route;}return null;}
  List<LogisticsTicket> get assignedTickets=>tickets.where((ticket)=>!const {'dispatched','in_route','at_destination','unloading','delivered','delivery_failed','returning','arrived_back','cancelled'}.contains(ticket.status)).toList();
  List<LogisticsTicket> get readyTickets=>tickets.where((ticket)=>ticket.status=='dispatched').toList();
  List<PickupOrder> get readyPickups=>pickupOrders.where((pickup)=>!pickup.isCompleted).toList();
  String get readyVehicle {for(final ticket in readyTickets){if((ticket.vehicle??'').isNotEmpty)return ticket.vehicle!;}return '';}
  int get pickups=>currentRoute?.pickupCount??readyPickups.length;
  int get inRoute=>currentRoute?.tasks.where((task)=>task.type==DeliveryRouteTaskType.delivery&&!task.isCompleted).length??readyTickets.length;
  bool get canStartRoute=>currentRoute==null&&(readyTickets.isNotEmpty||readyPickups.isNotEmpty);
}
final dashboardSessionUserProvider=FutureProvider<User>((ref)=>ref.watch(logisticsSessionUserProvider.future));
final dashboardJourneyProvider=FutureProvider<DashboardJourneyData>((ref) async {ref.watch(logisticsTicketsRefreshSignalProvider);ref.watch(deliveryRoutesRefreshProvider);final user=await ref.watch(logisticsSessionUserProvider.future);if((user.id??'').isEmpty)return const DashboardJourneyData(tickets:[],routes:[],pickupOrders:[]);final tickets=await ref.watch(logisticsRepositoryProvider).getAssignedTickets(userId:user.id??'',role:user.rol??'',page:1,pageSize:100);final pickups=await ref.watch(pickupOrdersRepositoryProvider).getOrders();final repository=ref.watch(deliveryRoutesRepositoryProvider);final routes=await repository.getRoutes();for(var index=0;index<routes.length;index++){final route=routes[index];if(route.status==DeliveryRouteStatus.inProgress||route.status==DeliveryRouteStatus.returningToWarehouse||route.status==DeliveryRouteStatus.atWarehouse){routes[index]=await repository.getRoute(route.id);break;}}return DashboardJourneyData(tickets:tickets,routes:routes,pickupOrders:pickups);});
final dashboardTicketsProvider=FutureProvider<List<LogisticsTicket>>((ref) async =>(await ref.watch(dashboardJourneyProvider.future)).tickets);
