import 'package:bonilla_portal/features/catalog/domain/catalog_entity.dart';
import 'package:flutter/material.dart';

/// Hoja inferior simple para un producto mock (sin depender del módulo de palets).
Future<void> showCatalogProductPreview(
  BuildContext context,
  CatalogProductItem item,
) {
  final scheme = Theme.of(context).colorScheme;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) {
      int qty = 1;
      return Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 8,
          bottom: 24 + MediaQuery.paddingOf(ctx).bottom,
        ),
        child: StatefulBuilder(
          builder: (context, setModalState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 200,
                  child: Image.asset(item.imageAsset, fit: BoxFit.contain),
                ),
                const SizedBox(height: 16),
                Text(
                  item.name,
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                if (item.subtitle != null && item.subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    item.subtitle!,
                    style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                ],
                if (item.priceLabel != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    item.priceLabel!,
                    style: Theme.of(ctx).textTheme.headlineSmall?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
                const SizedBox(height: 16),
                Row(
                  children: [
                    IconButton(
                      onPressed: qty > 1
                          ? () => setModalState(() => qty--)
                          : null,
                      icon: const Icon(Icons.remove_circle_outline, size: 30),
                      color: scheme.primary,
                    ),
                    Text(
                      '$qty',
                      style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    IconButton(
                      onPressed: () => setModalState(() => qty++),
                      icon: const Icon(Icons.add_circle_outline, size: 30),
                      color: scheme.primary,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cerrar'),
                ),
              ],
            );
          },
        ),
      );
    },
  );
}
