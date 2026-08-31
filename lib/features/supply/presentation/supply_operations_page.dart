import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:bonilla_portal/features/supply/domain/supply_operation.dart';
import 'package:bonilla_portal/features/supply/presentation/supply_providers.dart';
import 'package:bonilla_portal/core/utils/my_colors.dart';

class SupplyOperationsPage extends ConsumerStatefulWidget {
  const SupplyOperationsPage({super.key, this.history = false});

  final bool history;

  @override
  ConsumerState<SupplyOperationsPage> createState() =>
      _SupplyOperationsPageState();
}

class _SupplyOperationsPageState extends ConsumerState<SupplyOperationsPage> {
  final _search = TextEditingController();
  int _tab = 0;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    ref.read(supplyRefreshProvider.notifier).state++;
    await ref.read(supplyOperationsProvider.future);
  }

  @override
  Widget build(BuildContext context) {
    final operations = ref.watch(supplyOperationsProvider);
    return Scaffold(
      backgroundColor: MyColors.screenBackground,
      appBar: AppBar(
        toolbarHeight: 68,
        backgroundColor: MyColors.secondyColor,
        title: Text(
          widget.history ? 'Historial' : 'Mis abastecimientos',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: operations.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _ErrorState(
          message: error.toString(),
          onRetry: _refresh,
        ),
        data: (items) =>
            widget.history ? _history(items) : _operations(items),
      ),
    );
  }

  Widget _operations(List<SupplyOperation> all) {
    final active = all
        .where((item) => !item.isFinished && item.status != 'planned')
        .toList();
    final planned =
        all.where((item) => item.status == 'planned').toList();
    final visible = _filter(_tab == 0 ? active : planned);
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
        children: [
          TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Buscar código o planta',
              hintStyle: const TextStyle(fontSize: 15),
              prefixIcon: Icon(
                Icons.search,
                size: 23,
                color: MyColors.secondyColor,
              ),
              filled: true,
              fillColor: MyColors.screenBackground,
              border: _searchBorder(),
              enabledBorder: _searchBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _TabChip(
                label: 'Activas',
                count: active.length,
                selected: _tab == 0,
                onTap: () => setState(() => _tab = 0),
              ),
              const SizedBox(width: 8),
              _TabChip(
                label: 'Planificadas',
                count: planned.length,
                selected: _tab == 1,
                onTap: () => setState(() => _tab = 1),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (visible.isEmpty)
            const _EmptyState(
              icon: Icons.inventory_2_outlined,
              message: 'No hay abastecimientos para mostrar.',
            )
          else
            ...visible.map(
              (operation) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _OperationCard(operation: operation),
              ),
            ),
        ],
      ),
    );
  }

  Widget _history(List<SupplyOperation> all) {
    final visible = _filter(all.where((item) => item.isFinished).toList());
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
        children: [
          if (visible.isEmpty)
            const _EmptyState(
              icon: Icons.history,
              message: 'Aún no tienes operaciones finalizadas.',
            )
          else
            ...visible.map(
              (operation) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _HistoryCard(operation: operation),
              ),
            ),
        ],
      ),
    );
  }

  List<SupplyOperation> _filter(List<SupplyOperation> items) {
    final query = _search.text.trim().toLowerCase();
    if (query.isEmpty) return items;
    return items.where((item) {
      return item.code.toLowerCase().contains(query) ||
          item.plantName.toLowerCase().contains(query) ||
          item.destination.toLowerCase().contains(query);
    }).toList();
  }

  OutlineInputBorder _searchBorder() => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xffd5dde6)),
      );
}

