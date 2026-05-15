import 'package:bonilla_portal/features/catalog/presentation/catalog_product_preview_sheet.dart';
import 'package:bonilla_portal/features/catalog/presentation/catalog_providers.dart';
import 'package:bonilla_portal/features/catalog/presentation/catalog_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
/// Lista de productos mock para una sub-subcategoría.
class CatalogProductListPage extends ConsumerWidget {
  const CatalogProductListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(catalogRepositoryProvider);
    final route = ModalRoute.of(context);
    final args = CatalogNavArgs.fromRoute(route?.settings.arguments, repo);
    final scheme = Theme.of(context).colorScheme;

    final subSubId = args.subSubId;
    final subId = args.subId;
    if (subSubId == null ||
        subSubId.isEmpty ||
        subId == null ||
        subId.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Productos')),
        body: const Center(child: Text('Falta información de categoría.')),
      );
    }

    final products = repo.getProducts(
      kind: args.treeKind,
      rootId: args.rootId,
      subId: subId,
      subSubId: subSubId,
    );

    return Scaffold(
      backgroundColor: scheme.surfaceContainerLowest,
      appBar: AppBar(
        title: Text(args.subSubLabel ?? 'Productos'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              '${args.rootLabel} › ${args.subLabel ?? ''} › ${args.subSubLabel ?? ''}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.72,
              ),
              itemCount: products.length,
              itemBuilder: (context, i) {
                final p = products[i];
                return CatalogProductCard(
                  item: p,
                  cardWidth: null,
                  onTap: () => showCatalogProductPreview(context, p),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
