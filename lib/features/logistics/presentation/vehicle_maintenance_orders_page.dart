import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/utils/my_colors.dart';
import '../data/vehicle_maintenance_order_repository.dart';
import '../domain/vehicle_maintenance_order.dart';
import 'vehicle_maintenance_order_page.dart';
import 'widgets/maintenance_order_panel.dart';

class VehicleMaintenanceOrdersPage extends ConsumerStatefulWidget {
  const VehicleMaintenanceOrdersPage({super.key});

  static const routeName = 'logistics/maintenance-order';

  @override
  ConsumerState<VehicleMaintenanceOrdersPage> createState() =>
      _VehicleMaintenanceOrdersPageState();
}

class _VehicleMaintenanceOrdersPageState
    extends ConsumerState<VehicleMaintenanceOrdersPage> {
  final _orders = <VehicleMaintenanceOrder>[];
  int? _cursor;
  int _request = 0;
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;
  String? _moreError;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load({bool more = false}) async {
    if (!mounted || (more && (_loading || _loadingMore || _cursor == null))) {
      return;
    }
    final request = ++_request;
    final beforeId = more ? _cursor : null;
    setState(() {
      _loading = !more;
      _loadingMore = more;
      _error = null;
      _moreError = null;
    });
    try {
      final page = await ref
          .read(vehicleMaintenanceOrderRepositoryProvider)
          .list(beforeId: beforeId);
      if (!mounted || request != _request) return;
      setState(() {
        if (!more) _orders.clear();
        final ids = _orders.map((order) => order.id).toSet();
        _orders.addAll(page.orders.where((order) => ids.add(order.id)));
        _cursor = page.nextBeforeId == beforeId ? null : page.nextBeforeId;
      });
    } catch (error) {
      if (!mounted || request != _request) return;
      final message = error is VehicleMaintenanceOrderError
          ? error.message
          : 'No se pudieron cargar las órdenes de mantenimiento.';
      setState(() {
        if (more) {
          _moreError = message;
        } else {
          _error = message;
        }
      });
    } finally {
      if (mounted && request == _request) {
        setState(() {
          _loading = false;
          _loadingMore = false;
        });
      }
    }
  }

  Future<void> _generate() async {
    var registered = false;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) =>
            VehicleMaintenanceOrderPage(onRegistered: () => registered = true),
      ),
    );
    if (mounted && registered) await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyColors.screenBackground,
      appBar: AppBar(
        title: const Text('Mis órdenes'),
        actions: [
          TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).appBarTheme.foregroundColor,
            ),
            onPressed: _generate,
            icon: const Icon(Icons.add),
            label: const Text('Generar'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            if (_loading && _orders.isEmpty)
              const Center(child: CircularProgressIndicator()),
            if (_error != null) ...[
              MaintenanceOrderPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    MaintenanceOrderHeading(
                      icon: Icons.cloud_off_outlined,
                      title: 'No se pudo cargar la lista',
                      subtitle: _error!,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: _load,
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            ],
            if (!_loading && _error == null && _orders.isEmpty)
              const MaintenanceOrderPanel(
                child: MaintenanceOrderHeading(
                  icon: Icons.assignment_outlined,
                  title: 'Aún no tienes órdenes de mantenimiento.',
                  subtitle:
                      'Usa Generar para registrar el mantenimiento de tu unidad.',
                ),
              ),
            for (final order in _orders) _OrderCard(order: order),
            if (_moreError != null) Text(_moreError!),
            if (_loadingMore)
              const Center(child: CircularProgressIndicator())
            else if (_cursor != null && !_loading && _error == null)
              OutlinedButton(
                onPressed: () => _load(more: true),
                child: Text(
                  _moreError == null ? 'Cargar más' : 'Reintentar carga',
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final VehicleMaintenanceOrder order;

  @override
  Widget build(BuildContext context) {
    final date = order.requestDate;
    final colors = Theme.of(context).colorScheme;
    final dateLabel = date == null
        ? null
        : DateFormat('dd/MM/yyyy HH:mm').format(date);
    return MaintenanceOrderPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MaintenanceOrderHeading(
            icon: Icons.build_outlined,
            title: order.folio,
            subtitle: dateLabel,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                avatar: const Icon(Icons.local_shipping_outlined, size: 16),
                label: Text('Placa: ${order.plate}'),
                side: BorderSide(color: MyColors.outline),
              ),
              Chip(
                label: Text('Estado: ${order.stateLabel}'),
                backgroundColor: colors.secondaryContainer,
                labelStyle: TextStyle(color: colors.onSecondaryContainer),
                side: BorderSide.none,
              ),
            ],
          ),
          Divider(height: 20, color: MyColors.outline),
          Text(
            order.description,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
