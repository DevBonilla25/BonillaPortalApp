import 'package:bonilla_portal/features/catalog/domain/catalog_entity.dart';
import 'package:bonilla_portal/features/catalog/presentation/catalog_product_preview_sheet.dart';
import 'package:bonilla_portal/features/catalog/presentation/catalog_providers.dart';
import 'package:bonilla_portal/features/catalog/presentation/catalog_widgets.dart';
import 'package:bonilla_portal/features/catalog/domain/carousel.dart';
import 'package:bonilla_portal/core/domain/user.dart';
import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/core/utils/shared_pref.dart';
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

  Future<void> _confirmLogout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Está seguro de que desea cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      SharedPref().logout(context);
    }
  }

  void _openProduct(CatalogProductItem item) {
    showCatalogProductPreview(context, item);
  }

  void _goCategories() {
    Navigator.pushNamed(context, 'categories/list');
  }

  @override
  Widget build(BuildContext context) {
    final homeData = ref.watch(catalogHomeDataProvider);
    final userAsync = ref.watch(catalogSessionUserProvider);
    final repo = ref.watch(catalogRepositoryProvider);
    final categories = repo.getRootCategories().take(4).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      drawer: _buildDrawer(context, userAsync.valueOrNull),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(125),
        child: AppBar(
          automaticallyImplyLeading: false,
          toolbarHeight: 125,
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: IconThemeData(color: MyColors.secondyColor, size: 28),
          flexibleSpace: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Builder(
                      builder: (ctx) => IconButton(
                        icon: const Icon(Icons.menu),
                        color: MyColors.secondyColor,
                        onPressed: () => Scaffold.of(ctx).openDrawer(),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: MediaQuery.sizeOf(context).width * 0.07,
                        ),
                        child: Image.asset(
                          'assets/img/banerPBonilla.png',
                          height: MediaQuery.sizeOf(context).height * 0.065,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    _shoppingBag(),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    child: TextField(
                      readOnly: true,
                      onTap: _goCategories,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        hintText: 'Buscar productos y palabras claves',
                        suffixIcon: Icon(
                          Icons.search_sharp,
                          size: 30,
                          color: Colors.grey[400],
                        ),
                        hintStyle: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[400],
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                          borderSide: BorderSide(color: Colors.grey[400]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                          borderSide: BorderSide(color: Colors.grey[400]!),
                        ),
                        contentPadding: const EdgeInsets.all(15),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: ListView(
        children: [
          Container(
            padding: const EdgeInsets.only(top: 15),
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

  Widget _shoppingBag() {
    return GestureDetector(
      onTap: _goCategories,
      child: Stack(
        children: [
          Container(
            margin: const EdgeInsets.only(right: 15, top: 13),
            child: const Icon(
              Icons.shopping_bag_outlined,
              color: Colors.black,
            ),
          ),
          Positioned(
            right: 16,
            top: 15,
            child: Container(
              width: 9,
              height: 9,
              decoration: const BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.all(Radius.circular(30)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, User? user) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: MyColors.primarycolor),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${user?.nombres ?? ''} ${user?.apellidos ?? ''}'.trim(),
                  style: TextStyle(
                    fontSize: 18,
                    color: MyColors.secondyColor,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  user?.rol ?? '',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[200],
                    fontWeight: FontWeight.bold,
                    fontStyle: FontStyle.italic,
                  ),
                  maxLines: 1,
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 60,
                  child: Image.asset('assets/img/avatar.png'),
                ),
              ],
            ),
          ),
          ListTile(
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, 'pallets/list');
            },
            title: Text(
              'Pallets',
              style: TextStyle(color: MyColors.secondyColor),
            ),
            trailing: Image.asset('assets/img/pallet.png', width: 30, height: 30),
          ),
          ListTile(
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, 'transfers/list');
            },
            title: Text(
              'Historial',
              style: TextStyle(color: MyColors.secondyColor),
            ),
            trailing: Icon(Icons.history, color: MyColors.primarycolor),
          ),
          ListTile(
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, 'logistics/home');
            },
            title: Text(
              'Logistica',
              style: TextStyle(color: MyColors.secondyColor),
            ),
            trailing: Icon(
              Icons.local_shipping_outlined,
              color: MyColors.primarycolor,
            ),
          ),
          ListTile(
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, 'user/account');
            },
            title: Text(
              'Mi Cuenta',
              style: TextStyle(color: MyColors.secondyColor),
            ),
            trailing: Icon(Icons.person, color: MyColors.primarycolor),
          ),
          if ((user?.rolesList ?? []).length > 1)
            ListTile(
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  'roles',
                  (route) => false,
                );
              },
              title: const Text('Seleccionar rol'),
              trailing: const Icon(Icons.person_outline),
            ),
          ListTile(
            onTap: () {
              Navigator.pop(context);
              _confirmLogout();
            },
            title: Text(
              'Cerrar sesión',
              style: TextStyle(color: MyColors.secondyColor),
            ),
            trailing: Icon(Icons.logout, color: MyColors.primarycolor),
          ),
        ],
      ),
    );
  }
}
