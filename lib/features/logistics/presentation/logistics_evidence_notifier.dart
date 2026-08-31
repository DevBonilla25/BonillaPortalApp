import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import 'package:bonilla_portal/features/logistics/domain/delivery_confirmation.dart';
import 'package:bonilla_portal/features/logistics/domain/logistics_novelty_reason.dart';
import 'package:bonilla_portal/features/logistics/domain/logistics_ticket.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_providers.dart';

class LogisticsEvidenceUiState {
  const LogisticsEvidenceUiState({
    this.type = 'delivery',
    this.noveltyReasonId = '',
    this.noveltyReasons = const [],
    this.isLoadingReasons = false,
    this.imagePaths = const [],
    this.isSaving = false,
    this.errorMessage = '',
    this.goodsRemainOnVehicle = false,
    this.returnQuantities = const {},
  });

  final String type;
  final String noveltyReasonId;
  final List<LogisticsNoveltyReason> noveltyReasons;
  final bool isLoadingReasons;
  final List<String> imagePaths;
  final bool isSaving;
  final String errorMessage;
  final bool goodsRemainOnVehicle;
  final Map<String, num> returnQuantities;

  LogisticsEvidenceUiState copyWith({
    String? type,
    String? noveltyReasonId,
    List<LogisticsNoveltyReason>? noveltyReasons,
    bool? isLoadingReasons,
    List<String>? imagePaths,
    bool clearImages = false,
    bool? isSaving,
    String? errorMessage,
    bool? goodsRemainOnVehicle,
    Map<String, num>? returnQuantities,
  }) {
    return LogisticsEvidenceUiState(
      type: type ?? this.type,
      noveltyReasonId: noveltyReasonId ?? this.noveltyReasonId,
      noveltyReasons: noveltyReasons ?? this.noveltyReasons,
      isLoadingReasons: isLoadingReasons ?? this.isLoadingReasons,
      imagePaths: clearImages ? const [] : (imagePaths ?? this.imagePaths),
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage ?? this.errorMessage,
      goodsRemainOnVehicle:
          goodsRemainOnVehicle ?? this.goodsRemainOnVehicle,
      returnQuantities: returnQuantities ?? this.returnQuantities,
    );
  }
}

class LogisticsEvidenceArgs {
  const LogisticsEvidenceArgs({
    required this.ticketId,
    required this.type,
    this.initialReturnQuantities = const {},
  });

  final String ticketId;
  final String type;
  final Map<String, num> initialReturnQuantities;

  @override
  bool operator ==(Object other) {
    return other is LogisticsEvidenceArgs &&
        other.ticketId == ticketId &&
        other.type == type;
  }

  @override
  int get hashCode => Object.hash(ticketId, type);
}

final logisticsNoveltyReasonsProvider = FutureProvider<List<LogisticsNoveltyReason>>((ref) {
  return ref.read(logisticsRepositoryProvider).getNoveltyReasons();
});