class _TabChip extends StatelessWidget {
  const _TabChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: selected ? MyColors.primarycolor : Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected ? MyColors.primarycolor : MyColors.outline,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: selected ? Colors.white : const Color(0xff27364a),
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              const SizedBox(width: 6),
              CircleAvatar(
                radius: 11,
                backgroundColor: selected
                    ? MyColors.secondyColor
                    : MyColors.outline,
                    //  ? const Color(0xff235da0)
                    // : const Color(0xffedf1f5),
                child: Text(
                  '$count',
                  style: TextStyle(
                    color: selected ? Colors.white : const Color(0xff53647b),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

class _OperationCard extends StatelessWidget {
  const _OperationCard({required this.operation});

  final SupplyOperation operation;

  @override
  Widget build(BuildContext context) => _Card(
        onTap: () => _open(context, operation),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CardHeader(operation: operation),
            const SizedBox(height: 7),
            _PlantTitle(operation: operation),
            const SizedBox(height: 6),
            Text(operation.origin,
                style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xff53647b),
                    fontWeight: FontWeight.w500)),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.schedule,
                    size: 20, color: MyColors.secondyColorOpacity),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    _date(operation.scheduledDeparture),
                    style: const TextStyle(
                        fontSize: 14, color: Color(0xff53647b), fontWeight: FontWeight.w500),
                  ),
                ),
                if (operation.vehicle.isNotEmpty) ...[
                  Icon(Icons.local_shipping_outlined,
                      size: 20, color: MyColors.secondyColorOpacity),
                  const SizedBox(width: 7),
                  Text(operation.vehicle,
                      style: const TextStyle(
                          fontSize: 14, color: Color(0xff53647b), fontWeight: FontWeight.w600)),
                ],
              ],
            ),
            if (operation.material.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(operation.material,
                  style: const TextStyle(
                      fontSize: 14, color: Color(0xff53647b), fontWeight: FontWeight.w500)),
            ],
          ],
        ),
      );
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.operation});

  final SupplyOperation operation;

  @override
  Widget build(BuildContext context) => _Card(
        onTap: () => _open(context, operation),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CardHeader(operation: operation),
            const SizedBox(height: 7),
            _PlantTitle(operation: operation),
            const SizedBox(height: 7),
            Text(operation.origin,
                style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xff53647b),
                    fontWeight: FontWeight.w500)),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.schedule,
                    size: 19, color: MyColors.secondyColorOpacity),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Inicio: ${_date(operation.startedAt ?? _firstTransition(operation))}',
                    style: const TextStyle(
                        fontSize: 13, color: Color(0xff53647b), fontWeight: FontWeight.w500),
                  ),
                ),
                Icon(Icons.schedule,
                    size: 19, color: MyColors.secondyColorOpacity),
                const SizedBox(width: 6),
                Text(
                  'Fin: ${_date(operation.finishedAt ?? _lastTransition(operation))}',
                  style: const TextStyle(
                      fontSize: 13, color: Color(0xff53647b), fontWeight: FontWeight.w500),
                ),
              ],
            ),
            if (operation.vehicle.isNotEmpty ||
                operation.material.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                [operation.vehicle, operation.material]
                    .where((value) => value.isNotEmpty)
                    .join(' · '),
                style:
                    const TextStyle(fontSize: 13, color: Color(0xff53647b), fontWeight: FontWeight.w500),
              ),
            ],
          ],
        ),
      );
}

class _CardHeader extends StatelessWidget {
  const _CardHeader({required this.operation});

  final SupplyOperation operation;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Text(operation.code,
              style: TextStyle(
                fontSize: 14,
                color: MyColors.secondyColor,
                fontWeight: FontWeight.w700,
              )),
          const SizedBox(width: 8),
          _StatusChip(operation.status),
          const Spacer(),
          Icon(Icons.chevron_right, size: 27, color: MyColors.secondyColor),
        ],
      );
}

class _PlantTitle extends StatelessWidget {
  const _PlantTitle({required this.operation});

  final SupplyOperation operation;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(Icons.factory_outlined,
              size: 22, color: MyColors.secondyColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              operation.plantName.isNotEmpty
                  ? operation.plantName
                  : operation.destination,
              style:
                  TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: MyColors.secondyColor),
            ),
          ),
        ],
      );
}

class _StatusChip extends StatelessWidget {
  const _StatusChip(this.status);

  final String status;

  @override
  Widget build(BuildContext context) {
    final completed = status == 'completed';
    final cancelled = status == 'cancelled';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: completed
            ? const Color(0xffd8f3e3)
            : cancelled
                ? const Color(0xffedf0f4)
                : const Color(0xffdff4ff),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        supplyStatusLabel(status),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: completed
              ? const Color(0xff17824d)
              : cancelled
                  ? const Color(0xff53647b)
                  : MyColors.secondyColor,
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
        borderRadius: BorderRadius.circular(15),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(15),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: MyColors.outline),
              borderRadius: BorderRadius.circular(15),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0d000000),
                  blurRadius: 10,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: child,
          ),
        ),
      );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 90),
        child: Column(
          children: [
            Icon(icon, size: 58, color: MyColors.secondyColorOpacity),
            const SizedBox(height: 14),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color.fromARGB(255, 119, 123, 83),
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                )),
          ],
        ),
      );
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_outlined,
                  size: 50, color: Color(0xff53647b)),
              const SizedBox(height: 12),
              Text(message.replaceFirst('Exception: ', ''),
                  textAlign: TextAlign.center),
              const SizedBox(height: 14),
              OutlinedButton(
                  onPressed: onRetry, child: const Text('Reintentar')),
            ],
          ),
        ),
      );
}

void _open(BuildContext context, SupplyOperation operation) {
  Navigator.pushNamed(context, 'supply/detail', arguments: operation.id);
}

String _date(DateTime? value) => value == null
    ? 'No informado'
    : DateFormat("EEE d · HH:mm", 'es').format(value.toLocal());

DateTime? _firstTransition(SupplyOperation operation) {
  for (final transition in operation.transitions) {
    if (transition.occurredAt != null) return transition.occurredAt;
  }
  return null;
}

DateTime? _lastTransition(SupplyOperation operation) {
  for (final transition in operation.transitions.reversed) {
    if (transition.occurredAt != null) return transition.occurredAt;
  }
  return null;
}
