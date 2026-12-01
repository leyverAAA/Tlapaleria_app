import 'package:material_ui/material_ui.dart';

import '/core/theme/app_theme.dart';
import '/core/utils/formato.dart';
import '/models/product.dart';
import 'product_image_tile.dart';

/// Tarjeta vertical de producto para cuadrícula de 2 columnas (foto arriba,
/// título, stock y precio abajo, y botones rápidos de carrito/inventario).
class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback? onAdd;
  final VoidCallback? onEditStock;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    this.onAdd,
    this.onEditStock,
  });

  @override
  Widget build(BuildContext context) {
    final outOfStock = product.stock <= 0;
    final lowStock = product.stock > 0 && product.stock <= 5;
    final stockColor = outOfStock
        ? AppColors.danger
        : lowStock
        ? AppColors.orangeDeep
        : AppColors.success;

    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.lgAll,
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.all(8),
                    child: ProductImageTile(
                      imagePath: product.image,
                      category: product.category,
                      iconSize: 40,
                      borderRadius: AppRadius.smAll,
                      fit: BoxFit.contain,
                    ),
                  ),
                  if (onEditStock != null)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: SizedBox(
                        width: 32,
                        height: 32,
                        child: IconButton(
                          onPressed: onEditStock,
                          tooltip: 'Editar inventario de ${product.name}',
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.orangeTint,
                            foregroundColor: AppColors.orangeDeep,
                            padding: EdgeInsets.zero,
                          ),
                          icon: const Icon(
                            Icons.inventory_2_outlined,
                            size: 16,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 4, 8, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontSize: 13.5,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    outOfStock ? 'Sin stock' : 'Stock: ${product.stock}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppTheme.bodyFont,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: stockColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          formatoPrecio(product.price),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: AppTheme.displayFont,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryOrange,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      _AddButton(
                        product: product,
                        onAdd: outOfStock ? null : onAdd,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  final Product product;
  final VoidCallback? onAdd;

  const _AddButton({required this.product, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    if (onAdd == null) return const SizedBox.shrink();
    return SizedBox(
      width: 40,
      height: 40,
      child: IconButton(
        onPressed: onAdd,
        tooltip: 'Agregar ${product.name} a la venta',
        style: IconButton.styleFrom(
          backgroundColor: AppColors.primaryOrange,
          foregroundColor: Colors.white,
          shape: const CircleBorder(),
          padding: EdgeInsets.zero,
        ),
        icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
      ),
    );
  }
}
