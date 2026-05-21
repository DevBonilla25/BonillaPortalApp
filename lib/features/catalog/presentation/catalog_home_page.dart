import 'package:bonilla_portal/features/catalog/domain/catalog_entity.dart';
import 'package:bonilla_portal/features/catalog/presentation/catalog_product_preview_sheet.dart';
import 'package:bonilla_portal/features/catalog/presentation/catalog_providers.dart';
import 'package:bonilla_portal/features/catalog/presentation/catalog_widgets.dart';
import 'package:bonilla_portal/features/catalog/domain/carousel.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Inicio del cliente: layout y estilos alineados al home legacy (`Home.txt`).
class CatalogHomePage extends ConsumerStatefulWidget {
  const CatalogHomePage({super.key});

  @override
  ConsumerState<CatalogHomePage> createState() => _CatalogHomePageState();
}

class _CatalogHomePageState extends ConsumerState<CatalogHomePage> {
  int _carouselIndexMain = 0;
  int _carouselIndexSecondary = 0;

  void _openProduct(CatalogProductItem item) {
    showCatalogProductPreview(context, item);
  }

  void _goCategories() {
    Navigator.pushNamed(context, 'categories/list');
  }

  @override
  Widget build(BuildContext context) {
    final homeData = ref.watch(catalogHomeDataProvider);
    final repo = ref.watch(catalogRepositoryProvider);
    final categories = repo.getRootCategories().take(4).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo'),
        actions: [
          IconButton(
            onPressed: _goCategories,
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.shopping_bag_outlined),
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: const BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
            tooltip: 'Bolsa',
          ),
        ],
      ),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              readOnly: true,
              onTap: _goCategories,
              style: const TextStyle(fontSize: 14),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: 'Buscar productos y palabras claves',
                suffixIcon: Icon(Icons.search, color: Colors.grey[400]),
                hintStyle: TextStyle(fontSize: 13, color: Colors.grey[400]),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[400]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[400]!),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.only(top: 8),
            decoration: const BoxDecoration(
              color: Color(0xFFEDECF2),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(35),
                topRight: Radius.circular(35),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _bannerSwiper(context, isSecondary: false),
                const SizedBox(height: 12),
                CatalogHomeSectionRow(
                  title: 'Nuevos productos',
                  fontSize: 14,
                  onVerTodo: _goCategories,
                ),
                const SizedBox(height: 12),
                _legacyProductRow(context, homeData.featured),
                const SizedBox(height: 12),
                CatalogHomeSectionRow(
                  title: 'Búsqueda por categoría',
                  fontSize: 14,
                  onVerTodo: _goCategories,
                ),
                const SizedBox(height: 12),
                _categoriesSeccions(context, categories),
                const SizedBox(height: 12),
                _bannerSwiper(context, isSecondary: true),
                const SizedBox(height: 12),
                CatalogHomeSectionRow(
                  title: 'Nuevos productos',
                  fontSize: 14,
                  onVerTodo: _goCategories,
                ),
                const SizedBox(height: 12),
                _legacyProductRow(context, homeData.secondary),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bannerSwiper(BuildContext context, {required bool isSecondary}) {
    final idx = isSecondary ? _carouselIndexSecondary : _carouselIndexMain;
    void setIdx(int i) {
      setState(() {
        if (isSecondary) {
          _carouselIndexSecondary = i;
        } else {
          _carouselIndexMain = i;
        }
      });
    }
    return Container(
      alignment: Alignment.center,
      margin: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
      width: MediaQuery.sizeOf(context).width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.235,
            width: MediaQuery.sizeOf(context).width,
            child: Swiper(
              onIndexChanged: setIdx,
              autoplay: true,
              itemCount: carousels.length,
              itemBuilder: (context, index) {
                return Container(
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage(carousels[index].image),
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: List.generate(carousels.length, (index) {
                  return Container(
                    alignment: Alignment.centerLeft,
                    height: 6,
                    width: 6,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: idx == index ? Colors.indigo : Colors.grey,
                    ),
                  );
                }),
              ),
              Text(
                'Más..',
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Carrusel horizontal: altura según el contenido ([IntrinsicHeight]) para no dejar
  /// una franja vacía debajo de las tarjetas (antes se usaba un [SizedBox] fijo ~40% pantalla).
  Widget _legacyProductRow(BuildContext context, List<CatalogProductItem> items) {
    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Text('Sin productos de ejemplo.'),
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final p in items)
              CatalogHomeLegacyProductCard(
                item: p,
                onTap: () => _openProduct(p),
                onAddTap: () => _openProduct(p),
              ),
          ],
        ),
      ),
    );
  }

  /// Iconos en fila horizontal (debajo de «Búsqueda por categoría»), alineado al home legacy.
  Widget _categoriesSeccions(
    BuildContext context,
    List<CatalogRootTile> tiles,
  ) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        margin: const EdgeInsets.only(bottom: 30),
        child: Row(
          children: [
            for (final t in tiles)
              InkWell(
                onTap: _goCategories,
                borderRadius: BorderRadius.circular(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: 5,
                        horizontal: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Image.asset(
                        t.imageAsset,
                        width: 75,
                        height: 75,
                        errorBuilder: (_, __, ___) => SizedBox(
                          width: 75,
                          height: 75,
                          child: Icon(
                            Icons.category_outlined,
                            color: Colors.grey[400],
                          ),
                        ),
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 10),
                      child: Text(
                        t.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.normal,
                          fontSize: 12,
                          color: Color(0xff78828a),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Futura implementación: chips horizontales con fondo primary (ver historial git).
  /*
  Widget _categoryChips(
    BuildContext context,
    List<CatalogRootTile> tiles,
  ) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          for (final t in tiles)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Material(
                color: MyColors.primarycolor,
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  onTap: _goCategories,
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 12,
                    ),
                    child: Row(
                      children: [
                        Image.asset(
                          t.imageAsset,
                          width: 40,
                          height: 40,
                          errorBuilder: (_, __, ___) => const SizedBox(
                            width: 40,
                            height: 40,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          t.title,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: MyColors.secondyColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
  */

}
