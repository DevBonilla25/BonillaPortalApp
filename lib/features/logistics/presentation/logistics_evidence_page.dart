import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/features/logistics/domain/logistics_novelty_reason.dart';
import 'package:bonilla_portal/features/logistics/domain/logistics_ticket.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_evidence_notifier.dart';

class LogisticsEvidencePage extends ConsumerWidget {
  const LogisticsEvidencePage({
    super.key,
    this.ticket,
  });

  final LogisticsTicket? ticket;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routeTicket = _ticketFromRoute(context) ?? ticket;
    final ticketId = routeTicket?.id ?? '';
    final type = _typeFromRoute(context);
    final args = LogisticsEvidenceArgs(
      ticketId: ticketId,
      type: type,
      initialReturnQuantities: {
        if (type == 'failed_delivery')
          for (final product in routeTicket?.products ?? const [])
            if ((product.id ?? '').isNotEmpty && product.quantity != null)
              product.id!: product.quantity!,
      },
    );
    final state = ref.watch(logisticsEvidenceProvider(args));
    final notifier = ref.read(logisticsEvidenceProvider(args).notifier);
    final isNovelty = state.type == 'novelty';
    final isFailedDelivery = state.type == 'failed_delivery';

    return Scaffold(
      backgroundColor: MyColors.screenBackground,
      appBar: AppBar(
        title: Text(
          isFailedDelivery
              ? 'No se pudo entregar'
              : isNovelty
                  ? 'Reportar novedad'
                  : 'Evidencia de entrega',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _TicketSummary(ticket: routeTicket),
          const SizedBox(height: 12),
          if (isNovelty || isFailedDelivery) ...[
            _NoveltyReasonField(
              value: state.noveltyReasonId,
              reasons: state.noveltyReasons,
              isLoading: state.isLoadingReasons,
              onChanged: notifier.setNoveltyReasonId,
            ),
            const SizedBox(height: 10),
            _TextFieldCard(
              controller: notifier.observationController,
              label: 'Describir novedad...',
              icon: Icons.notes_outlined,
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            _PhotoPicker(
              imagePaths: state.imagePaths,
              label: 'Foto opcional de novedad',
              isRequired: _selectedReason(state)?.requiresPhoto == true,
              onPick: () => _showImagePickerDialog(context, notifier),
              onRemove: notifier.removeImageAt,
              onClear: notifier.clearImages,
            ),
            if (isFailedDelivery) ...[
              const SizedBox(height: 12),
              Container(
                decoration: _cardDecoration(),
                child: CheckboxListTile(
                  value: state.goodsRemainOnVehicle,
                  onChanged: state.isSaving
                      ? null
                      : (value) => notifier
                          .setGoodsRemainOnVehicle(value ?? false),
                  title: const Text(
                    'La mercaderia permanece en el vehiculo',
                  ),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              ),
              if (routeTicket?.products.isNotEmpty == true) ...[
                const SizedBox(height: 12),
                const Text(
                  'Cantidades que retornan',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                for (final product in routeTicket!.products)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TextFormField(
                      initialValue: product.quantity?.toString() ?? '',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: product.name ?? 'Producto',
                        helperText:
                            'Despachado: ${product.quantity ?? 0} ${product.unit ?? ''}',
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        final id = product.id ?? '';
                        final quantity = num.tryParse(
                          value.replaceAll(',', '.'),
                        );
                        if (id.isNotEmpty && quantity != null) {
                          notifier.setReturnQuantity(id, quantity);
                        }
                      },
                    ),
                  ),
              ],
            ],
          ] else ...[
            _PhotoPicker(
              imagePaths: state.imagePaths,
              label: 'Tomar foto de entrega',
              isRequired: true,
              onPick: () => _showImagePickerDialog(context, notifier),
              onRemove: notifier.removeImageAt,
              onClear: notifier.clearImages,
            ),
            const SizedBox(height: 12),
            _TextFieldCard(
              controller: notifier.receiverController,
              label: 'Nombre de quien recibe',
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 10),
            _TextFieldCard(
              controller: notifier.identificationController,
              label: 'Cedula o identificacion',
              icon: Icons.badge_outlined,
            ),
            const SizedBox(height: 10),
            _TextFieldCard(
              controller: notifier.observationController,
              label: 'Observacion',
              icon: Icons.notes_outlined,
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            const _SignaturePlaceholder(),
          ],
          if (state.errorMessage.isNotEmpty) ...[
            const SizedBox(height: 12),
            _ErrorBanner(message: state.errorMessage),
          ],
          const SizedBox(height: 20),
          SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed: state.isSaving ? null : () => _submit(context, ref, args),
              icon: state.isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.cloud_upload_outlined, color: Colors.white),
              label: Text(
                state.isSaving
                    ? 'Guardando...'
                    : isFailedDelivery
                        ? 'Enviar ticket a retorno'
                        : isNovelty
                            ? 'Enviar novedad'
                            : 'Guardar evidencia',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    isNovelty || isFailedDelivery
                        ? const Color(0xFFC62828)
                        : MyColors.secondyColor,
                disabledBackgroundColor:
                    (isNovelty || isFailedDelivery
                            ? const Color(0xFFC62828)
                            : MyColors.secondyColor)
                        .withOpacity(0.45),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit(
    BuildContext context,
    WidgetRef ref,
    LogisticsEvidenceArgs args,
  ) async {
    if (args.ticketId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se encontro el ticket.')),
      );
      return;
    }
    try {
      final updated = await ref.read(logisticsEvidenceProvider(args).notifier).submit();
      if (!context.mounted) return;
      if (updated == null) {
        final message = ref.read(logisticsEvidenceProvider(args)).errorMessage;
        if (message.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message)),
          );
        }
        return;
      }
      Navigator.pop(context, updated);
    } catch (e) {
      if (!context.mounted) return;
      final message = e.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message.isEmpty ? 'No se pudo guardar.' : message)),
      );
    }
  }

  void _showImagePickerDialog(
    BuildContext context,
    LogisticsEvidenceNotifier notifier,
  ) {
    final style = ElevatedButton.styleFrom(
      backgroundColor: MyColors.secondyColor,
      foregroundColor: Colors.white,
    );
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Selecciona una imagen',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        actions: [
          ElevatedButton(
            style: style,
            onPressed: () {
              Navigator.pop(ctx);
              notifier.pickImages();
            },
            child: const Text('GALERIA'),
          ),
          ElevatedButton(
            style: style,
            onPressed: () {
              Navigator.pop(ctx);
              notifier.pickImage(ImageSource.camera);
            },
            child: const Text('CAMARA'),
          ),
        ],
      ),
    );
  }

  LogisticsTicket? _ticketFromRoute(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is LogisticsTicket) return args;
    if (args is Map && args['ticket'] is LogisticsTicket) {
      return args['ticket'] as LogisticsTicket;
    }
    if (args is Map) {
      final ticket = args['ticket'];
      if (ticket is Map) {
        return LogisticsTicket.fromJson(Map<String, dynamic>.from(ticket));
      }
      return LogisticsTicket.fromJson(Map<String, dynamic>.from(args));
    }
    return null;
  }

  String _typeFromRoute(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map) {
      final type = args['type']?.toString();
      if (type == 'novelty') return 'novelty';
      if (type == 'failed_delivery') return 'failed_delivery';
    }
    return 'delivery';
  }

  LogisticsNoveltyReason? _selectedReason(LogisticsEvidenceUiState state) {
    for (final reason in state.noveltyReasons) {
      if (reason.id == state.noveltyReasonId) return reason;
    }
    return null;
  }
}

