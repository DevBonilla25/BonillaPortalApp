import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/core/widgets/connection_error_state.dart';
import 'package:bonilla_portal/features/logistics/domain/pickup_order.dart';
import 'package:bonilla_portal/features/logistics/presentation/delivery_routes_providers.dart';

class PickupOrderDetailPage extends ConsumerStatefulWidget {
  const PickupOrderDetailPage({super.key});
  @override
  ConsumerState<PickupOrderDetailPage> createState() => _State();
}

class _State extends ConsumerState<PickupOrderDetailPage> {
  final notes = TextEditingController();
  final photos = <String>[];
  bool saving = false;
  PickupOrder? updatedOrder;
  @override
  void dispose() {
    notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final arguments = ModalRoute.of(context)?.settings.arguments;
    final seed = arguments is Map
        ? arguments['pickup_order'] as PickupOrder?
        : arguments as PickupOrder?;
    final allowsAction =
        arguments is! Map || arguments['requires_driver_action'] != false;
    if (seed == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Orden de retiro')),
        body: const Center(child: Text('No se encontro el retiro.')),
      );
    }
    final async = ref.watch(pickupOrderProvider(seed.id));
    return Scaffold(
      backgroundColor: MyColors.screenBackground,
      appBar: AppBar(
        title: Text(seed.code.isEmpty ? 'Orden de retiro' : seed.code),
      ),
      body: async.when(
        loading: () => _body(updatedOrder ?? seed, allowsAction),
        error: (e, _) => updatedOrder != null
            ? _body(updatedOrder!, allowsAction)
            : ConnectionErrorState(
                message: e.toString().replaceFirst('Exception: ', ''),
                onRetry: () => ref.invalidate(pickupOrderProvider(seed.id)),
              ),
        data: (remote) => _body(updatedOrder ?? remote, allowsAction),
      ),
    );
  }

  Widget _body(PickupOrder order, bool allowsAction) {
    final action = allowsAction ? order.nextAction : null;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _summary(order),
              const SizedBox(height: 12),
              Text(
                'PROGRESO DEL RETIRO',
                style: TextStyle(
                  color: MyColors.secondyColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              _flow(order),
              if (allowsAction) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: notes,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Notas de la actividad',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Fotografias (${photos.length}/10)',
                        style: TextStyle(
                          color: MyColors.secondyColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: photos.length >= 10
                          ? null
                          : () => _pick(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt_outlined),
                    ),
                    IconButton(
                      onPressed: photos.length >= 10 ? null : _gallery,
                      icon: const Icon(Icons.photo_library_outlined),
                    ),
                  ],
                ),
                if (photos.isNotEmpty)
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                    itemCount: photos.length,
                    itemBuilder: (context, index) => Stack(
                      fit: StackFit.expand,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(photos[index]),
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          right: 0,
                          child: IconButton(
                            onPressed: () =>
                                setState(() => photos.removeAt(index)),
                            icon: const Icon(Icons.cancel, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (action != null && action != 'fail')
                  TextButton.icon(
                    onPressed: saving ? null : () => _submit(order, 'fail'),
                    icon: Icon(Icons.cancel_outlined, color: MyColors.redColor),
                    label: Text(
                      'Reportar retiro no realizado',
                      style: TextStyle(color: MyColors.redColor),
                    ),
                  ),
              ],
            ],
          ),
        ),
        if (action != null)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: saving ? null : () => _submit(order, action),
                  icon: saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.arrow_forward),
                  label: Text(_actionLabel(action)),
                  style: FilledButton.styleFrom(
                    backgroundColor: MyColors.secondyColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _summary(PickupOrder order) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: MyColors.outline),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.inventory_2_outlined, color: MyColors.primarycolor),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                order.customerName.isEmpty
                    ? 'Punto de retiro'
                    : order.customerName,
                style: TextStyle(
                  color: MyColors.secondyColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              _statusLabel(order.status),
              style: TextStyle(
                color: MyColors.primarycolor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        if (order.address.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              order.address,
              style: TextStyle(color: MyColors.secondyColorOpacity),
            ),
          ),
        if (order.notes.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(order.notes),
          ),
      ],
    ),
  );
  Widget _flow(PickupOrder order) {
    const states = [
      'assigned',
      'en_route',
      'at_pickup',
      'loading',
      'picked_up',
      'transporting_to_warehouse',
    ];
    const labels = [
      'Asignado',
      'En ruta al retiro',
      'Llego al punto',
      'Cargando',
      'Retiro realizado',
      'Traslado a bodega',
    ];
    var current = states.indexOf(order.status);
    if (current < 0) current = order.isCompleted ? states.length : 0;
    return Column(
      children: [
        for (var i = 0; i < labels.length; i++)
          Row(
            children: [
              Icon(
                i <= current
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                color: i <= current ? MyColors.primarycolor : MyColors.outline,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    labels[i],
                    style: TextStyle(
                      color: MyColors.secondyColor,
                      fontWeight: i == current
                          ? FontWeight.w700
                          : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Future<void> _pick(ImageSource source) async {
    try {
      final image = await ImagePicker().pickImage(
        source: source,
        imageQuality: 75,
        maxWidth: 1600,
      );
      if (image != null && mounted) setState(() => photos.add(image.path));
    } catch (e) {
      _message('No se pudo acceder a la camara. Revisa el permiso.');
    }
  }

  Future<void> _gallery() async {
    try {
      final images = await ImagePicker().pickMultiImage(
        imageQuality: 75,
        maxWidth: 1600,
        limit: 10 - photos.length,
      );
      if (mounted) {
        setState(
          () =>
              photos.addAll(images.take(10 - photos.length).map((e) => e.path)),
        );
      }
    } catch (e) {
      _message('No se pudo acceder a las fotografias.');
    }
  }

  Future<void> _submit(PickupOrder order, String action) async {
    setState(() => saving = true);
    try {
      final location = await ref
          .read(logisticsLocationServiceProvider)
          .current();
      final updated = await ref
          .read(pickupOrdersRepositoryProvider)
          .registerEvent(
            pickupId: order.id,
            action: action,
            notes: notes.text,
            photos: photos.map(File.new).toList(),
            location: location,
          );
      ref.read(deliveryRoutesRefreshProvider.notifier).state++;
      ref.invalidate(pickupOrderProvider(order.id));
      if (mounted) {
        setState(() {
          updatedOrder = updated;
          photos.clear();
          notes.clear();
        });
        _message(
          location == null
              ? 'Actividad guardada sin ubicacion. Revisa el GPS.'
              : 'Actividad registrada: ${_statusLabel(updated.status)}.',
        );
      }
    } catch (e) {
      _message(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  void _message(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  String _actionLabel(String action) =>
      const {
        'start_trip': 'Iniciar viaje al retiro',
        'arrive_pickup': 'Registrar llegada',
        'start_loading': 'Iniciar carga',
        'complete_pickup': 'Completar retiro',
        'start_warehouse_transfer': 'Trasladar a bodega',
        'fail': 'Reportar retiro no realizado',
      }[action] ??
      action;
  String _statusLabel(String status) =>
      const {
        'assigned': 'Asignado',
        'en_route': 'En ruta al retiro',
        'at_pickup': 'En punto de retiro',
        'loading': 'Cargando',
        'picked_up': 'Retiro realizado',
        'transporting_to_warehouse': 'Traslado a bodega',
        'completed': 'Completado',
        'failed': 'No realizado',
      }[status] ??
      status;
}
