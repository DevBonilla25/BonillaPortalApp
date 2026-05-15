import 'package:bonilla_portal/features/catalog/presentation/catalog_providers.dart';
import 'package:bonilla_portal/features/catalog/presentation/catalog_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum _CatalogTab { categories, brands }

/// Pestañas Categorías / Marcas con datos mock.
class CatalogCategoryListPage extends ConsumerStatefulWidget {
  const CatalogCategoryListPage({super.key});

  @override
  ConsumerState<CatalogCategoryListPage> createState() =>
      _CatalogCategoryListPageState();
}

class _CatalogCategoryListPageState extends ConsumerState<CatalogCategoryListPage> {
  _CatalogTab _tab = _CatalogTab.categories;

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(catalogRepositoryProvider);
    final scheme = Theme.of(context).colorScheme;
    final roots = _tab == _CatalogTab.categories
        ? repo.getRootCategories()
        : repo.getRootBrands();

    return Scaffold(
      backgroundColor: scheme.surfaceContainerLowest,
      appBar: AppBar(
        title: const Text('Tienda'),
        centerTitle: false,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: SegmentedButton<_CatalogTab>(
              segments: const [
                ButtonSegment(
                  value: _CatalogTab.categories,
                  label: Text('Categorías'),
                  icon: Icon(Icons.category_outlined),
                ),
                ButtonSegment(
                  value: _CatalogTab.brands,
                  label: Text('Marcas'),
                  icon: Icon(Icons.storefront_outlined),
                ),
              ],
              selected: {_tab},
              onSelectionChanged: (s) {
                setState(() => _tab = s.first);
              },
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
              itemCount: roots.length,
              itemBuilder: (context, i) {
                final t = roots[i];
                return CatalogGridTile(
                  title: t.title,
                  imageAsset: t.imageAsset,
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      'subcategories/list',
                      arguments: CatalogNavArgs(
                        treeKind: t.kind,
                        rootId: t.id,
                        rootLabel: t.title,
                      ),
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
