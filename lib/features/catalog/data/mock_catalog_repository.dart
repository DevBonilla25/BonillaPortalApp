import 'package:bonilla_portal/features/catalog/data/catalog_repository.dart';
import 'package:bonilla_portal/features/catalog/domain/catalog_entity.dart';

/// Datos en memoria para simular la tienda (sin API).
class MockCatalogRepository implements CatalogRepository {
  static const _categoryNames = [
    'Herramientas',
    'Iluminación',
    'Pinturas',
    'Plomería',
  ];

  static const _brandNames = [
    'Bonilla Tools',
    'LuzPro',
    'ColorMax',
    'AquaFix',
    'FerreLine',
  ];

  @override
  List<CatalogRootTile> getRootCategories() {
    return List.generate(_categoryNames.length, (i) {
      final id = 'c${i + 1}';
      return CatalogRootTile(
        id: id,
        title: _categoryNames[i],
        imageAsset: 'assets/img/${i + 1}.png',
        kind: CatalogTreeKind.category,
      );
    });
  }

  @override
  List<CatalogRootTile> getRootBrands() {
    return List.generate(_brandNames.length, (i) {
      final id = 'b${i + 1}';
      return CatalogRootTile(
        id: id,
        title: _brandNames[i],
        imageAsset: 'assets/img/logo${i + 1}.png',
        kind: CatalogTreeKind.brand,
      );
    });
  }

  @override
  List<CatalogSubItem> getSubcategories(CatalogTreeKind kind, String rootId) {
    const subTitles = [
      'Accesorios eléctricos',
      'Fijación y sujeción',
      'Medición',
      'Protección',
    ];
    return List.generate(4, (i) {
      final sid = '${rootId}_s${i + 1}';
      return CatalogSubItem(
        id: sid,
        parentId: rootId,
        parentKind: kind,
        title: subTitles[i],
        imageAsset: 'assets/img/${(i % 4) + 1}.png',
      );
    });
  }

  @override
  List<CatalogSubSubItem> getSubSubs(String subcategoryId) {
    const titles = ['Brocas y puntas', 'Discos y lijas'];
    return List.generate(2, (i) {
      return CatalogSubSubItem(
        id: '${subcategoryId}_ss${i + 1}',
        subId: subcategoryId,
        title: titles[i],
        imageAsset: i == 0 ? 'assets/img/broca.png' : 'assets/img/2.png',
      );
    });
  }

  @override
  List<CatalogProductItem> getProducts({
    required CatalogTreeKind kind,
    required String rootId,
    required String subId,
    required String subSubId,
  }) {
    return List.generate(8, (i) {
      final base = (i + 1) * 12;
      return CatalogProductItem(
        id: '${subSubId}_p${i + 1}',
        name: 'Producto demo ${i + 1} — ${resolveRootTitle(kind, rootId) ?? 'Catálogo'}',
        subtitle: 'Presentación estándar',
        sku: 'SKU: ${658470 + i}',
        priceLabel: '\$$base.00',
        originalPriceLabel: '\$${base + 15}.00',
        promoLabel: i.isEven ? 'Desc. Volumen' : null,
        imageAsset: 'assets/img/${(i % 4) + 1}.png',
      );
    });
  }

  @override
  List<CatalogProductItem> getFeaturedProducts() {
    return List.generate(6, (i) {
      final base = (i + 3) * 10;
      return CatalogProductItem(
        id: 'feat_$i',
        name: 'Nuevo producto ${i + 1} · línea destacada',
        subtitle: 'Destacado · stock disponible',
        sku: 'SKU: ${1005840 + i}',
        priceLabel: '\$$base.00',
        originalPriceLabel: '\$${base + 25}.00',
        promoLabel: i % 3 == 0 ? 'Desc. Volumen' : null,
        imageAsset: 'assets/img/${(i % 4) + 1}.png',
      );
    });
  }

  @override
  List<CatalogProductItem> getSecondaryProducts() {
    return List.generate(6, (i) {
      final base = (i + 1) * 15;
      return CatalogProductItem(
        id: 'sec_$i',
        name: 'Popular ${i + 1} · más vendidos',
        subtitle: 'Recomendado por ferretería',
        sku: 'SKU: ${2001140 + i}',
        priceLabel: '\$$base.00',
        originalPriceLabel: '\$${base + 18}.00',
        promoLabel: i.isOdd ? '2×1 en accesorios' : null,
        imageAsset: 'assets/img/${((i + 2) % 4) + 1}.png',
      );
    });
  }

  @override
  String? resolveRootTitle(CatalogTreeKind kind, String id) {
    for (final t in getRootCategories()) {
      if (t.id == id) return t.title;
    }
    for (final t in getRootBrands()) {
      if (t.id == id) return t.title;
    }
    return null;
  }
}