class _TicketSummary extends StatelessWidget {
  const _TicketSummary({required this.ticket});

  final LogisticsTicket? ticket;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          Icon(Icons.local_shipping_outlined, color: MyColors.secondyColor),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ticket?.customerName ?? 'Cliente sin nombre',
                  style: TextStyle(
                    color: MyColors.secondyColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  ticket?.address ?? ticket?.code ?? 'Ticket logistico',
                  style: TextStyle(
                    color: MyColors.secondyColorOpacity,
                    fontSize: 12,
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

class _NoveltyReasonField extends StatelessWidget {
  const _NoveltyReasonField({
    required this.value,
    required this.reasons,
    required this.isLoading,
    required this.onChanged,
  });

  final String value;
  final List<LogisticsNoveltyReason> reasons;
  final bool isLoading;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _cardDecoration(),
      child: DropdownButtonFormField<String>(
        value: value.isEmpty ? null : value,
        items: reasons
            .map(
              (reason) => DropdownMenuItem<String>(
                value: reason.id,
                child: Text(reason.name),
              ),
            )
            .toList(),
        onChanged: (selected) {
          if (selected != null) onChanged(selected);
        },
        decoration: InputDecoration(
          prefixIcon: isLoading
              ? const Padding(
                  padding: EdgeInsets.all(14),
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : const Icon(Icons.warning_amber_rounded),
          hintText: isLoading ? 'Cargando novedades...' : 'Seleccione novedad',
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
      ),
    );
  }
}

class _PhotoPicker extends StatelessWidget {
  const _PhotoPicker({
    required this.imagePaths,
    required this.label,
    required this.isRequired,
    required this.onPick,
    required this.onRemove,
    required this.onClear,
  });

  final List<String> imagePaths;
  final String label;
  final bool isRequired;
  final VoidCallback onPick;
  final ValueChanged<int> onRemove;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final hasImages = imagePaths.isNotEmpty;
    return InkWell(
      onTap: onPick,
      child: DottedBorder(
        dashPattern: const [12, 5],
        color: MyColors.outline,
        strokeWidth: 2,
        borderType: BorderType.RRect,
        radius: const Radius.circular(10),
        child: SizedBox(
          height: 220,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (hasImages)
                _ImagesGrid(
                  imagePaths: imagePaths,
                  onRemove: onRemove,
                )
              else
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_a_photo_outlined,
                        size: 54, color: MyColors.secondyColorOpacity),
                    const SizedBox(height: 8),
                    Text(
                      label,
                      style: TextStyle(
                        color: MyColors.secondyColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (isRequired) ...[
                      const SizedBox(height: 4),
                      const Text(
                        'Requerida',
                        style: TextStyle(color: Colors.red, fontSize: 11),
                      ),
                    ],
                  ],
                ),
              if (hasImages)
                Positioned(
                  top: 8,
                  right: 8,
                  child: IconButton.filled(
                    onPressed: onClear,
                    icon: const Icon(Icons.close),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImagesGrid extends StatelessWidget {
  const _ImagesGrid({
    required this.imagePaths,
    required this.onRemove,
  });

  final List<String> imagePaths;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemCount: imagePaths.length,
      itemBuilder: (context, index) {
        return Stack(
          fit: StackFit.expand,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(imagePaths[index]),
                fit: BoxFit.cover,
              ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: InkWell(
                onTap: () => onRemove(index),
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, size: 14, color: Colors.white),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SignaturePlaceholder extends StatelessWidget {
  const _SignaturePlaceholder();

  @override
  Widget build(BuildContext context) {
    return DottedBorder(
      dashPattern: const [8, 4],
      color: MyColors.outline,
      strokeWidth: 1.5,
      borderType: BorderType.RRect,
      radius: const Radius.circular(10),
      child: SizedBox(
        height: 76,
        width: double.infinity,
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.edit_outlined, color: MyColors.secondyColorOpacity),
              const SizedBox(width: 8),
              Text(
                'Firma del cliente',
                style: TextStyle(color: MyColors.secondyColorOpacity),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TextFieldCard extends StatelessWidget {
  const _TextFieldCard({
    required this.controller,
    required this.label,
    required this.icon,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _cardDecoration(),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.red.withOpacity(0.2)),
      ),
      child: Text(
        message,
        style: const TextStyle(color: Colors.red, fontSize: 12),
      ),
    );
  }
}

BoxDecoration _cardDecoration() {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(12),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.05),
        blurRadius: 10,
        offset: const Offset(0, 2),
      ),
    ],
  );
}
