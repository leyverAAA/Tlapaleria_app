import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '/core/routes/app_routes.dart';
import '/core/theme/app_theme.dart';
import '/core/utils/category_visual.dart';
import '/core/utils/formato.dart';
import '/core/widgets/cart_action_button.dart';
import '/core/widgets/custom_button.dart';
import '/core/widgets/product_image_tile.dart';
import '/core/widgets/stock_editor_dialog.dart';
import '/features/auth/auth_provider.dart';
import '/features/cart/cart_provider.dart';
import '/features/catalog/product_provider.dart';
import '/features/shell/navigation_controller.dart';
import '/models/product.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  static const _messageDuration = Duration(seconds: 3);
  static const _fadeDuration = Duration(milliseconds: 220);

  Timer? _messageTimer;
  bool _showMessage = false;

  @override
  void dispose() {
    _messageTimer?.cancel();
    super.dispose();
  }

  void _addToCart(Product product) {
    final cart = context.read<CartProvider>();
    final result = cart.add(product);

    if (result != CartAddResult.added) {
      final message = result == CartAddResult.outOfStock
          ? 'No hay inventario disponible de ${product.name}.'
          : 'No hay suficiente inventario de ${product.name} '
                '(disponible: ${product.stock}).';
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
      return;
    }

    HapticFeedback.selectionClick();

    _messageTimer?.cancel();
    setState(() => _showMessage = true);
    _messageTimer = Timer(_messageDuration, () {
      if (!mounted) return;
      setState(() => _showMessage = false);
    });
  }

  void _openCart() {
    _messageTimer?.cancel();
    setState(() => _showMessage = false);
    context.read<NavigationController>().goToCart();
    Navigator.of(context).pop();
  }

  Future<void> _deleteProduct(Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Eliminar producto?'),
        content: Text(
          'Se quitará "${product.name}" del catálogo. Esta acción no se puede '
          'deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sí, eliminar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final provider = context.read<ProductProvider>();

    try {
      await provider.deleteProduct(product);
      if (!mounted) return;
      navigator.pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('${product.name} eliminado del catálogo.')),
        );
    } catch (_) {
      if (!mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'No se pudo eliminar el producto. Revisa tu conexión o permisos.',
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final product =
        context.watch<ProductProvider>().findById(widget.product.id) ??
        widget.product;
    final isAdmin = context.watch<AuthProvider>().isAdmin;
    final visual = CategoryVisual.of(product.category);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final outOfStock = product.stock <= 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detalle de producto'),
        actions: [
          if (isAdmin) ...[
            IconButton(
              tooltip: 'Editar producto',
              onPressed: () => Navigator.pushNamed(
                context,
                AppRoutes.productForm,
                arguments: product,
              ),
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Eliminar producto',
              onPressed: () => _deleteProduct(product),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
          const CartActionButton(
            icon: Icons.shopping_cart,
            color: Colors.white,
            badgeColor: Colors.white,
            badgeTextColor: AppColors.primaryOrange,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 232,
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: AppRadius.xlAll,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: ProductImageTile(
                          imagePath: product.image,
                          category: product.category,
                          iconSize: 88,
                          borderRadius: AppRadius.lgAll,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.orangeTint,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  visual.icon,
                                  size: 14,
                                  color: AppColors.orangeDeep,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  product.category,
                                  style: const TextStyle(
                                    fontFamily: AppTheme.bodyFont,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.orangeDeep,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: outOfStock
                                  ? const Color(0xFFFEE2E2)
                                  : const Color(0xFFEFF6EC),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  outOfStock
                                      ? Icons.cancel_outlined
                                      : Icons.check_circle_rounded,
                                  size: 13,
                                  color: outOfStock
                                      ? AppColors.danger
                                      : AppColors.success,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  outOfStock
                                      ? 'Sin stock'
                                      : 'Disponible · ${product.stock}',
                                  style: TextStyle(
                                    fontFamily: AppTheme.bodyFont,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: outOfStock
                                        ? AppColors.danger
                                        : AppColors.success,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        product.name,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        runSpacing: 2,
                        crossAxisAlignment: WrapCrossAlignment.end,
                        children: [
                          Text(
                            formatoPrecio(product.price),
                            style: const TextStyle(
                              fontFamily: AppTheme.displayFont,
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.6,
                              color: AppColors.primaryOrange,
                            ),
                          ),
                          Text(
                            'Precio unitario',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      _InfoCard(
                        title: 'Descripción',
                        child: Text(
                          product.description,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(height: 1.55),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _InfoCard(
                        title: 'Detalles',
                        child: Column(
                          children: [
                            _DetailRow(
                              label: 'Categoría',
                              value: product.category,
                            ),
                            const SizedBox(height: 10),
                            _DetailRow(
                              label: 'Inventario',
                              value: '${product.stock} unidades',
                            ),
                            const SizedBox(height: 10),
                            _DetailRow(
                              label: 'Código',
                              value: 'PROD-${product.id.padLeft(3, '0')}',
                            ),
                            const SizedBox(height: 10),
                            const _DetailRow(
                              label: 'Venta',
                              value: 'Mostrador',
                            ),
                          ],
                        ),
                      ),
                      if (isAdmin) ...[
                        const SizedBox(height: 12),
                        _InfoCard(
                          title: 'Inventario (Administrador)',
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Cantidad actual: ${product.stock}',
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(fontWeight: FontWeight.w600),
                                ),
                              ),
                              OutlinedButton.icon(
                                onPressed: () =>
                                    showStockEditorDialog(context, product),
                                icon: const Icon(
                                  Icons.inventory_2_outlined,
                                  size: 18,
                                ),
                                label: const Text('Editar cantidad'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              _PurchaseBar(
                price: product.price,
                outOfStock: outOfStock,
                onAdd: () => _addToCart(product),
              ),
            ],
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: bottomInset + 126,
            child: IgnorePointer(
              ignoring: !_showMessage,
              child: ExcludeSemantics(
                excluding: !_showMessage,
                child: Semantics(
                  liveRegion: _showMessage,
                  child: AnimatedOpacity(
                    opacity: _showMessage ? 1 : 0,
                    duration: _fadeDuration,
                    curve: Curves.easeOut,
                    child: AnimatedSlide(
                      offset: _showMessage
                          ? Offset.zero
                          : const Offset(0, 0.25),
                      duration: _fadeDuration,
                      curve: Curves.easeOut,
                      child: Material(
                        color: AppColors.charcoal,
                        elevation: 8,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle_outline_rounded,
                                size: 20,
                                color: AppColors.brandOrange,
                              ),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Text(
                                  'Producto agregado a la venta',
                                  style: TextStyle(
                                    fontFamily: AppTheme.bodyFont,
                                    fontSize: 13.5,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: _openCart,
                                child: const Text(
                                  'Ver venta',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.brandOrangeLight,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PurchaseBar extends StatelessWidget {
  final double price;
  final bool outOfStock;
  final VoidCallback onAdd;

  const _PurchaseBar({
    required this.price,
    required this.outOfStock,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
        boxShadow: [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 20,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(
                  'Total',
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: AppColors.inkMuted),
                ),
                const Spacer(),
                Text(
                  formatoPrecio(price),
                  style: const TextStyle(
                    fontFamily: AppTheme.displayFont,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    color: AppColors.primaryOrange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: outOfStock
                  ? FilledButton.icon(
                      onPressed: null,
                      icon: const Icon(Icons.remove_shopping_cart_outlined),
                      label: const Text('Sin inventario disponible'),
                    )
                  : CustomButton(
                      label: 'Agregar a la venta',
                      icon: Icons.add_shopping_cart_rounded,
                      onPressed: onAdd,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _InfoCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        Text(
          value,
          style: const TextStyle(
            fontFamily: AppTheme.bodyFont,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
        ),
      ],
    );
  }
}
