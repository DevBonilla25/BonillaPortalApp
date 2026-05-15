import 'package:bonilla_portal/features/catalog/presentation/catalog_providers.dart';
import 'package:bonilla_portal/features/catalog/presentation/catalog_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Lista de sub-subcategorías (tercer nivel).
class CatalogSubSubcategoryListPage extends ConsumerWidget {
  const CatalogSubSubcategoryListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(catalogRepositoryProvider);
    final route = ModalRoute.of(context);
    final args = CatalogNavArgs.fromRoute(route?.settings.arguments, repo);
    final scheme = Theme.of(context).colorScheme;

    final subId = args.subId;
    if (subId == null || subId.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Catálogo')),
        body: const Center(child: Text('Falta la subcategoría.')),
      );
    }

    final items = repo.getSubSubs(subId);

    return Scaffold(
      backgroundColor: scheme.surfaceContainerLowest,
      appBar: AppBar(
        title: Text(args.subLabel ?? 'Subcategoría'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              '${args.rootLabel} › ${args.subLabel ?? ''}',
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
              itemCount: items.length,
              itemBuilder: (context, i) {
                final ss = items[i];
                return CatalogGridTile(
                  title: ss.title,
                  imageAsset: ss.imageAsset,
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      'products/list',
                      arguments: args.pushSubSub(ss.id, ss.title),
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
