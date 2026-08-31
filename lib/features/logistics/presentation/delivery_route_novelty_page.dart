import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/features/logistics/domain/delivery_route.dart';
import 'package:bonilla_portal/features/logistics/domain/logistics_novelty_reason.dart';
import 'package:bonilla_portal/features/logistics/presentation/delivery_routes_providers.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_evidence_notifier.dart';

class DeliveryRouteNoveltyPage extends ConsumerStatefulWidget {
  const DeliveryRouteNoveltyPage({super.key});
  @override
  ConsumerState<DeliveryRouteNoveltyPage> createState() => _State();
}

class _State extends ConsumerState<DeliveryRouteNoveltyPage> {
  final description = TextEditingController();
  final images = <String>[];
  String reasonId = '';
  bool saving = false;
  @override
  void dispose() {
    description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final route = ModalRoute.of(context)?.settings.arguments as DeliveryRoute?;
    final reasons = ref.watch(logisticsNoveltyReasonsProvider);
    final selected = reasons.valueOrNull
        ?.where((e) => e.id == reasonId)
        .firstOrNull;
    return Scaffold(
      backgroundColor: MyColors.screenBackground,
      appBar: AppBar(title: const Text('Novedad de ruta')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: MyColors.outline),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                reasons.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (e, _) => Column(
                    children: [
                      Text(e.toString().replaceFirst('Exception: ', '')),
                      TextButton(
                        onPressed: () =>
                            ref.invalidate(logisticsNoveltyReasonsProvider),
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                  data: (items) => DropdownButtonFormField<String>(
                    value: reasonId.isEmpty ? null : reasonId,
                    decoration: const InputDecoration(labelText: 'Motivo'),
                    items: items
                        .map(
                          (r) => DropdownMenuItem(
                            value: r.id,
                            child: Text(r.name),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => reasonId = v ?? ''),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: description,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Descripcion',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Fotografias (${images.length}/10)',
                        style: TextStyle(
                          color: MyColors.secondyColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: images.length >= 10 ? null : _camera,
                      icon: const Icon(Icons.camera_alt_outlined),
                    ),
                    IconButton(
                      onPressed: images.length >= 10 ? null : _gallery,
                      icon: const Icon(Icons.photo_library_outlined),
                    ),
                  ],
                ),
                if (selected?.requiresPhoto == true && images.isEmpty)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Este motivo requiere al menos una fotografia.',
                      style: TextStyle(color: MyColors.redColor),
                    ),
                  ),
                if (images.isNotEmpty)
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                    itemCount: images.length,
                    itemBuilder: (context, index) => Stack(
                      fit: StackFit.expand,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(images[index]),
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          right: 0,
                          child: IconButton(
                            onPressed: () =>
                                setState(() => images.removeAt(index)),
                            icon: const Icon(Icons.cancel, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: saving ? null : () => _submit(context, route, selected),
            style: FilledButton.styleFrom(
              backgroundColor: MyColors.secondyColor,
              foregroundColor: Colors.white,
            ),
            child: saving
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text('REPORTAR NOVEDAD'),
          ),
        ],
      ),
    );
  }

  Future<void> _camera() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.camera,
        imageQuality: 75,
        maxWidth: 1600,
      );
      if (file != null) setState(() => images.add(file.path));
    } catch (e) {
      _error(e);
    }
  }

  Future<void> _gallery() async {
    try {
      final files = await ImagePicker().pickMultiImage(
        imageQuality: 75,
        maxWidth: 1600,
        limit: 10 - images.length,
      );
      setState(
        () => images.addAll(files.take(10 - images.length).map((e) => e.path)),
      );
    } catch (e) {
      _error(e);
    }
  }

  Future<void> _submit(
    BuildContext context,
    DeliveryRoute? route,
    LogisticsNoveltyReason? reason,
  ) async {
    if (route == null || reasonId.isEmpty || description.text.trim().isEmpty) {
      _error('Completa el motivo y la descripcion.');
      return;
    }
    if (reason?.requiresPhoto == true && images.isEmpty) {
      _error('Este motivo requiere fotografia.');
      return;
    }
    setState(() => saving = true);
    try {
      final location = await ref
          .read(logisticsLocationServiceProvider)
          .current();
      await ref
          .read(deliveryRoutesRepositoryProvider)
          .reportNovelty(
            routeId: route.id,
            reasonId: reasonId,
            description: description.text.trim(),
            location: location,
            photos: images.map(File.new).toList(),
          );
      if (context.mounted) Navigator.pop(context, true);
    } catch (e) {
      _error(e);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  void _error(Object e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
    );
  }
}
