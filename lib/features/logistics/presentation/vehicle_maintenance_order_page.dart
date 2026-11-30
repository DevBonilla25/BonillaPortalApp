import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../../core/utils/my_colors.dart';
import '../data/vehicle_maintenance_order_repository.dart';
import 'logistics_providers.dart';
import 'widgets/maintenance_order_panel.dart';

final vehicleMaintenanceOrderRepositoryProvider =
    Provider<VehicleMaintenanceOrderRepository>((ref) {
      return VehicleMaintenanceOrderRepository(ref.watch(logisticsDioProvider));
    });

class VehicleMaintenanceOrderPage extends ConsumerStatefulWidget {
  const VehicleMaintenanceOrderPage({super.key, this.onRegistered});

  final VoidCallback? onRegistered;

  @override
  ConsumerState<VehicleMaintenanceOrderPage> createState() =>
      _VehicleMaintenanceOrderPageState();
}

class _VehicleMaintenanceOrderPageState
    extends ConsumerState<VehicleMaintenanceOrderPage> {
  final _form = GlobalKey<FormState>();
  final _description = TextEditingController();
  final _odometer = TextEditingController();
  final _systems = <int>{};
  final _photos = <String>[];
  VehicleMaintenanceOrderDraftStore? _store;
  MaintenanceOrderJson? _draft;
  MaintenanceOrderJson? _options;
  Map<String, String> _errors = {};
  String? _message;
  String? _folio;
  bool _busy = true;
  bool _processingPhoto = false;
  bool _confirmed = false;

  bool get _pending => _draft?['status'] == 'pending';
  bool get _rejected => _draft?['status'] == 'rejected';
  MaintenanceOrderJson? get _vehicle =>
      (_pending ? _draft : _options)?['vehicle'];

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  @override
  void dispose() {
    final store = _store;
    if (!_busy && store != null) {
      final saved = _draft?['photos'] as List? ?? [];
      for (final path in _photos.where((path) => !saved.contains(path))) {
        unawaited(_deletePhoto(store, path));
      }
    }
    _description.dispose();
    _odometer.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _busy = true;
      _confirmed = false;
      _options = null;
      _message = null;
    });
    final repository = ref.read(vehicleMaintenanceOrderRepositoryProvider);
    try {
      if (_store == null) {
        final auth = ref.read(logisticsAuthRepositoryProvider);
        final cached = await auth.readCachedUser();
        final user = (cached?.id ?? '').isNotEmpty ? cached : await auth.me();
        final id = user?.id;
        if (id == null || id.isEmpty) {
          throw const FormatException(
            'Inicia sesión como chofer para continuar.',
          );
        }
        final store = VehicleMaintenanceOrderDraftStore(id);
        final draft = await store.read();
        if (!mounted) return;
        _store = store;
        _draft = draft;
        if (draft != null) {
          _description.text = draft['description'] as String;
          _odometer.text = draft['odometer'] as String;
          _systems.addAll((draft['systems'] as List).cast<int>());
          _photos.addAll((draft['photos'] as List).cast<String>());
        }
      }
      final options = await repository.options();
      if (!mounted) return;
      _options = options;
      if (!_pending) {
        _systems.retainAll(_availableSystems.map((system) => system['id']));
      }
    } on VehicleMaintenanceOrderError catch (error) {
      _message = error.message;
    } on FormatException catch (error) {
      _message = error.message;
    } catch (_) {
      _message = 'No se pudo cargar la unidad. Intenta recargar.';
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Iterable<MaintenanceOrderJson> get _availableSystems =>
      (_options?['systems'] as List? ?? []).whereType<MaintenanceOrderJson>();

  Future<void> _pick(ImageSource source) async {
    if (_busy || _pending || _photos.length >= 3) return;
    final store = _store!;
    setState(() {
      _busy = true;
      _processingPhoto = true;
      _errors.remove('photos');
    });
    try {
      final photo = await ImagePicker().pickImage(
        source: source,
        maxWidth: 2400,
        maxHeight: 2400,
      );
      if (photo == null || !mounted) return;
      final path = await store.copyPhoto(photo);
      if (!mounted) {
        await store.deletePhoto(path);
        return;
      }
      _photos.add(path);
      _errors.remove('photos');
      _message = null;
    } on FormatException catch (error) {
      _errors['photos'] = error.message;
    } catch (_) {
      _errors['photos'] =
          'No se pudo adjuntar la foto. Intenta con otra imagen.';
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _processingPhoto = false;
        });
      }
    }
  }

  Future<void> _removePhoto(String path) async {
    setState(() {
      _photos.remove(path);
      _errors.remove('photos');
    });
    if (!(_draft?['photos'] as List? ?? []).contains(path)) {
      await _deletePhoto(_store!, path);
    }
  }

  Future<void> _deletePhoto(
    VehicleMaintenanceOrderDraftStore store,
    String path,
  ) async {
    try {
      await store.deletePhoto(path);
    } on FileSystemException {
      if (mounted) {
        setState(
          () => _message = 'No se pudo quitar la copia local de la foto.',
        );
      }
    }
  }

  String? _descriptionError(String? value) {
    final description = (value ?? '').trim();
    if (description.isEmpty) return 'Ingresa una descripción.';
    if (description.runes.length > 5000) return 'Máximo 5000 caracteres.';
    return _errors['description'];
  }

  String? _odometerError(String? value) {
    if (_normalizedOdometer(value) == null) {
      return 'Ingresa un odómetro entre 0 y 1 000 000 000.';
    }
    return _errors['odometer'];
  }

  String? _normalizedOdometer(String? value) {
    final text = (value ?? '').trim().replaceAll(',', '.');
    if (!RegExp(r'^(\d+(\.\d*)?|\.\d+)$').hasMatch(text)) return null;
    final parts = text.split('.');
    final whole = int.tryParse(parts.first.isEmpty ? '0' : parts.first);
    final fraction = parts.length == 2 ? parts.last : '';
    if (whole == null ||
        whole > 1000000000 ||
        (whole == 1000000000 && fraction.contains(RegExp(r'[1-9]')))) {
      return null;
    }
    return fraction.isEmpty ? '$whole' : '$whole.$fraction';
  }

  Future<void> _submit() async {
    if (_busy || !_confirmed || _options == null) return;
    _errors = {};
    if (!_pending && !_form.currentState!.validate()) return;
    final store = _store!;
    final repository = ref.read(vehicleMaintenanceOrderRepositoryProvider);
    final previous = _draft;
    final vehicle = _vehicle!;
    final draft = _pending
        ? previous!
        : <String, dynamic>{
            'uuid': previous?['vehicle']['id'] == vehicle['id']
                ? previous!['uuid']
                : const Uuid().v4(),
            'vehicle': vehicle,
            'description': _description.text.trim(),
            'odometer': _normalizedOdometer(_odometer.text)!,
            'systems': _systems.toList(),
            'photos': _photos.toList(),
            'status': 'pending',
          };
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await store.save(draft);
      _draft = draft;
      for (final path in (previous?['photos'] as List? ?? []).cast<String>()) {
        if (!(draft['photos'] as List).contains(path)) {
          await store.deletePhoto(path);
        }
      }
      final folio = await repository.submit(draft);
      _folio = folio;
      if (mounted) widget.onRegistered?.call();
      await store.remove();
      _draft = null;
      for (final path in _photos) {
        await store.deletePhoto(path);
      }
      _photos.clear();
    } on VehicleMaintenanceOrderError catch (error) {
      _message = error.message;
      _errors = error.fields;
      final code = error.code;
      final rejected = code == 'assignment_rejected';
      final editable =
          code != 'odoo_unavailable' &&
          code != 'odoo_invalid_response' &&
          previous?['status'] != 'pending' &&
          (error.status == 422 || error.status == 401 || error.status == 403);
      if (error.status == 403) {
        _options = null;
        _confirmed = false;
      }
      if (rejected) {
        _options = null;
        _confirmed = false;
        _message = '${error.message} Vuelve a consultar y confirma la unidad.';
      }
      if (rejected || editable) {
        final updated = {
          ...draft,
          'status': rejected ? 'rejected' : 'editable',
        };
        try {
          await store.save(updated);
          _draft = updated;
        } catch (_) {
          _message = '${error.message} No se pudo actualizar el borrador.';
        }
      }
    } catch (_) {
      _message = _folio != null
          ? 'La orden se registró, pero no se pudo limpiar el borrador local.'
          : 'No se pudo completar el envío. Puedes reintentar la misma orden.';
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vehicle = _vehicle;
    final editable = !_busy && !_pending && _options != null;
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        backgroundColor: MyColors.screenBackground,
        appBar: AppBar(title: const Text('Generar orden de mantenimiento')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: _folio != null
              ? [
                  MaintenanceOrderPanel(
                    child: MaintenanceOrderHeading(
                      icon: Icons.check_circle_outline,
                      title: 'Orden registrada',
                      subtitle: 'Folio: $_folio',
                    ),
                  ),
                  if (_message != null)
                    MaintenanceOrderPanel(
                      child: MaintenanceOrderHeading(
                        icon: Icons.info_outline,
                        title: _message!,
                      ),
                    ),
                  FilledButton(
                    onPressed: _busy ? null : _startAnother,
                    child: const Text('Iniciar otra orden'),
                  ),
                ]
              : [
                  if (_busy) const LinearProgressIndicator(),
                  if (_message != null) Text(_message!),
                  if (_options == null && !_busy)
                    OutlinedButton(
                      onPressed: _load,
                      child: const Text('Recargar'),
                    ),
                  if (vehicle != null)
                    _section(
                      icon: Icons.local_shipping_outlined,
                      title: 'Unidad asignada',
                      subtitle: '${vehicle['code']} · ${vehicle['plate']}',
                      children: [
                        if (_rejected)
                          const Text(
                            'Confirma la unidad consultada nuevamente.',
                          ),
                        if (_pending)
                          const Text(
                            'Envío pendiente. Se reintentará con la unidad y los datos originales.',
                          ),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: const Text(
                            'Confirmo que esta es la unidad de la orden',
                          ),
                          value: _confirmed,
                          onChanged: _busy || _options == null
                              ? null
                              : (value) =>
                                    setState(() => _confirmed = value ?? false),
                        ),
                        _fieldError('vehicle_id'),
                      ],
                    ),
                  if (vehicle != null || _draft != null) _buildForm(editable),
                  if (vehicle != null)
                    FilledButton.icon(
                      onPressed: _busy || !_confirmed || _options == null
                          ? null
                          : _submit,
                      icon: const Icon(Icons.send_outlined),
                      label: Text(
                        _pending ? 'Reintentar envío' : 'Enviar orden',
                      ),
                    ),
                ],
        ),
      ),
    );
  }

  Future<void> _startAnother() async {
    if (_draft != null) {
      setState(() => _busy = true);
      try {
        await _store!.remove();
        _draft = null;
      } catch (_) {
        if (mounted) setState(() => _busy = false);
        return;
      }
    }
    if (!mounted) return;
    _folio = null;
    _description.clear();
    _odometer.clear();
    _systems.clear();
    _photos.clear();
    _errors.clear();
    await _load();
  }

  Widget _fieldError(String key) {
    final error = _errors[key];
    return error == null
        ? const SizedBox.shrink()
        : Text(
            error,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          );
  }

  Widget _section({
    required IconData icon,
    required String title,
    String? subtitle,
    required List<Widget> children,
  }) {
    return MaintenanceOrderPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MaintenanceOrderHeading(icon: icon, title: title, subtitle: subtitle),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildForm(bool editable) {
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _section(
            icon: Icons.build_outlined,
            title: 'Datos del mantenimiento',
            children: [
              TextFormField(
                controller: _description,
                enabled: editable,
                minLines: 3,
                maxLines: 6,
                decoration: const InputDecoration(
                  labelText: 'Descripción del mantenimiento',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
                validator: _descriptionError,
                onChanged: (_) => setState(() => _errors.remove('description')),
              ),
              _fieldError('description'),
              const SizedBox(height: 12),
              TextFormField(
                controller: _odometer,
                enabled: editable,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Odómetro',
                  prefixIcon: Icon(Icons.speed_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: _odometerError,
                onChanged: (_) => setState(() => _errors.remove('odometer')),
              ),
              _fieldError('odometer'),
            ],
          ),
          if (_availableSystems.isNotEmpty || _errors.containsKey('system_ids'))
            _section(
              icon: Icons.checklist,
              title: 'Sistemas afectados',
              subtitle: 'Selección opcional',
              children: [
                for (final system in _availableSystems)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(system['name'].toString()),
                    value: _systems.contains(system['id']),
                    onChanged: !editable
                        ? null
                        : (checked) => setState(() {
                            final id = system['id'] as int;
                            checked == true
                                ? _systems.add(id)
                                : _systems.remove(id);
                            _errors.remove('system_ids');
                          }),
                  ),
                _fieldError('system_ids'),
              ],
            ),
          _section(
            icon: Icons.photo_camera_outlined,
            title: 'Fotos (${_photos.length}/3)',
            subtitle: 'Las fotos grandes se reducen automáticamente a 3 MiB.',
            children: [
              _fieldError('photos'),
              if (_processingPhoto) ...[
                const Text('Preparando foto…'),
                const SizedBox(height: 8),
                const LinearProgressIndicator(),
                const SizedBox(height: 8),
              ],
              Wrap(
                spacing: 8,
                children: [
                  for (final path in _photos)
                    Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(path),
                            width: 88,
                            height: 88,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                const Text('Foto no disponible'),
                          ),
                        ),
                        if (editable)
                          IconButton(
                            tooltip: 'Quitar foto',
                            icon: const Icon(Icons.close),
                            onPressed: () => _removePhoto(path),
                          ),
                      ],
                    ),
                ],
              ),
              if (editable && _photos.length < 3)
                Wrap(
                  spacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _pick(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt_outlined),
                      label: const Text('Cámara'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _pick(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Galería'),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}
