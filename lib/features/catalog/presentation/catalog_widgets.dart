import 'package:flutter/material.dart';
import 'package:bonilla_portal/features/catalog/domain/catalog_entity.dart';
import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/core/utils/utils.dart';

/// Título de sección estilo Material 3 (Google Retail).
class CatalogSectionTitle extends StatelessWidget {
  const CatalogSectionTitle({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 12, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                letterSpacing: 0.15,
              ),
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              child: Text(actionLabel!),
            ),
        ],
      ),
    );
  }
}

/// Tarjeta de producto (lista horizontal o cuadrícula).
class CatalogProductCard extends StatelessWidget {
  const CatalogProductCard({
    super.key,
    required this.item,
    this.onTap,
    this.cardWidth = 160,
  });

  final CatalogProductItem item;
  final VoidCallback? onTap;
  final double? cardWidth;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isGrid = cardWidth == null;

    Widget content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 10,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Image.asset(
              item.imageAsset,
              fit: BoxFit.contain,
            ),
          ),
        ),
        Expanded(
          flex: 11,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black87,
                  ),
                ),
                if (item.sku != null && item.sku!.trim().isNotEmpty) ...[
                  //  const SizedBox(height: 1),
                  Text(
                    item.sku!.startsWith('SKU') ? item.sku! : 'SKU: ${item.sku}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.grey[500],
                        fontSize: 9,
                      ),
                  ),
                ],
                const Spacer(),
                if (item.priceLabel != null) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Flexible(
                        child: Text(
                          item.priceLabel!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.red[700], fontSize: 12),
                        ),
                      ),
                      if (item.originalPriceLabel != null) ...[
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            item.originalPriceLabel!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: Colors.grey[700], fontSize: 10, decoration: TextDecoration.lineThrough),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
                Text(
                  ' * Incluye IVA',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontSize: 9,
                        color: scheme.onSurfaceVariant,
                      ),
                ),
                const Spacer(),
                if (item.promoLabel != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    item.promoLabel!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.green[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );

    if (!isGrid) {
      content = SizedBox(
        width: cardWidth,
        height: 228,
        child: content,
      );
    } else {
      content = SizedBox.expand(child: content);
    }

    return Padding(
      padding: isGrid
          ? const EdgeInsets.only(bottom: 8)
          : const EdgeInsets.only(left: 12, bottom: 8),
      child: Material(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: content,
        ),
      ),
    );
  }
}

/// Celda de cuadrícula para categoría / marca / subnivel.
class CatalogGridTile extends StatelessWidget {
  const CatalogGridTile({
    super.key,
    required this.title,
    required this.imageAsset,
    required this.onTap,
  });

  final String title;
  final String imageAsset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      elevation: 0,
      surfaceTintColor: scheme.surfaceTint,
      shadowColor: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Image.asset(imageAsset, fit: BoxFit.contain),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Fila de título + "Ver todo" como el home anterior (`_textCualquiera`).
class CatalogHomeSectionRow extends StatelessWidget {
  const CatalogHomeSectionRow({
    super.key,
    required this.title,
    required this.fontSize,
    this.onVerTodo,
  });

  final String title;
  final double fontSize;
  final VoidCallback? onVerTodo;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: SafeGoogleFont(
                'Plus Jakarta Sans',
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.09,
                color: const Color(0xff78828a),
              ),
            ),
          ),
          if (onVerTodo != null)
            ElevatedButton(
              onPressed: onVerTodo,
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: Colors.white,
                foregroundColor: MyColors.secondyColor,
                side: BorderSide(color: MyColors.secondyColor),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              ),
              child: Text(
                'Ver todo',
                style: TextStyle(
                  color: MyColors.secondyColor,
                  fontSize: 12,
                  letterSpacing: 1,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Tarjeta horizontal de producto al estilo `_desingcardproduct` del home legacy.
class CatalogHomeLegacyProductCard extends StatelessWidget {
  const CatalogHomeLegacyProductCard({
    super.key,
    required this.item,
    required this.onTap,
    this.onAddTap,
  });

  final CatalogProductItem item;
  final VoidCallback onTap;
  final VoidCallback? onAddTap;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width * 0.45;
    final imgH = MediaQuery.sizeOf(context).height * 0.14;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: w,
            margin: const EdgeInsets.only(left: 10, right: 6, bottom: 12),
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: double.infinity,
                  height: imgH,
                  child: Image.asset(item.imageAsset, fit: BoxFit.contain),
                ),
                const SizedBox(height: 8),
                Text(
                  item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: Colors.black87),
                ),
                // const SizedBox(height: 2),
                Text(
                  (item.sku != null && item.sku!.trim().isNotEmpty)
                      ? (item.sku!.startsWith('SKU') ? item.sku! : 'SKU: ${item.sku}')
                      : 'SKU: —',
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 9,
                  ),
                ),
                if (item.subtitle != null &&
                    item.subtitle!.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    item.subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10, color: Colors.grey[700]),
                  ),
                ],
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        item.priceLabel ?? '',
                        style: TextStyle(color: Colors.red[700], fontSize: 13),
                      ),
                    ),
                    if (item.originalPriceLabel != null) ...[
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          item.originalPriceLabel!,
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            color: Colors.grey[700],
                            fontSize: 11,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  ' * Incluye IVA',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey[500],
                  ),
                ),
                if (item.promoLabel != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      item.promoLabel!,
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.green[400],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Positioned(
          top: -5,
          right: 0,
          child: IconButton(
            onPressed: onAddTap ?? onTap,
            icon: Icon(
              Icons.add_circle_sharp,
              color: MyColors.primarycolor,
              size: 35,
            ),
          ),
        ),
      ],
    );
  }
}
