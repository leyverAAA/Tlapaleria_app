import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '/core/theme/app_theme.dart';
import '/core/utils/formato.dart';
import '/core/widgets/custom_button.dart';
import '/core/widgets/empty_state.dart';
import '/core/widgets/product_image_tile.dart';
import '/core/widgets/quantity_stepper.dart';
import '/features/auth/auth_provider.dart';
import '/features/catalog/product_provider.dart';
import '/features/sales/sales_provider.dart';
import '/features/shell/navigation_controller.dart';
import '/models/product.dart';
import '/models/stock_conflict.dart';
import 'cart_provider.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _confirmClear(BuildContext context, CartProvider cart) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Vaciar la venta?'),
        content: Text(
          'Se quitarán ${cart.itemCount} '
          'artículo${cart.itemCount == 1 ? '' : 's'} de la venta actual.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sí, vaciar'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      cart.clear();
    }
  }

  List<CartItem> _soldItems(CartProvider cart, ProductProvider products) {
    return cart.items.map((item) {
      final actual = products.findById(item.product.id) ?? item.product;
      return CartItem(product: actual, quantity: item.quantity);
    }).toList();
  }

  Future<void> _showStockAlert(
    BuildContext context,
    List<StockConflict> conflicts,
  ) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Inventario insuficiente'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Ajusta las cantidades antes de cobrar:'),
              const SizedBox(height: 12),
              for (final conflict in conflicts)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    '• ${conflict.productName}: solicitado '
                    '${conflict.requested}, disponible ${conflict.available}',
                  ),
                ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  Future<void> _showInventoryNotReady(
    BuildContext context,
    InventarioNoInicializadoException error,
  ) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Inventario sin inicializar'),
        content: Text(
          'Todavía no existe el registro de inventario en la nube para: '
          '${error.detalle}.\n\n'
          'Pide a un administrador que inicie sesión para sincronizar el '
          'catálogo antes de cobrar.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  void _increase(BuildContext context, CartProvider cart, Product product) {
    final result = cart.add(product);
    if (result == CartAddResult.added) return;

    final message = result == CartAddResult.outOfStock
        ? 'No hay inventario disponible de ${product.name}.'
        : 'Solo hay ${product.stock} unidades disponibles de ${product.name}.';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _addQuantity(
    BuildContext context,
    CartProvider cart,
    Product product,
    int amount,
  ) {
    var agregados = 0;
    for (var i = 0; i < amount; i++) {
      if (cart.add(product) != CartAddResult.added) break;
      agregados++;
    }
    if (agregados == amount) return;

    final disponible = product.stock < 0 ? 0 : product.stock;
    final message = agregados == 0
        ? disponible <= 0
              ? 'No hay inventario disponible de ${product.name}.'
              : 'Ya agregaste todo el inventario disponible de '
                    '${product.name} ($disponible).'
        : 'Solo se agregaron $agregados de $amount unidades de '
              '${product.name} (disponible: $disponible).';

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _checkout(BuildContext context, CartProvider cart) async {
    final productProvider = context.read<ProductProvider>();
    final soldItems = _soldItems(cart, productProvider);
    final total = soldItems.fold<double>(0, (sum, item) => sum + item.subtotal);
    final itemCount = soldItems.fold<int>(
      0,
      (sum, item) => sum + item.quantity,
    );

    final conflicts = productProvider.validateSale(soldItems);
    if (conflicts.isNotEmpty) {
      cart.refreshItems(productProvider.products);
      await _showStockAlert(context, conflicts);
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirmar cobro'),
        content: Text(
          'Se cobrará un total de ${formatoPrecio(total)} por '
          '$itemCount artículo${itemCount == 1 ? '' : 's'} y se registrará en '
          'el historial del día.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final navigation = context.read<NavigationController>();
    final messenger = ScaffoldMessenger.of(context);
    final salesProvider = context.read<SalesProvider>();
    final seller = context.read<AuthProvider>().currentUser;

    try {
      await salesProvider.recordSale(
        items: soldItems,
        total: total,
        seller: seller,
        catalogo: productProvider.products,
      );
      if (salesProvider.lastSaleAppliedInventory) {
        productProvider.applyExternalStockUpdates(
          salesProvider.lastSaleStockUpdates,
        );
      } else {
        await productProvider.applySaleStockChanges(soldItems);
      }
      cart.clear();

      if (!context.mounted) return;
      navigation.goToHome();
      final guardadaEnNube = salesProvider.lastSalePersisted;
      final mensaje = guardadaEnNube
          ? 'Venta registrada: ${formatoPrecio(total)}'
          : 'Venta registrada solo en este dispositivo (no se pudo guardar en la nube): ${formatoPrecio(total)}';
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(mensaje)));
    } on StockInsuficienteException catch (error) {
      await productProvider.loadProducts();
      if (!context.mounted) return;
      cart.refreshItems(productProvider.products);
      await _showStockAlert(context, error.conflicts);
    } on InventarioNoInicializadoException catch (error) {
      if (!context.mounted) return;
      await _showInventoryNotReady(context, error);
    } catch (error) {
      if (!context.mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'No se pudo completar la venta. Revisa tu conexión e intenta de nuevo.',
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final productProvider = context.watch<ProductProvider>();
    final navigation = context.read<NavigationController>();

    var totalActual = 0.0;
    var itemCountActual = 0;
    for (final item in cart.items) {
      final actual = productProvider.findById(item.product.id) ?? item.product;
      totalActual += actual.price * item.quantity;
      itemCountActual += item.quantity;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Venta actual'),
        actions: [
          if (cart.items.isNotEmpty) ...[
            IconButton(
              tooltip: 'Agregar más productos',
              onPressed: navigation.goToCatalog,
              icon: const Icon(Icons.add_shopping_cart_rounded),
            ),
            IconButton(
              tooltip: 'Vaciar venta',
              onPressed: () => _confirmClear(context, cart),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
          const SizedBox(width: 4),
        ],
      ),
      body: cart.items.isEmpty
          ? EmptyState(
              icon: Icons.shopping_cart_outlined,
              title: 'No hay productos en la venta',
              message: 'Agrega productos del catálogo para comenzar.',
              actionLabel: 'Ver productos',
              actionIcon: Icons.storefront_outlined,
              onAction: navigation.goToCatalog,
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount: cart.items.length,
                    separatorBuilder: (_, index) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = cart.items[index];
                      final actual =
                          productProvider.findById(item.product.id) ??
                          item.product;
                      final disponible = actual.stock < 0 ? 0 : actual.stock;
                      return _CartItemCard(
                        productName: actual.name,
                        category: actual.category,
                        imagePath: actual.image,
                        unitPrice: actual.price,
                        quantity: item.quantity,
                        subtotal: actual.price * item.quantity,
                        availableStock: disponible,
                        onIncrease: () => _increase(context, cart, actual),
                        onAddQuantity: (amount) =>
                            _addQuantity(context, cart, actual, amount),
                        onDecrease: () => cart.decrease(item.product),
                        onRemove: () => cart.remove(item.product),
                      );
                    },
                  ),
                ),
                _CheckoutBar(
                  itemCount: itemCountActual,
                  total: totalActual,
                  onCheckout: () => _checkout(context, cart),
                ),
              ],
            ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  final String productName;
  final String category;
  final String imagePath;
  final double unitPrice;
  final int quantity;
  final double subtotal;
  final int availableStock;
  final VoidCallback onIncrease;
  final ValueChanged<int> onAddQuantity;
  final VoidCallback onDecrease;
  final VoidCallback onRemove;

  const _CartItemCard({
    required this.productName,
    required this.category,
    required this.imagePath,
    required this.unitPrice,
    required this.quantity,
    required this.subtotal,
    required this.availableStock,
    required this.onIncrease,
    required this.onAddQuantity,
    required this.onDecrease,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 68,
                height: 68,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: AppRadius.mdAll,
                  border: Border.all(color: AppColors.border),
                ),
                child: ProductImageTile(
                  imagePath: imagePath,
                  category: category,
                  iconSize: 28,
                  borderRadius: AppRadius.smAll,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      productName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${formatoPrecio(unitPrice)} c/u',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          availableStock <= 0
                              ? 'Sin stock'
                              : 'Disponible: $availableStock',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: availableStock <= 0
                                    ? AppColors.danger
                                    : AppColors.inkMuted,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Quitar producto',
                onPressed: onRemove,
                icon: const Icon(Icons.delete_outline_rounded, size: 21),
                color: AppColors.inkMuted,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              QuantityStepper(
                quantity: quantity,
                canIncrease: quantity < availableStock,
                onIncrease: onIncrease,
                onDecrease: onDecrease,
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Subtotal',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Text(
                    formatoPrecio(subtotal),
                    style: const TextStyle(
                      fontFamily: AppTheme.displayFont,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryOrange,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 4),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Agregar rápido',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              ActionChip(
                label: const Text('+5'),
                onPressed: quantity < availableStock
                    ? () => onAddQuantity(5)
                    : null,
              ),
              ActionChip(
                label: const Text('+10'),
                onPressed: quantity < availableStock
                    ? () => onAddQuantity(10)
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CheckoutBar extends StatelessWidget {
  final int itemCount;
  final double total;
  final VoidCallback onCheckout;

  const _CheckoutBar({
    required this.itemCount,
    required this.total,
    required this.onCheckout,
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
                Text('Total', style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                Flexible(
                  child: Text(
                    '$itemCount artículo${itemCount == 1 ? '' : 's'}',
                    textAlign: TextAlign.right,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                formatoPrecio(total),
                style: const TextStyle(
                  fontFamily: AppTheme.displayFont,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                  color: AppColors.primaryOrange,
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: CustomButton(
                label: 'Cobrar venta',
                icon: Icons.payments_outlined,
                onPressed: onCheckout,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
