import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bonilla_portal/features/catalog/data/catalog_repository.dart';
import 'package:bonilla_portal/features/catalog/data/mock_catalog_repository.dart';
import 'package:bonilla_portal/features/catalog/domain/catalog_entity.dart';
import 'package:bonilla_portal/core/domain/user.dart';
import 'package:bonilla_portal/core/utils/shared_pref.dart';

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  return MockCatalogRepository();
});

final catalogSessionUserProvider = FutureProvider<User>((ref) async {
  final raw = await SharedPref().read('user');
  if (raw is Map<String, dynamic>) {
    return User.fromJson(raw);
  }
  if (raw is Map) {
    return User.fromJson(Map<String, dynamic>.from(raw));
  }
  return User.fromJson({});
});

/// Argumentos de navegación en el árbol del catálogo.
@immutable
class CatalogNavArgs {
  const CatalogNavArgs({
    required this.treeKind,
    required this.rootId,
    required this.rootLabel,
    this.subId,
    this.subLabel,
    this.subSubId,
    this.subSubLabel,
  });

  final CatalogTreeKind treeKind;
  final String rootId;
  final String rootLabel;
  final String? subId;
  final String? subLabel;
  final String? subSubId;
  final String? subSubLabel;

  CatalogNavArgs pushSub(String id, String label) => CatalogNavArgs(
        treeKind: treeKind,
        rootId: rootId,
        rootLabel: rootLabel,
        subId: id,
        subLabel: label,
      );

  CatalogNavArgs pushSubSub(String id, String label) => CatalogNavArgs(
        treeKind: treeKind,
        rootId: rootId,
        rootLabel: rootLabel,
        subId: subId,
        subLabel: subLabel,
        subSubId: id,
        subSubLabel: label,
      );

  static CatalogNavArgs fromRoute(dynamic arguments, CatalogRepository repo) {
    if (arguments is CatalogNavArgs) return arguments;
    if (arguments is String && arguments.isNotEmpty) {
      final isBrand =
          arguments.startsWith('b') || arguments.toLowerCase().contains('brand');
      final kind =
          isBrand ? CatalogTreeKind.brand : CatalogTreeKind.category;
      final title = repo.resolveRootTitle(kind, arguments) ??
          (isBrand ? 'Marca' : 'Categoría');
      return CatalogNavArgs(
        treeKind: kind,
        rootId: arguments,
        rootLabel: title,
      );
    }
    if (arguments is Map) {
      final m = Map<String, dynamic>.from(arguments);
      final kindStr = m['treeKind'] as String? ?? 'category';
      final kind = CatalogTreeKind.values.firstWhere(
        (e) => e.name == kindStr,
        orElse: () => CatalogTreeKind.category,
      );
      return CatalogNavArgs(
        treeKind: kind,
        rootId: m['rootId'] as String? ?? '',
        rootLabel: m['rootLabel'] as String? ?? '',
        subId: m['subId'] as String?,
        subLabel: m['subLabel'] as String?,
        subSubId: m['subSubId'] as String?,
        subSubLabel: m['subSubLabel'] as String?,
      );
    }
    return CatalogNavArgs(
      treeKind: CatalogTreeKind.category,
      rootId: 'c1',
      rootLabel: repo.resolveRootTitle(CatalogTreeKind.category, 'c1') ??
          'Herramientas',
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CatalogNavArgs &&
        other.treeKind == treeKind &&
        other.rootId == rootId &&
        other.subId == subId &&
        other.subSubId == subSubId;
  }

  @override
  int get hashCode => Object.hash(treeKind, rootId, subId, subSubId);
}

/// Datos del home (mock síncrono). [Provider] evita estados de carga en un ListView
/// con scroll horizontal, donde un `FutureProvider` puede dejar altura 0 / clips raros.
final catalogHomeDataProvider = Provider<CatalogHomeData>((ref) {
  final repo = ref.watch(catalogRepositoryProvider);
  return CatalogHomeData(
    featured: repo.getFeaturedProducts(),
    secondary: repo.getSecondaryProducts(),
  );
});