class LogisticsEvidenceNotifier
    extends AutoDisposeFamilyNotifier<LogisticsEvidenceUiState, LogisticsEvidenceArgs> {
  final receiverController = TextEditingController();
  final identificationController = TextEditingController();
  final observationController = TextEditingController();
  late String _ticketId;

  @override
  LogisticsEvidenceUiState build(LogisticsEvidenceArgs args) {
    _ticketId = args.ticketId;
    ref.onDispose(() {
      receiverController.dispose();
      identificationController.dispose();
      observationController.dispose();
    });
    if (args.type == 'novelty' || args.type == 'failed_delivery') {
      Future.microtask(loadNoveltyReasons);
    }
    // En Android el sistema puede matar la app mientras la camara esta
    // abierta; al volver, recuperamos la foto que quedo pendiente.
    Future.microtask(retrieveLostImages);
    return LogisticsEvidenceUiState(
      type: args.type,
      returnQuantities: args.initialReturnQuantities,
    );
  }

  Future<void> retrieveLostImages() async {
    if (!Platform.isAndroid) return;
    try {
      final response = await ImagePicker().retrieveLostData();
      if (response.isEmpty) return;
      final files = response.files;
      if (files != null && files.isNotEmpty) {
        _addImagePaths(files.map((file) => file.path).toList());
      }
    } catch (_) {
      // Si no se pudo recuperar, el usuario simplemente vuelve a tomar la foto.
    }
  }

  void setType(String type) {
    state = state.copyWith(type: type, errorMessage: '');
  }

  Future<void> loadNoveltyReasons() async {
    if (state.isLoadingReasons || state.noveltyReasons.isNotEmpty) return;
    state = state.copyWith(isLoadingReasons: true, errorMessage: '');
    try {
      final reasons = await ref.read(logisticsNoveltyReasonsProvider.future);
      state = state.copyWith(
        noveltyReasons: reasons,
        noveltyReasonId:
            state.noveltyReasonId.isNotEmpty ? state.noveltyReasonId : _firstId(reasons),
        isLoadingReasons: false,
      );
    } catch (e) {
      ref.invalidate(logisticsNoveltyReasonsProvider);
      state = state.copyWith(
        isLoadingReasons: false,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  void setNoveltyReasonId(String reasonId) {
    state = state.copyWith(noveltyReasonId: reasonId, errorMessage: '');
  }

  void setGoodsRemainOnVehicle(bool value) {
    state = state.copyWith(goodsRemainOnVehicle: value, errorMessage: '');
  }

  void setReturnQuantity(String itemId, num quantity) {
    state = state.copyWith(
      returnQuantities: {...state.returnQuantities, itemId: quantity},
      errorMessage: '',
    );
  }

  Future<void> pickImage(ImageSource source) async {
    final picked = await ImagePicker().pickImage(
      source: source,
      imageQuality: 75,
      maxWidth: 1600,
    );
    if (picked == null) return;
    _addImagePaths([picked.path]);
  }

  Future<void> pickImages() async {
    final picked = await ImagePicker().pickMultiImage(
      imageQuality: 75,
      maxWidth: 1600,
    );
    if (picked.isEmpty) return;
    _addImagePaths(picked.map((image) => image.path).toList());
  }

  void removeImageAt(int index) {
    if (index < 0 || index >= state.imagePaths.length) return;
    final updated = [...state.imagePaths]..removeAt(index);
    state = state.copyWith(imagePaths: updated, errorMessage: '');
  }

  void clearImages() {
    state = state.copyWith(clearImages: true);
  }

  void _addImagePaths(List<String> paths) {
    final current = state.imagePaths.toSet();
    final merged = [
      ...state.imagePaths,
      ...paths.where((path) => path.isNotEmpty && current.add(path)),
    ];
    state = state.copyWith(imagePaths: merged, errorMessage: '');
  }

  Future<LogisticsTicket?> submit() async {
    if (_ticketId.isEmpty) return null;
    final receiver = receiverController.text.trim();
    final identification = identificationController.text.trim();
    final observation = observationController.text.trim();
    final imagePaths = state.imagePaths;
    final selectedReason = _selectedReason();

    if (state.type == 'delivery' && receiver.isEmpty) {
      state = state.copyWith(errorMessage: 'Ingrese el nombre del receptor.');
      return null;
    }
    if (state.type != 'delivery' && observation.isEmpty) {
      state = state.copyWith(errorMessage: 'Ingrese la observacion de la novedad.');
      return null;
    }
    if (state.type != 'delivery' && state.noveltyReasonId.isEmpty) {
      state = state.copyWith(errorMessage: 'Seleccione el tipo de novedad.');
      return null;
    }
    if (state.type == 'delivery' && imagePaths.isEmpty) {
      state = state.copyWith(errorMessage: 'Seleccione una foto.');
      return null;
    }
    if (state.type != 'delivery' &&
        selectedReason?.requiresPhoto == true &&
        imagePaths.isEmpty) {
      state = state.copyWith(errorMessage: 'Este tipo de novedad requiere foto.');
      return null;
    }
    if (state.type == 'failed_delivery' && !state.goodsRemainOnVehicle) {
      state = state.copyWith(
        errorMessage: 'Confirme que la mercaderia permanece en el vehiculo.',
      );
      return null;
    }

    state = state.copyWith(isSaving: true, errorMessage: '');
    try {
      final confirmation = DeliveryConfirmation(
        ticketId: _ticketId,
        type: state.type,
        photos: imagePaths.map(File.new).toList(),
        receiverName: receiver.isEmpty ? null : receiver,
        receiverIdentification: identification.isEmpty ? null : identification,
        observation: observation.isEmpty ? null : observation,
        noveltyReasonId: state.type != 'delivery' ? state.noveltyReasonId : null,
        description: state.type != 'delivery' ? observation : null,
        goodsRemainOnVehicle: state.goodsRemainOnVehicle,
        returnItems: state.returnQuantities.entries
            .where((entry) => entry.key.isNotEmpty && entry.value > 0)
            .map((entry) => DeliveryReturnItem(
                  ticketItemId: entry.key,
                  quantity: entry.value,
                ))
            .toList(),
      );
      return await ref.read(logisticsRepositoryProvider).uploadEvidence(confirmation);
    } catch (e) {
      ref.invalidate(logisticsNoveltyReasonsProvider);
      state = state.copyWith(
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
      rethrow;
    } finally {
      state = state.copyWith(isSaving: false);
    }
  }

  String _firstId(List<LogisticsNoveltyReason> reasons) {
    if (reasons.isEmpty) return '';
    return reasons.first.id;
  }

  LogisticsNoveltyReason? _selectedReason() {
    for (final reason in state.noveltyReasons) {
      if (reason.id == state.noveltyReasonId) return reason;
    }
    return null;
  }
}

final logisticsEvidenceProvider = NotifierProvider.autoDispose
    .family<LogisticsEvidenceNotifier, LogisticsEvidenceUiState, LogisticsEvidenceArgs>(
  LogisticsEvidenceNotifier.new,
);


