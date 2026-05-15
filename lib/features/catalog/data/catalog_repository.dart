import 'package:bonilla_portal/features/catalog/domain/catalog_entity.dart';

/// Contrato del catálogo mock (sustituir por API real más adelante).
abstract class CatalogRepository {
  List<CatalogRootTile> getRootCategories();
  List<CatalogRootTile> getRootBrands();

  List<CatalogSubItem> getSubcategories(CatalogTreeKind kind, String rootId);

  List<CatalogSubSubItem> getSubSubs(String subcategoryId);

  List<CatalogProductItem> getProducts({
    required CatalogTreeKind kind,
    required String rootId,
    required String subId,
    required String subSubId,
  });

  List<CatalogProductItem> getFeaturedProducts();
  List<CatalogProductItem> getSecondaryProducts();

  String? resolveRootTitle(CatalogTreeKind kind, String id);
}
