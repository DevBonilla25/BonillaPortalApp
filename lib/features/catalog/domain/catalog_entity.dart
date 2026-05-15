import 'package:flutter/foundation.dart';

/// Origen del árbol de navegación (categoría o marca).
enum CatalogTreeKind { category, brand }

/// Producto mostrado en listas mock (tienda).
@immutable
class CatalogProductItem {
  const CatalogProductItem({
    required this.id,
    required this.name,
    required this.imageAsset,
    this.subtitle,
    this.priceLabel,
    this.sku,
    this.originalPriceLabel,
    this.promoLabel,
  });

  final String id;
  final String name;
  final String imageAsset;
  final String? subtitle;
  final String? priceLabel;
  /// Texto tipo "SKU: …" (home legacy).
  final String? sku;
  /// Precio tachado (ej. "\$82.36").
  final String? originalPriceLabel;
  /// Texto promocional (ej. "Desc. Volumen").
  final String? promoLabel;
}

/// Datos combinados para la pantalla de inicio del catálogo mock.
@immutable
class CatalogHomeData {
  const CatalogHomeData({
    required this.featured,
    required this.secondary,
  });

  final List<CatalogProductItem> featured;
  final List<CatalogProductItem> secondary;
}

/// Tarjeta de categoría o marca en el primer nivel.
@immutable
class CatalogRootTile {
  const CatalogRootTile({
    required this.id,
    required this.title,
    required this.imageAsset,
    required this.kind,
  });

  final String id;
  final String title;
  final String imageAsset;
  final CatalogTreeKind kind;
}

/// Subcategoría (segundo nivel).
@immutable
class CatalogSubItem {
  const CatalogSubItem({
    required this.id,
    required this.parentId,
    required this.parentKind,
    required this.title,
    required this.imageAsset,
  });

  final String id;
  final String parentId;
  final CatalogTreeKind parentKind;
  final String title;
  final String imageAsset;
}

/// Sub-subcategoría (tercer nivel, antes de productos).
@immutable
class CatalogSubSubItem {
  const CatalogSubSubItem({
    required this.id,
    required this.subId,
    required this.title,
    required this.imageAsset,
  });

  final String id;
  final String subId;
  final String title;
  final String imageAsset;
}
