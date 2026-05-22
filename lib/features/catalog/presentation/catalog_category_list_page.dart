import 'package:bonilla_portal/core/widgets/pill_tab_bar.dart';
import 'package:bonilla_portal/features/catalog/domain/catalog_entity.dart';
import 'package:bonilla_portal/features/catalog/presentation/catalog_providers.dart';
import 'package:bonilla_portal/features/catalog/presentation/catalog_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Pestañas Categorías / Marcas con datos mock.
class CatalogCategoryListPage extends ConsumerStatefulWidget {
  const CatalogCategoryListPage({super.key});

  @override
  ConsumerState<CatalogCategoryListPage> createState() =>
      _CatalogCategoryListPageState();
}

class _CatalogCategoryListPageState extends ConsumerState<CatalogCategoryListPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(catalogRepositoryProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: scheme.surfaceContainerLowest,
      appBar: AppBar(
        title: const Text('Tienda'),
        centerTitle: false,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PillTabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'Categorías'),
              Tab(text: 'Marcas'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _CatalogRootsGrid(roots: repo.getRootCategories()),
                _CatalogRootsGrid(roots: repo.getRootBrands()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CatalogRootsGrid extends StatelessWidget {
  const _CatalogRootsGrid({required this.roots});

  final List<CatalogRootTile> roots;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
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
    );
  }
}
