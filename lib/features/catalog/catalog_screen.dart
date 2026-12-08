import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '/core/routes/app_routes.dart';
import '/core/theme/app_theme.dart';
import '/core/widgets/brand_header.dart';
import '/core/widgets/cart_action_button.dart';
import '/core/widgets/category_circle.dart';
import '/core/widgets/empty_state.dart';
import '/core/widgets/product_card.dart';
import '/core/widgets/section_header.dart';
import '/core/widgets/stock_editor_dialog.dart';
import '/features/auth/auth_provider.dart';
import '/features/cart/cart_provider.dart';
import '/features/catalog/product_provider.dart';
import '/features/shell/navigation_controller.dart';
import '/models/product.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String? _category;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasFilters => _query.trim().isNotEmpty || _category != null;

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _category = null;
    });
  }

  void _addProduct(Product product) {
    final cart = context.read<CartProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final result = cart.add(product);

    if (result != CartAddResult.added) {
      final message = result == CartAddResult.outOfStock
          ? 'No hay inventario disponible de ${product.name}.'
          : 'No hay suficiente inventario de ${product.name} '
                '(disponible: ${product.stock}).';
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
      return;
    }

    final navigation = context.read<NavigationController>();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 3),
          content: Text('${product.name} agregado a la venta'),
          action: SnackBarAction(
            label: 'Ver venta',
            onPressed: () {
              messenger.hideCurrentSnackBar();
              navigation.goToCart();
            },
          ),
        ),
      );
  }

  Future<void> _openCreateProduct() async {
    final created = await Navigator.pushNamed(context, AppRoutes.productForm);
    if (created == true && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Producto guardado en el catálogo.')),
        );
    }
  }

  Future<void> _editStock(Product product) async {
    final updated = await showStockEditorDialog(context, product);
    if (updated && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Inventario de ${product.name} actualizado.')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final isAdmin = context.watch<AuthProvider>().isAdmin;
    final products = productProvider.products;
    final loading = productProvider.isLoading;

    final categories = ['Todos', ...products.map((p) => p.category).toSet()];
    final query = _query.trim().toLowerCase();
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final categoryRowHeight = 82 + (textScale - 1).clamp(0.0, 1.2) * 24;

    final filtered = products.where((p) {
      final matchesQuery =
          query.isEmpty || p.name.toLowerCase().contains(query);
      final matchesCategory = _category == null || p.category == _category;
      return matchesQuery && matchesCategory;
    }).toList();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightStatusIcons,
      child: Scaffold(
        backgroundColor: AppColors.background,
        floatingActionButton: isAdmin
            ? FloatingActionButton.extended(
                onPressed: _openCreateProduct,
                backgroundColor: AppColors.primaryOrange,
                foregroundColor: Colors.white,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Nuevo producto'),
              )
            : null,
        body: Column(
          children: [
            BrandHeader(
              eyebrow: 'Tlapalería App',
              title: 'Productos',
              trailing: const CartActionButton(
                icon: Icons.shopping_cart,
                color: Colors.white,
                badgeColor: Colors.white,
                badgeTextColor: AppColors.primaryOrange,
              ),
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onChanged: (value) => setState(() => _query = value),
                style: const TextStyle(
                  fontFamily: AppTheme.bodyFont,
                  fontSize: 14,
                  color: AppColors.ink,
                ),
                decoration: InputDecoration(
                  hintText: 'Buscar producto...',
                  fillColor: Colors.white,
                  prefixIcon: const Icon(Icons.search_rounded, size: 22),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Limpiar búsqueda',
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(Icons.close_rounded, size: 20),
                        ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: SectionHeader(
                title: 'Categorías',
                actionLabel: 'Ver todas',
                onAction: () => setState(() => _category = null),
              ),
            ),
            SizedBox(
              height: categoryRowHeight,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, index) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final selected =
                      (category == 'Todos' && _category == null) ||
                      category == _category;
                  return CategoryCircle(
                    label: category,
                    selected: selected,
                    onTap: () {
                      setState(
                        () => _category = category == 'Todos' ? null : category,
                      );
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 12, 2),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      loading
                          ? 'Cargando productos'
                          : '${filtered.length} producto${filtered.length == 1 ? '' : 's'}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  if (_hasFilters && !loading)
                    TextButton(
                      onPressed: _clearFilters,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      child: const Text('Limpiar'),
                    ),
                ],
              ),
            ),
            Expanded(
              child: loading && products.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : filtered.isEmpty
                  ? EmptyState(
                      icon: Icons.search_off_rounded,
                      title: _hasFilters
                          ? 'Sin resultados'
                          : 'No hay productos disponibles',
                      message: _hasFilters
                          ? 'Prueba con otro nombre o cambia la categoría.'
                          : 'La lista de productos está vacía.',
                      actionLabel: _hasFilters ? 'Limpiar filtros' : null,
                      actionIcon: Icons.filter_alt_off_rounded,
                      onAction: _hasFilters ? _clearFilters : null,
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final columnas = constraints.maxWidth < 600 ? 2 : 3;
                        final scale = MediaQuery.textScalerOf(context).scale(1);
                        final cardHeight =
                            214 + (scale - 1).clamp(0.0, 1.5) * 48;

                        return GridView.builder(
                          padding: EdgeInsets.fromLTRB(
                            16,
                            6,
                            16,
                            isAdmin ? 88 : 24,
                          ),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columnas,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                mainAxisExtent: cardHeight,
                              ),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final product = filtered[index];
                            return ProductCard(
                              product: product,
                              onTap: () => _openDetail(product),
                              onAdd: () => _addProduct(product),
                              onEditStock: isAdmin
                                  ? () => _editStock(product)
                                  : null,
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _openDetail(Product product) {
    Navigator.pushNamed(context, AppRoutes.detail, arguments: product);
  }
}
