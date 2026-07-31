import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import 'package:bonilla_portal/features/supply/presentation/supply_providers.dart';

const _navy = Color(0xff062247);
const _red = Color(0xffb4232b);

class SupplyIncidentPage extends ConsumerStatefulWidget {
  const SupplyIncidentPage({super.key, required this.operationId});

  final String operationId;

  @override
  ConsumerState<SupplyIncidentPage> createState() =>
      _SupplyIncidentPageState();
}

class _SupplyIncidentPageState extends ConsumerState<SupplyIncidentPage> {
  final _description = TextEditingController();
  String? _imagePath;
  bool _saving = false;
  String _error = '';

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _pick(ImageSource source) async {
    final image = await ImagePicker().pickImage(
      source: source,
      imageQuality: 75,
      maxWidth: 1600,
    );
    if (image == null || !mounted) return;
    setState(() {
      _imagePath = image.path;
      _error = '';
    });
  }

  Future<void> _chooseImage() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Adjuntar evidencia'),
        content: const Text('Selecciona el origen de la fotografía.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _pick(ImageSource.gallery);
            },
            child: const Text('GALERÍA'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _pick(ImageSource.camera);
            },
            child: const Text('CÁMARA'),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    final description = _description.text.trim();
    if (description.isEmpty) {
      setState(() => _error = 'Describe el incidente antes de enviarlo.');
      return;
    }
    setState(() {
      _saving = true;
      _error = '';
    });
    try {
      await ref.read(supplyRepositoryProvider).reportIncident(
            widget.operationId,
            description: description,
            filePath: _imagePath,
          );
      ref.read(supplyRefreshProvider.notifier).state++;
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() =>
          _error = error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xfff7fafc),
        appBar: AppBar(
          backgroundColor: _navy,
          title: const Text('Reportar incidente'),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: _decoration(),
              child: TextField(
                controller: _description,
                minLines: 4,
                maxLines: 7,
                decoration: const InputDecoration(
                  labelText: 'Describe lo ocurrido',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.warning_amber_rounded),
                  border: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(height: 14),
            InkWell(
              onTap: _saving ? null : _chooseImage,
              borderRadius: BorderRadius.circular(12),
              child: DottedBorder(
                dashPattern: const [10, 5],
                borderType: BorderType.RRect,
                radius: const Radius.circular(12),
                color: const Color(0xff93a0ae),
                child: SizedBox(
                  width: double.infinity,
                  height: 210,
                  child: _imagePath == null
                      ? const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo_outlined,
                                size: 48, color: Color(0xff53647b)),
                            SizedBox(height: 9),
                            Text('Foto opcional del incidente',
                                style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xff27364a))),
                          ],
                        )
                      : Stack(
                          fit: StackFit.expand,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(11),
                              child: Image.file(
                                File(_imagePath!),
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: IconButton.filled(
                                onPressed: () =>
                                    setState(() => _imagePath = null),
                                icon: const Icon(Icons.close),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
            if (_error.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.red.withOpacity(0.2)),
                ),
                child:
                    Text(_error, style: const TextStyle(color: _red)),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: _saving ? null : _submit,
                style: FilledButton.styleFrom(backgroundColor: _red),
                icon: _saving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.warning_amber_rounded),
                label:
                    Text(_saving ? 'Enviando...' : 'Reportar incidente'),
              ),
            ),
          ],
        ),
      );
}

BoxDecoration _decoration() => BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: const [
        BoxShadow(
          color: Color(0x0d000000),
          blurRadius: 10,
          offset: Offset(0, 2),
        ),
      ],
    );
