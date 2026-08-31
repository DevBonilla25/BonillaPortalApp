import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/core/widgets/connection_error_state.dart';
import 'package:bonilla_portal/features/logistics/domain/delivery_route.dart';
import 'package:bonilla_portal/features/logistics/presentation/delivery_routes_providers.dart';

class DeliveryRoutesListPage extends ConsumerWidget {
  const DeliveryRoutesListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routes = ref.watch(deliveryRoutesProvider);
    return Scaffold(
      backgroundColor: MyColors.screenBackground,
      appBar: AppBar(title: const Text('Rutas de reparto')),
      body: routes.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ConnectionErrorState(
          message: error.toString().replaceFirst('Exception: ', ''),
          onRetry: () => ref.invalidate(deliveryRoutesProvider),
        ),
        data: (items) => RefreshIndicator(
          onRefresh: () async => ref.refresh(deliveryRoutesProvider.future),
          child: items.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(height: MediaQuery.sizeOf(context).height * .3),
                    Center(
                      child: Text(
                        'No tienes rutas asignadas',
                        style: TextStyle(color: MyColors.secondyColorOpacity),
                      ),
                    ),
                  ],
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (context, index) => _RouteCard(
                    route: items[index],
                    onTap: () async {
                      await Navigator.pushNamed(
                        context,
                        'logistics/route/detail',
                        arguments: items[index],
                      );
                      ref.invalidate(deliveryRoutesProvider);
                    },
                  ),
                ),
        ),
      ),
    );
  }
}

class _RouteCard extends StatelessWidget {
  const _RouteCard({required this.route, required this.onTap});
  final DeliveryRoute route;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              border: Border.all(color: MyColors.outline),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.local_shipping_outlined,
                      color: MyColors.secondyColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        route.code.isEmpty ? 'Ruta #${route.id}' : route.code,
                        style: TextStyle(
                          color: MyColors.secondyColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: MyColors.secondyColorOpacity,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  route.status.label,
                  style: TextStyle(
                    color: MyColors.primarycolor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${route.tickets.length} tickets${route.vehicle.isEmpty ? '' : ' · ${route.vehicle}'}',
                  style: TextStyle(color: MyColors.secondyColorOpacity),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
