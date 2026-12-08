import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '/core/theme/app_theme.dart';
import '/core/widgets/product_image_tile.dart';
import '/features/cart/cart_provider.dart';
import '/features/catalog/product_provider.dart';
import '/models/product.dart';

/// Diálogo exclusivo para administradores para ajustar la cantidad de inventario.
Future<bool> showStockEditorDialog(
  BuildContext context,
  Product product,
) async {
  final saved = await showDialog<bool>(
    context: context,
    builder: (_) => _StockEditorDialog(product: product),
  );
  return saved ?? false;
}

class _StockEditorDialog extends StatefulWidget {
  final Product product;

  const _StockEditorDialog({required this.product});

  @override
  State<_StockEditorDialog> createState() => _StockEditorDialogState();
}

class _StockEditorDialogState extends State<_StockEditorDialog> {
  late final TextEditingController _controller;
  late int _quantity;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _quantity = widget.product.stock;
    _controller = TextEditingController(text: '$_quantity');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setQuantity(int next) {
    final safe = next < 0 ? 0 : next;
    setState(() {
      _quantity = safe;
      _error = null;
      _controller.text = '$safe';
      _controller.selection = TextSelection.collapsed(
        offset: _controller.text.length,
      );
    });
  }

  Future<void> _save() async {
    final parsed = int.tryParse(_controller.text.trim());
    if (parsed == null || parsed < 0) {
      setState(
        () => _error = 'Ingresa una cantidad entera válida (0 o mayor).',
      );
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final provider = context.read<ProductProvider>();
      await provider.updateStock(widget.product, parsed);
      if (!mounted) return;
      context.read<CartProvider>().refreshItems(provider.products);
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'No se pudo actualizar el inventario.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Editar inventario'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 48,
                  height: 48,
                  child: ProductImageTile(
                    imagePath: widget.product.image,
                    category: widget.product.category,
                    iconSize: 24,
                    borderRadius: AppRadius.smAll,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Text(
                        'Actual: ${widget.product.stock} unidades',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                IconButton.filledTonal(
                  tooltip: 'Restar 1',
                  onPressed: _saving ? null : () => _setQuantity(_quantity - 1),
                  icon: const Icon(Icons.remove_rounded),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    onChanged: (value) {
                      final parsed = int.tryParse(value.trim());
                      if (parsed != null && parsed >= 0) {
                        setState(() {
                          _quantity = parsed;
                          _error = null;
                        });
                      }
                    },
                    decoration: const InputDecoration(
                      labelText: 'Cantidad',
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.filledTonal(
                  tooltip: 'Sumar 1',
                  onPressed: _saving ? null : () => _setQuantity(_quantity + 1),
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                for (final delta in [5, 10, 25])
                  ActionChip(
                    label: Text('+$delta'),
                    onPressed: _saving
                        ? null
                        : () => _setQuantity(_quantity + delta),
                  ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: const TextStyle(color: AppColors.danger, fontSize: 12.5),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Guardar'),
        ),
      ],
    );
  }
}
