import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/features/supply/domain/supply_operation.dart';
import 'package:bonilla_portal/features/supply/presentation/supply_providers.dart';

class SupplyDetailPage extends ConsumerStatefulWidget {
  const SupplyDetailPage({super.key, required this.operationId});

  final String operationId;

  @override
  ConsumerState<SupplyDetailPage> createState() => _SupplyDetailPageState();
}

class _SupplyDetailPageState extends ConsumerState<SupplyDetailPage> {
  bool _submitting = false;
  double? _uploadProgress;

  Future<void> _transition(SupplyOperation operation) async {
    final action = operation.nextAction;
    if (action == null) return;
    if (action.key == 'start_return' && !operation.hasPlantExitDocument) return;
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Row(
          children: [
            const Expanded(
              child: Text(
                'Confirmar cambio de estado',
                style: TextStyle(fontSize: 18),
              ),
            ),
            IconButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
        content: Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: 'Se registrará el estado '),
              TextSpan(
                text: supplyStatusLabel(action.nextStatus),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const TextSpan(
                text: ' con la hora actual.\n\nEsta acción quedará '
                    'guardada en la línea de tiempo.',
              ),
            ],
          ),
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: MyColors.secondyColor,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _submitting = true);
    try {
      await ref
          .read(supplyRepositoryProvider)
          .transition(operation.id, action.key);
      ref.read(supplyRefreshProvider.notifier).state++;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Estado actualizado')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _pickAndUpload(
    SupplyOperation operation,
    ImageSource source,
  ) async {
    final picked = await ImagePicker().pickImage(
      source: source,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;
    setState(() => _uploadProgress = 0);
    try {
      await ref.read(supplyRepositoryProvider).uploadPlantExitDocument(
        operation.id,
        picked.path,
        onSendProgress: (sent, total) {
          if (mounted && total > 0) {
            setState(() => _uploadProgress = sent / total);
          }
        },
      );
      ref.read(supplyRefreshProvider.notifier).state++;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Guía cargada correctamente')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _uploadProgress = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final operationAsync =
        ref.watch(supplyOperationProvider(widget.operationId));

    return Scaffold(
      backgroundColor: MyColors.screenBackground,
      appBar: AppBar(
        backgroundColor: MyColors.secondyColor,
        toolbarHeight: 68,
        title: operationAsync.maybeWhen(
          data: (operation) => Row(
            children: [
              Expanded(
                child: Text(
                  operation.code,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  supplyStatusLabel(operation.status),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          orElse: () => const Text('Operación'),
        ),
      ),
      body: operationAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _DetailError(
          onRetry: () =>
              ref.read(supplyRefreshProvider.notifier).state++,
          error: error.toString(),
        ),
        data: (operation) => _body(operation),
      ),
    );
  }

  Widget _body(SupplyOperation operation) {
    final action = operation.nextAction;
    final returnBlocked =
        action?.key == 'start_return' && !operation.hasPlantExitDocument;

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              ref.read(supplyRefreshProvider.notifier).state++;
              await ref.read(
                supplyOperationProvider(widget.operationId).future,
              );
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _ProgressCard(operation: operation),
                const SizedBox(height: 14),
                _OperationDataSection(operation: operation),
                if (operation.observations.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  _Section(
                    tint: const Color(0xffdef5ff),
                    title: 'OBSERVACIONES',
                    child: Text(
                      operation.observations,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                _Timeline(operation: operation),
                const SizedBox(height: 14),
                _IncidentsSection(operation: operation),
                const SizedBox(height: 14),
                _Attachments(
                  operation: operation,
                  progress: _uploadProgress,
                  onCamera: () =>
                      _pickAndUpload(operation, ImageSource.camera),
                  onGallery: () =>
                      _pickAndUpload(operation, ImageSource.gallery),
                ),
                if (returnBlocked)
                  const Padding(
                    padding: EdgeInsets.only(top: 10),
                    child: Text(
                      'Carga la guía de salida para habilitar '
                      '“Iniciar retorno”.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        if (action != null)
          SafeArea(
            top: false,
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _submitting || returnBlocked
                      ? null
                      : () => _transition(operation),
                  style: FilledButton.styleFrom(
                    backgroundColor: MyColors.primarycolor,
                    padding: const EdgeInsets.all(17),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _submitting
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          '${action.label}   ➜',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _OperationDataSection extends StatelessWidget {
  const _OperationDataSection({required this.operation});

  final SupplyOperation operation;

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'DATOS DE LA OPERACIÓN',
      child: Column(
        children: [
          _Info(
            Icons.location_on_outlined,
            'Origen',
            operation.origin,
          ),
          _Info(
            Icons.factory_outlined,
            operation.plantName.isEmpty ? 'Planta' : operation.plantName,
            operation.destination,
          ),
          _Info(
            Icons.schedule,
            'Salida programada',
            _date(operation.scheduledDeparture),
          ),
          _Info(
            Icons.schedule,
            'Llegada estimada',
            _date(operation.scheduledArrival),
          ),
          if (operation.vehicle.isNotEmpty)
            _Info(
              Icons.local_shipping_outlined,
              'Vehículo',
              operation.vehicle,
            ),
          if (operation.material.isNotEmpty)
            _Info(
              Icons.attach_file,
              'Material',
              operation.material,
            ),
        ],
      ),
    );
  }
}

class _IncidentsSection extends ConsumerWidget {
  const _IncidentsSection({required this.operation});

  final SupplyOperation operation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _Section(
      title: 'INCIDENTES',
      trailing: TextButton(
        onPressed: () async {
          final created = await Navigator.pushNamed(
            context,
            'supply/incident',
            arguments: operation.id,
          );
          if (created == true) {
            ref.read(supplyRefreshProvider.notifier).state++;
          }
        },
        child: const Text(
          '⚠ Reportar',
          style: TextStyle(
            color: Colors.red,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      child: operation.incidents.isEmpty
          ? const Text(
              'No se han reportado incidentes.',
              style: TextStyle(fontSize: 13, color: Colors.black54),
            )
          : Column(
              children: operation.incidents
                  .map(
                    (item) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: Text(item.description),
                    ),
                  )
                  .toList(),
            ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.operation});

  final SupplyOperation operation;

  @override
  Widget build(BuildContext context) {
    final index = supplyStatusOrder
        .indexOf(operation.status)
        .clamp(0, supplyStatusOrder.length - 1);

    return _Section(
      title: 'PROGRESO',
      trailing: Text(
        'Paso ${index + 1}/${supplyStatusOrder.length}',
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              for (var step = 0;
                  step < supplyStatusOrder.length;
                  step++) ...[
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    height: 7,
                    decoration: BoxDecoration(
                      color: step <= index
                          ? MyColors.primarycolor
                          : const Color(0xffe8edf2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                if (step < supplyStatusOrder.length - 1)
                  const SizedBox(width: 4),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Text(
            supplyStatusLabel(operation.status),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: MyColors.secondyColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.operation});

  final SupplyOperation operation;

  @override
  Widget build(BuildContext context) {
    final current = supplyStatusOrder.indexOf(operation.status);
    final recorded = {
      for (final item in operation.transitions) item.status: item,
    };

    return _Section(
      title: 'LÍNEA DE TIEMPO',
      child: Column(
        children: [
          for (var i = 0; i < supplyStatusOrder.length; i++)
            if (i <= current + 1)
              _TimelineRow(
                status: supplyStatusOrder[i],
                done: i <= current,
                current: i == current,
                transition: recorded[supplyStatusOrder[i]],
              ),
        ],
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.status,
    required this.done,
    required this.current,
    this.transition,
  });

  final String status;
  final bool done;
  final bool current;
  final SupplyTransition? transition;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            current
                ? Icons.sync
                : done
                    ? Icons.check_circle_outline
                    : Icons.circle_outlined,
            size: 22,
            color: current
                ? MyColors.primarycolor
                : done
                    ? Colors.green
                    : Colors.blueGrey,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  supplyStatusLabel(status),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: current || done
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
                if (transition?.occurredAt != null)
                  Text(
                    _date(transition!.occurredAt),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black54,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Attachments extends StatelessWidget {
  const _Attachments({
    required this.operation,
    required this.progress,
    required this.onCamera,
    required this.onGallery,
  });

  final SupplyOperation operation;
  final double? progress;
  final VoidCallback onCamera;
  final VoidCallback onGallery;

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'ARCHIVOS',
      trailing: PopupMenuButton<String>(
        enabled: progress == null,
        onSelected: (value) =>
            value == 'camera' ? onCamera() : onGallery(),
        itemBuilder: (_) => const [
          PopupMenuItem(
            value: 'camera',
            child: Text('Tomar fotografía'),
          ),
          PopupMenuItem(
            value: 'gallery',
            child: Text('Seleccionar imagen'),
          ),
        ],
        child: Text(
          '↥ Evidencia',
          style: TextStyle(
            color: MyColors.primarycolor,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      child: Column(
        children: [
          if (progress != null) ...[
            LinearProgressIndicator(value: progress),
            const SizedBox(height: 8),
            Text('Subiendo guía ${(progress! * 100).round()}%'),
          ],
          if (operation.attachments.isEmpty && progress == null)
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'No hay archivos adjuntos aún.',
                style: TextStyle(fontSize: 13, color: Colors.black54),
              ),
            ),
          for (final item in operation.attachments)
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              leading: const Icon(Icons.description_outlined),
              title: Text(
                item.name.isEmpty ? 'Documento' : item.name,
              ),
              subtitle: item.collection == 'plant_exit_document'
                  ? const Text('Guía de salida')
                  : null,
            ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.child,
    this.trailing,
    this.tint,
  });

  final String title;
  final Widget child;
  final Widget? trailing;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tint ?? Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: tint == null
              ? const Color(0xffd5dde6)
              : const Color(0xff6bc7eb),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0d000000),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xff53647b),
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 21, color: MyColors.secondyColorOpacity),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: MyColors.secondyColorOpacity,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value.isEmpty ? 'No informado' : value,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                    color: MyColors.secondyColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailError extends StatelessWidget {
  const _DetailError({required this.error, required this.onRetry});

  final String error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(error),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: onRetry,
            child: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }
}

String _date(DateTime? value) {
  if (value == null) return 'No informado';
  return DateFormat("EEE d · HH:mm", 'es').format(value.toLocal());
}
