import 'package:bonilla_portal/features/catalog/domain/catalog_entity.dart';
import 'package:bonilla_portal/features/catalog/presentation/catalog_providers.dart';
import 'package:bonilla_portal/features/catalog/presentation/catalog_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Lista de subcategorías bajo una categoría o marca.
class CatalogSubcategoryListPage extends ConsumerWidget {
  const CatalogSubcategoryListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(catalogRepositoryProvider);
    final route = ModalRoute.of(context);
    final args = CatalogNavArgs.fromRoute(route?.settings.arguments, repo);
    final scheme = Theme.of(context).colorScheme;
    final subs = repo.getSubcategories(args.treeKind, args.rootId);

    return Scaffold(
      backgroundColor: scheme.surfaceContainerLowest,
      appBar: AppBar(
        title: Text(args.rootLabel),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              '${args.treeKind == CatalogTreeKind.category ? 'Categoría' : 'Marca'} · ${args.rootLabel}',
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
                childAspectRatio: 0.92,
              ),
              itemCount: subs.length,
              itemBuilder: (context, i) {
                final s = subs[i];
                return CatalogGridTile(
                  title: s.title,
                  imageAsset: s.imageAsset,
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      'sub/subcategories/list',
                      arguments: args.pushSub(s.id, s.title),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
